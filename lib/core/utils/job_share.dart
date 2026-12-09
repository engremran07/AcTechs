import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/whatsapp_launcher.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

/// Builds a human-readable summary of a [JobModel] and shares it to WhatsApp.
///
/// Triggered from a long-press on job tiles. The composed message includes the
/// client name, job/invoice number, contact phone, company, the technician
/// (name and phone) and date and — when a maps link is present in
/// the job's notes/contact — the location link.
///
/// All numerals are normalised to Western `0-9` via [AppFormatters.safeText]
/// so Arabic/Urdu digits never leak into the shared text.
class JobShare {
  JobShare._();

  /// Detects an embedded maps/location URL in free-text fields.
  static final RegExp _mapsLink = RegExp(
    r'(https?:\/\/)?(maps\.app\.goo\.gl|goo\.gl\/maps|maps\.google\.[a-z.]+|google\.[a-z.]+\/maps|maps\.app|what3words\.com)\S*',
    caseSensitive: false,
  );

  /// Returns the optional location tag captured on the job. The submit-job
  /// screen stores it as `charges.deliveryNote` (the "location note" field);
  /// a maps link embedded in any free-text field is used as a fallback.
  static String extractLocation(JobModel job) {
    final tag = job.charges?.deliveryNote.trim() ?? '';
    if (tag.isNotEmpty) return tag;
    for (final source in [job.expenseNote, job.note, job.clientContact]) {
      final match = _mapsLink.firstMatch(source);
      if (match != null) return match.group(0)!.trim();
    }
    return '';
  }

  /// Returns a filesystem-safe PNG name containing the invoice and client.
  static String imageFileName(JobModel job) {
    String cleanPart(String value, String fallback) {
      final normalized = AppFormatters.safeText(value)
          .replaceAll(RegExp(r'[<>:"/\\|?*]'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      return normalized.isEmpty ? fallback : normalized;
    }

    final invoice = cleanPart(job.invoiceNumber, 'job');
    final client = cleanPart(job.clientName, 'client');
    return '$invoice - $client.png';
  }

  /// `Name (+phone)` for the job's current technician snapshot; either part
  /// alone when the other is blank, `''` when the job has no technician.
  static String technicianLine(JobModel job) {
    final name = AppFormatters.safeText(job.technicianName);
    final phone = AppFormatters.safeText(job.technicianPhone);
    if (name.isEmpty) return phone;
    return phone.isEmpty ? name : '$name ($phone)';
  }

  /// Composes the shareable multi-line message for [job] using localized
  /// labels from [l].
  static String buildMessage(JobModel job, AppLocalizations l) {
    final lines = <String>['*${l.jobDetails}*'];

    void add(String label, String value) {
      final clean = AppFormatters.safeText(value);
      if (clean.isNotEmpty) lines.add('$label: $clean');
    }

    add(l.clientName, job.clientName);
    add(l.invoiceNumber, job.invoiceNumber);
    add(l.phone, job.clientContact);
    add(l.company, job.companyName);
    add(l.technician, technicianLine(job));
    if (job.date != null) {
      lines.add('${l.date}: ${AppFormatters.date(job.date)}');
    }
    add(l.location, extractLocation(job));

    return lines.join('\n');
  }

  /// `wa.me` link carrying [message]. Targets the job's technician when their
  /// phone is a valid PK/SA number (normalized E.164), otherwise opens
  /// WhatsApp's recipient chooser (`https://wa.me/?text=...`).
  static Uri whatsAppUri(JobModel job, String message) {
    final direct = WhatsAppLauncher.buildWhatsAppUri(
      job.technicianPhone,
      message: message,
    );
    if (direct != null) return direct;
    return Uri.parse('https://wa.me/?text=${Uri.encodeComponent(message)}');
  }

  static Future<void> _openWhatsApp(
    BuildContext context,
    JobModel job,
    String message,
    AppLocalizations l,
  ) async {
    final uri = whatsAppUri(job, message);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      opened = false;
    }
    if (opened) return;
    // WhatsApp unavailable: fall back to the system share sheet.
    await SharePlus.instance.share(
      ShareParams(text: message, subject: l.jobDetails),
    );
  }

  /// Builds the message for [job] and presents a small action sheet so the
  /// user can either share to WhatsApp (pick any recipient) or copy the
  /// composed details to the clipboard. Shows a snackbar when there is nothing
  /// meaningful to share.
  static Future<void> shareJob(BuildContext context, JobModel job) async {
    final l = AppLocalizations.of(context)!;
    final message = buildMessage(job, l);

    // Header line only → nothing useful to share.
    if (!message.contains('\n')) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(SnackBar(content: Text(l.nothingToShare)));
      return;
    }

    final action = await showModalBottomSheet<_ShareAction>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.share_rounded),
                title: Text(l.shareViaWhatsApp),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_ShareAction.whatsapp),
              ),
              ListTile(
                leading: const Icon(Icons.image_rounded),
                title: Text(l.shareAsImage),
                onTap: () => Navigator.of(sheetContext).pop(_ShareAction.image),
              ),
              ListTile(
                leading: const Icon(Icons.copy_rounded),
                title: Text(l.copyDetails),
                onTap: () => Navigator.of(sheetContext).pop(_ShareAction.copy),
              ),
            ],
          ),
        );
      },
    );

    if (action == null || !context.mounted) return;

    switch (action) {
      case _ShareAction.whatsapp:
        await _openWhatsApp(context, job, message, l);
      case _ShareAction.image:
        final imageBytes = await _renderImage(message);
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(
                imageBytes,
                name: imageFileName(job),
                mimeType: 'image/png',
              ),
            ],
            fileNameOverrides: [imageFileName(job)],
            text: l.jobDetails,
          ),
        );
      case _ShareAction.copy:
        await Clipboard.setData(ClipboardData(text: message));
        if (context.mounted) {
          ScaffoldMessenger.maybeOf(
            context,
          )?.showSnackBar(SnackBar(content: Text(l.detailsCopied)));
        }
    }
  }

  static Future<Uint8List> _renderImage(String message) async {
    const width = 1200.0;
    const horizontalPadding = 56.0;
    final textPainter = TextPainter(
      text: TextSpan(
        text: message.replaceAll('*', ''),
        style: const TextStyle(color: Colors.black, fontSize: 42, height: 1.35),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width - horizontalPadding * 2);
    final height = textPainter.height + horizontalPadding * 2;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, 12000),
      Paint()..color = Colors.white,
    );
    textPainter.paint(
      canvas,
      const Offset(horizontalPadding, horizontalPadding),
    );
    final image = await recorder.endRecording().toImage(
      width.toInt(),
      height.ceil(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) {
      throw StateError('Unable to render job details image');
    }
    return data.buffer.asUint8List();
  }
}

enum _ShareAction { whatsapp, image, copy }
