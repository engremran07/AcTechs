import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/utils/job_share.dart';
import 'package:ac_techs/l10n/app_localizations_en.dart';

import '../../helpers/export_share_fake.dart';
import '../../helpers/pump_app.dart';

Future<Completer<void>> _openShare(WidgetTester tester, JobModel job) async {
  final completed = Completer<void>();
  await pumpApp(
    tester,
    Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            try {
              await JobShare.shareJob(context, job);
              completed.complete();
            } on Object catch (error, stack) {
              completed.completeError(error, stack);
            }
          },
          child: const Text('Share job'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Share job'));
  await tester.pumpAndSettle();
  return completed;
}

void main() {
  final share = ExportShareFake();
  final l = AppLocalizationsEn();
  setUpAll(share.install);
  setUp(share.reset);

  JobModel buildJob({
    String clientContact = '',
    String expenseNote = '',
    String note = '',
    InvoiceCharges? charges,
  }) {
    return JobModel(
      technicianId: 'tech-1',
      technicianName: 'Ahsan',
      invoiceNumber: 'INV-1',
      clientName: 'Client',
      clientContact: clientContact,
      expenseNote: expenseNote,
      note: note,
      charges: charges,
    );
  }

  group('JobShare.extractLocation', () {
    test('returns the delivery-note location tag when present', () {
      final job = buildJob(
        charges: const InvoiceCharges(deliveryNote: 'Building 4, Gate 2'),
        expenseNote: 'https://maps.app.goo.gl/abc123',
      );
      expect(JobShare.extractLocation(job), 'Building 4, Gate 2');
    });

    test('falls back to a maps link in the expense note', () {
      final job = buildJob(
        expenseNote: 'Drop at https://maps.app.goo.gl/abc123 please',
      );
      expect(JobShare.extractLocation(job), 'https://maps.app.goo.gl/abc123');
    });

    test('falls back to a maps link in the job note', () {
      final job = buildJob(note: 'see https://goo.gl/maps/xyz');
      expect(JobShare.extractLocation(job), 'https://goo.gl/maps/xyz');
    });

    test('returns empty string when no location is available', () {
      final job = buildJob(expenseNote: 'no link here', note: 'none');
      expect(JobShare.extractLocation(job), '');
    });

    test('prefers the location tag over an embedded maps link', () {
      final job = buildJob(
        charges: const InvoiceCharges(deliveryNote: 'Villa 12'),
        note: 'https://maps.google.com/?q=1,2',
      );
      expect(JobShare.extractLocation(job), 'Villa 12');
    });
  });

  group('JobShare.imageFileName', () {
    test('includes invoice and client name in the PNG filename', () {
      final job = buildJob();
      expect(JobShare.imageFileName(job), 'INV-1 - Client.png');
    });

    test('removes filesystem-unsafe characters and supplies fallbacks', () {
      final job = buildJob().copyWith(
        invoiceNumber: 'INV/2:*?',
        clientName: '  ',
      );
      expect(JobShare.imageFileName(job), 'INV2 - client.png');
    });
  });

  test(
    'message omits empty fields and Westernizes technician, date and location',
    () {
      final message = JobShare.buildMessage(
        buildJob(
          clientContact: '٠٥٥۱۲',
          charges: const InvoiceCharges(deliveryNote: ' Villa ٤ '),
        ).copyWith(
          invoiceNumber: 'INV-۱۲',
          clientName: 'Client ٣',
          companyName: 'Company ９',
          technicianName: 'Tech ٢',
          technicianPhone: '+۹۶۶۵۵۱۲۳۴۵۶۷',
          date: DateTime(2026, 12, 8),
        ),
        l,
      );
      expect(message, contains('${l.clientName}: Client 3'));
      expect(message, contains('${l.invoiceNumber}: INV-12'));
      expect(message, contains('${l.phone}: 05512'));
      expect(message, contains('${l.company}: Company 9'));
      expect(message, contains('Tech 2 (+966551234567)'));
      expect(message, contains('${l.location}: Villa 4'));
      expect(message, contains('2026'));
      expect(message, isNot(matches(RegExp('[٠-٩۰-۹０-９]'))));
      expect(
        JobShare.buildMessage(
          const JobModel(invoiceNumber: '', clientName: ''),
          l,
        ),
        '*${l.jobDetails}*',
      );
    },
  );

  test(
    'technician snapshot handles phone only, name only, and no roster assignment',
    () {
      expect(
        JobShare.technicianLine(
          const JobModel(
            invoiceNumber: '',
            clientName: '',
            technicianPhone: '+۹۲۰۱',
          ),
        ),
        '+9201',
      );
      expect(
        JobShare.technicianLine(
          const JobModel(
            invoiceNumber: '',
            clientName: '',
            technicianName: 'Tech ٢',
          ),
        ),
        'Tech 2',
      );
      expect(
        JobShare.technicianLine(
          const JobModel(invoiceNumber: '', clientName: ''),
        ),
        '',
      );
    },
  );

  test(
    'WhatsApp targets a normalized roster phone or the recipient chooser',
    () {
      const message = 'Invoice 12 & location https://maps.app.goo.gl/a?x=1';
      final direct = JobShare.whatsAppUri(
        const JobModel(
          invoiceNumber: '',
          clientName: '',
          technicianPhone: '٠٥٥١٢٣٤٥٦٧',
        ),
        message,
      );
      expect(direct.host, 'wa.me');
      expect(direct.path, '/966551234567');
      expect(direct.queryParameters['text'], message);
      final chooser = JobShare.whatsAppUri(
        const JobModel(
          invoiceNumber: '',
          clientName: '',
          technicianPhone: 'not a number',
        ),
        message,
      );
      expect(chooser.path, '/');
      expect(chooser.queryParameters['text'], message);
    },
  );

  testWidgets(
    'empty job reports nothing to share without opening an action sheet',
    (tester) async {
      final completed = await _openShare(
        tester,
        const JobModel(invoiceNumber: '', clientName: ''),
      );
      await completed.future;
      expect(find.text(l.nothingToShare), findsOneWidget);
      expect(find.text(l.shareViaWhatsApp), findsNothing);
      expect(share.calls, isEmpty);
    },
  );

  testWidgets('copy action writes the complete message and confirms success', (
    tester,
  ) async {
    String? copied;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map<Object?, Object?>)['text']! as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    final job = buildJob().copyWith(invoiceNumber: 'INV-۱۲');
    final completed = await _openShare(tester, job);
    await tester.tap(find.text(l.copyDetails));
    await tester.pumpAndSettle();
    await completed.future;
    expect(copied, JobShare.buildMessage(job, l));
    expect(copied, contains('INV-12'));
    expect(find.text(l.detailsCopied), findsOneWidget);
    expect(share.calls, isEmpty);
  });

  testWidgets('dismissing the share sheet performs no platform action', (
    tester,
  ) async {
    final completed = await _openShare(tester, buildJob());
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await completed.future;
    expect(share.calls, isEmpty);
  });

  for (final outcome in ['opened', 'unavailable', 'exception']) {
    testWidgets(
      'WhatsApp $outcome uses system sharing only when launch fails',
      (tester) async {
        const channel = MethodChannel('plugins.flutter.io/url_launcher');
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        final launches = <MethodCall>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          launches.add(call);
          if (outcome == 'exception') {
            throw PlatformException(code: 'not-installed');
          }
          return outcome == 'opened';
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        final job = buildJob().copyWith(technicianPhone: '+966551234567');
        final completed = await _openShare(tester, job);
        await tester.tap(find.text(l.shareViaWhatsApp));
        await tester.pumpAndSettle();
        await completed.future;
        expect(launches, hasLength(1));
        final args = launches.single.arguments as Map<Object?, Object?>;
        final uri = Uri.parse(args['url']! as String);
        expect(uri.path, '/966551234567');
        expect(uri.queryParameters['text'], JobShare.buildMessage(job, l));
        if (outcome == 'opened') {
          expect(share.calls, isEmpty);
        } else {
          expect(share.calls.single.text, JobShare.buildMessage(job, l));
          expect(share.calls.single.subject, l.jobDetails);
        }
      },
    );
  }

  testWidgets(
    'image action shares a decodable PNG with a safe native filename',
    (tester) async {
      await tester.runAsync(() async {
        final completed = await _openShare(
          tester,
          buildJob().copyWith(invoiceNumber: 'INV/۱۲', clientName: 'Client ٣'),
        );
        await tester.tap(find.text(l.shareAsImage));
        await tester.pumpAndSettle();
        await completed.future;
        final params = share.calls.single;
        expect(params.fileNameOverrides, ['INV12 - Client 3.png']);
        final file = params.files!.single;
        expect(file.mimeType, 'image/png');
        final bytes = await file.readAsBytes();
        expect(bytes.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        expect(frame.image.width, 1200);
        expect(frame.image.height, greaterThan(112));
        frame.image.dispose();
        codec.dispose();
      });
      expect(share.calls.single.text, l.jobDetails);
    },
  );
}
