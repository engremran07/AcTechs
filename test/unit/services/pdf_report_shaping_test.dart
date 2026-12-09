import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/pdf_generator.dart';
import 'package:ac_techs/core/services/pdf_report_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

import 'pdf_report_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Uint8List font;
  final day = DateTime(2026, 12, 8);

  setUpAll(() {
    font = File('assets\\fonts\\NotoNaskhArabic.ttf').readAsBytesSync();
  });

  test(
    'exact Arabic empty-state text retains lam-alef and joined letters',
    () async {
      final bytes = await PdfReportKit.render(
        fontBytes: font,
        language: ReportLanguage.arabic,
        title: ReportLabels.jobsReportTitle,
        body: (_) => [
          PdfReportKit.text(
            'لا توجد قيود',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      );
      final text = extractPdfReportText(bytes);
      expect(text, contains('\ufefb'));
      expect(text, contains('\ufea9\ufeee\ufef4\ufed7'));
      expect(text, contains('\ufeaa\ufe9f\ufeee\ufe97'));
    },
  );

  for (final language in ReportLanguage.values) {
    test(
      'empty ${language.code} jobs and ledger PDFs contain their empty states',
      () async {
        final reports = [
          await PdfGenerator.generateJobsReport(
            jobs: [],
            language: language,
            rtlFontBytes: font,
          ),
          await PdfGenerator.generateInOutReport(
            earnings: [],
            expenses: [],
            installs: [],
            date: day,
            monthly: true,
            language: language,
            rtlFontBytes: font,
          ),
          await PdfGenerator.generateTechnicianStatement(
            technician: const TechnicianProfile(name: 'Ali'),
            month: day,
            jobs: [],
            language: language,
            rtlFontBytes: font,
          ),
          await PdfGenerator.generateCompanyStatement(
            company: const CompanyModel(name: 'Cooling'),
            month: day,
            jobs: [],
            language: language,
            rtlFontBytes: font,
          ),
        ];
        for (var i = 0; i < reports.length; i++) {
          final bytes = reports[i];
          expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
          final text = extractPdfReportText(bytes);
          expect('No entries'.allMatches(text).length, i == 1 ? 4 : 1);
          if (language == ReportLanguage.arabic) {
            expect('\ufefb'.allMatches(text).length, i == 1 ? 4 : 1);
            expect(text, contains('\ufea9\ufeee\ufef4\ufed7'));
          } else {
            expect(text, contains('\ufb9f\ufbff\ufba9\ufee7'));
          }
        }
      },
    );
  }

  test(
    'Arabic and Urdu joined letters keep Western digit runs in mixed text',
    () async {
      final bytes = await PdfReportKit.render(
        fontBytes: font,
        language: null,
        title: ReportLabels.jobsReportTitle,
        body: (_) => [
          PdfReportKit.text(
            'سلام ١٢٣',
            style: const pw.TextStyle(fontSize: 10),
          ),
          PdfReportKit.text('علی ۱۲۳', style: const pw.TextStyle(fontSize: 10)),
          PdfReportKit.text('سَلَامٌ', style: const pw.TextStyle(fontSize: 10)),
        ],
      );
      final text = extractPdfReportText(bytes);
      expect(text, contains('\ufee1\ufefc\ufeb3'));
      expect(text, contains('\ufbfd\ufee0\ufecb'));
      expect('123'.allMatches(text).length, 2);
      expect('َ'.allMatches(text).length, 2);
      expect('ٌ'.allMatches(text).length, 1);
      expect(text, isNot(matches(RegExp(r'[\u0660-\u0669\u06f0-\u06f9]'))));
    },
  );
}
