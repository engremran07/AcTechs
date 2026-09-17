import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/whatsapp_launcher.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

/// Builds a human-readable summary of a [JobModel] and shares it to WhatsApp.
///
/// Triggered from a long-press on job tiles across the admin and technician
/// surfaces. The composed message includes the client name, job/invoice
/// number, contact phone, company, date and — when a maps link is present in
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
    for (final source in [job.expenseNote, job.adminNote, job.clientContact]) {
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
    add(l.technician, job.techName);
    if (job.date != null) {
      lines.add('${l.date}: ${AppFormatters.date(job.date)}');
    }
    add(l.location, extractLocation(job));

    return lines.join('\n');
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

    if (action == null) return;

    switch (action) {
      case _ShareAction.whatsapp:
        await WhatsAppLauncher.shareText(message);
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
