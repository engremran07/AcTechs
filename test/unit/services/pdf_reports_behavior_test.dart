import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/pdf_generator.dart';
import 'package:ac_techs/core/services/pdf_report_content.dart';
import 'package:ac_techs/core/services/pdf_report_kit.dart';
import 'package:ac_techs/core/services/report_branding.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;

import 'pdf_report_test_support.dart';

final _day = DateTime(2026, 12, 8);

JobModel _job({
  String invoice = 'INV-123',
  DateTime? date,
  JobStatus status = JobStatus.completed,
  JobPaymentStatus payment = JobPaymentStatus.unpaid,
  bool deleted = false,
}) => JobModel(
  invoiceNumber: invoice,
  clientName: 'Client ٤٢',
  companyName: 'Cooling Company',
  technicianId: 'tech-a',
  technicianName: 'Ali',
  technicianPhone: '+966٥٥٥١٢٣٤٥٦',
  date: date ?? _day,
  acUnits: const [
    AcUnit(type: AppConstants.unitTypeSplitAc, quantity: 2),
    AcUnit(type: AppConstants.unitTypeWindowAc),
    AcUnit(type: AppConstants.unitTypeFreestandingAc),
    AcUnit(type: AppConstants.unitTypeCassetteAc),
    AcUnit(type: AppConstants.unitTypeUninstallOld),
    AcUnit(type: AppConstants.unitTypeUninstallSplit),
    AcUnit(type: AppConstants.unitTypeUninstallWindow),
    AcUnit(type: AppConstants.unitTypeUninstallFreestanding),
  ],
  charges: const InvoiceCharges(
    acBracket: true,
    bracketAmount: 125.5,
    deliveryCharge: true,
    deliveryAmount: 50,
  ),
  status: status,
  paymentStatus: payment,
  paidAt: payment == JobPaymentStatus.paid ? DateTime(2026, 12, 9) : null,
  isDeleted: deleted,
);

List<String> _texts(List<ReportCell> row) =>
    row.map((cell) => cell.text).toList();

String _cell(ReportTable table, int row, ReportLabel column) =>
    table.rows[row][table.columns.indexWhere((c) => c.label == column)].text;

int _pageCount(Uint8List bytes) =>
    RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes)).length;

String _pdfText(Uint8List bytes) => extractPdfReportText(bytes);

void _expectPdf(Uint8List bytes, {int? pages}) {
  expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
  expect(latin1.decode(bytes).trimRight(), endsWith('%%EOF'));
  expect(_pageCount(bytes), pages ?? greaterThan(0));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Uint8List font;
  setUpAll(() {
    font = File('assets\\fonts\\NotoNaskhArabic.ttf').readAsBytesSync();
  });
  tearDown(PdfReportKit.resetFontCache);

  group('jobs report content and saved document', () {
    test(
      'orders active jobs and prints normalized details and paid date',
      () async {
        final jobs = [
          _job(invoice: 'INV-B', date: DateTime(2026, 12, 9)),
          _job(invoice: 'HIDDEN-ARCHIVE', deleted: true),
          _job(invoice: 'INV-١٢٣', payment: JobPaymentStatus.paid),
          _job(invoice: 'INV-A'),
        ];
        final active = PdfReportContent.activeJobs(jobs);
        expect(active.map((j) => j.invoiceNumber), [
          'INV-A',
          'INV-١٢٣',
          'INV-B',
        ]);
        expect(jobs.first.invoiceNumber, 'INV-B');
        final table = PdfReportContent.jobsReportTable(active, null);
        expect(_cell(table, 1, ReportLabels.invoice), 'INV-123');
        expect(_cell(table, 1, ReportLabels.client), 'Client 42');
        expect(_cell(table, 1, ReportLabels.payment), 'Paid 09/12/2026');
        expect(_cell(table, 1, ReportLabels.charges), '175.50');
        expect(_cell(table, 1, ReportLabels.units), '9');
        expect(_cell(table, 1, ReportLabels.uninstall), '4');
        expect(table.totals![1].text, '3');

        final bytes = await PdfGenerator.generateJobsReport(
          jobs: jobs,
          fromDate: _day,
          toDate: DateTime(2026, 12, 9),
        );
        _expectPdf(bytes, pages: 1);
        final text = _pdfText(bytes);
        expect(text, contains('Jobs Report'));
        expect(text, contains('08/12/2026 - 09/12/2026'));
        expect(text, contains('Client 42'));
        expect(text, contains('Paid 09/12/2026'));
        expect(text, contains('+966555123456'));
        expect(text, contains('175.50'));
        expect(text, isNot(contains('HIDDEN-ARCHIVE')));
        expect(text.indexOf('INV-A'), lessThan(text.indexOf('INV-123')));
        expect(text.indexOf('INV-123'), lessThan(text.indexOf('INV-B')));
      },
    );

    test(
      'payment summaries exclude cancelled jobs and cash delivery',
      () async {
        final paid = _job(payment: JobPaymentStatus.paid).copyWith(
          charges: const InvoiceCharges(
            acBracket: true,
            bracketAmount: 125.5,
            deliveryCharge: true,
            deliveryAmount: 999,
            deliveryNote: 'Cash paid by customer',
          ),
        );
        final unpaid = _job(invoice: 'UNPAID');
        final cancelled = _job(
          invoice: 'CANCELLED',
          status: JobStatus.cancelled,
          payment: JobPaymentStatus.paid,
        );
        final totals = JobTotals.from([paid, unpaid, cancelled]);
        expect(totals.jobCount, 3);
        expect(totals.units, 27);
        expect(totals.charges, 476.5);
        expect(totals.paidCount, 1);
        expect(totals.unpaidCount, 1);
        expect(totals.paidUnits, 9);
        expect(totals.unpaidUnits, 9);
        expect(totals.paidCharges, 125.5);
        expect(totals.unpaidCharges, 175.5);
        expect(
          PdfReportContent.paymentStats(totals).map((stat) => stat.value),
          ['1 / 9 / SAR 126', '1 / 9 / SAR 176'],
        );
        final bytes = await PdfGenerator.generateJobsReport(
          jobs: [paid, unpaid, cancelled],
        );
        final text = _pdfText(bytes);
        expect(text, contains('1 / 9 / SAR 126'));
        expect(text, contains('1 / 9 / SAR 176'));
        expect(text, contains('Cancelled'));
        expect(text, isNot(contains('999')));
      },
    );

    test(
      'all lifecycle rows survive with blank zero cells and no technician',
      () async {
        final jobs = [
          for (final status in JobStatus.values)
            _job(invoice: status.name, status: status).copyWith(
              acUnits: [],
              charges: null,
              clientName: List.filled(50, 'A').join(),
              technicianName: '',
              technicianPhone: '',
            ),
        ];
        final table = PdfReportContent.jobsReportTable(jobs, null);
        expect(
          _cell(table, 0, ReportLabels.client),
          '${List.filled(37, 'A').join()}...',
        );
        expect(
          [
            for (var i = 0; i < jobs.length; i++)
              _cell(table, i, ReportLabels.status),
          ],
          ['Open', 'Completed', 'Partial', 'Postponed', 'Cancelled'],
        );
        for (var i = 0; i < jobs.length; i++) {
          expect(_cell(table, i, ReportLabels.units), isEmpty);
          expect(_cell(table, i, ReportLabels.charges), isEmpty);
          expect(_cell(table, i, ReportLabels.technician), isEmpty);
          expect(_cell(table, i, ReportLabels.payment), 'Unpaid');
        }
        final text = _pdfText(
          await PdfGenerator.generateJobsReport(jobs: jobs),
        );
        for (final label in [
          'Open',
          'Completed',
          'Partial',
          'Postponed',
          'Cancelled',
        ]) {
          expect(text, contains(label));
        }
      },
    );

    test(
      'an archived-only report shows an empty state without totals row',
      () async {
        final table = PdfReportContent.jobsReportTable([], null);
        expect(table.rows.single.first.text, 'No entries');
        expect(table.totals, isNull);
        final bytes = await PdfGenerator.generateJobsReport(
          jobs: [_job(invoice: 'DO-NOT-PRINT', deleted: true)],
        );
        _expectPdf(bytes, pages: 1);
        final text = _pdfText(bytes);
        expect(text, contains('No entries'));
        expect(text, contains('SAR 0'));
        expect(text, isNot(contains('DO-NOT-PRINT')));
      },
    );

    test(
      'large report runs the isolate path and repeats headers across pages',
      () async {
        final jobs = List.generate(
          75,
          (i) => _job(invoice: 'ROW-${i.toString().padLeft(3, '0')}'),
        );
        final bytes = await PdfGenerator.generateJobsReport(jobs: jobs);
        _expectPdf(bytes);
        expect(_pageCount(bytes), greaterThan(1));
        final text = _pdfText(bytes);
        expect(text, contains('ROW-000'));
        expect(text, contains('ROW-074'));
        expect(
          RegExp('Jobs Report').allMatches(text).length,
          _pageCount(bytes),
        );
        expect(RegExp('Invoice').allMatches(text).length, _pageCount(bytes));
        expect(text, contains('Page 1 of ${_pageCount(bytes)}'));
        expect(
          text,
          contains('Page ${_pageCount(bytes)} of ${_pageCount(bytes)}'),
        );
      },
    );
  });

  group('technician and company statements', () {
    test(
      'technician statement attributes repeated share types and shows identity',
      () async {
        final job = _job().copyWith(
          technicianShares: const [
            TechnicianShare(
              technicianId: 'tech-a',
              units: [
                AcUnit(type: AppConstants.unitTypeSplitAc),
                AcUnit(type: AppConstants.unitTypeSplitAc),
                AcUnit(type: AppConstants.unitTypeWindowAc),
              ],
            ),
            TechnicianShare(
              technicianId: 'tech-b',
              units: [AcUnit(type: AppConstants.unitTypeCassetteAc)],
            ),
          ],
        );
        final table = PdfReportContent.technicianStatementTable(
          [job],
          'tech-a',
          null,
        );
        expect(_cell(table, 0, ReportLabels.split), '2');
        expect(_cell(table, 0, ReportLabels.units), '3');
        expect(_cell(table, 0, ReportLabels.cassette), isEmpty);
        expect(
          table.columns.any((c) => c.label == ReportLabels.technician),
          isFalse,
        );
        final totals = JobTotals.from([job], technicianId: 'tech-a');
        expect(totals.units, 3);
        expect(JobTotals.from([job], technicianId: 'missing').units, 9);
        final bytes = await PdfGenerator.generateTechnicianStatement(
          technician: const TechnicianProfile(
            id: 'tech-a',
            name: 'Ali ۱۲',
            phones: [TechnicianPhone(e164: '+966555123456', isPrimary: true)],
          ),
          month: _day,
          jobs: [job],
        );
        _expectPdf(bytes, pages: 1);
        final text = _pdfText(bytes);
        expect(text, contains('Technician Monthly Statement'));
        expect(text, contains('December 2026'));
        expect(text, contains('Ali 12 +966555123456'));
        expect(text, contains('0 / 0 / SAR 0'));
        expect(text, contains('1 / 3 / SAR 176'));
      },
    );

    test(
      'company statement uses company branding and the custom invoice period',
      () async {
        final table = PdfReportContent.companyStatementTable([_job()], null);
        expect(
          table.columns.any((c) => c.label == ReportLabels.company),
          isFalse,
        );
        expect(
          table.columns.any((c) => c.label == ReportLabels.technician),
          isTrue,
        );
        final bytes = await PdfGenerator.generateCompanyStatement(
          company: const CompanyModel(name: 'Client Cooling'),
          month: _day,
          jobs: [_job()],
          periodLabel: '21/11/2026 - 20/12/2026',
          reportBranding: const ReportBrandingContext(
            serviceCompany: ReportBrandIdentity(
              name: 'Owner Cooling',
              phoneNumber: '+٩٦٦٥٥٥١٢٣٤٥٦',
              logoBase64: '!not base64!',
            ),
          ),
        );
        _expectPdf(bytes, pages: 1);
        final text = _pdfText(bytes);
        for (final value in [
          'Company Statement',
          'Owner Cooling',
          'Client Cooling',
          '+966555123456',
          '21/11/2026 - 20/12/2026',
          'INV-123',
        ]) {
          expect(text, contains(value));
        }
      },
    );

    test(
      'company default period and explicit client branding remain intact',
      () async {
        final bytes = await PdfGenerator.generateCompanyStatement(
          company: const CompanyModel(name: 'Unused company brand'),
          month: _day,
          jobs: [],
          reportBranding: const ReportBrandingContext(
            serviceCompany: ReportBrandIdentity(name: ''),
            clientCompany: ReportBrandIdentity(name: 'Explicit client'),
          ),
        );
        final text = _pdfText(bytes);
        expect(text, contains('December 2026'));
        expect(text, contains('Explicit client'));
        expect(text, contains('AC Techs'));
        expect(text, isNot(contains('Unused company brand')));
      },
    );

    test(
      'both brands render SVG and raster logos without losing identity',
      () async {
        final svg = base64Encode(
          utf8.encode(
            '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10">'
            '<rect width="10" height="10" fill="#00D4FF"/></svg>',
          ),
        );
        final png = base64Encode(
          image.encodePng(image.Image(width: 2, height: 2)),
        );
        for (final serviceUsesSvg in [true, false]) {
          final bytes = await PdfGenerator.generateCompanyStatement(
            company: const CompanyModel(name: 'Company'),
            month: _day,
            jobs: [_job()],
            reportBranding: ReportBrandingContext(
              serviceCompany: ReportBrandIdentity(
                name: 'Owner brand',
                logoBase64: serviceUsesSvg ? svg : png,
              ),
              clientCompany: ReportBrandIdentity(
                name: 'Client brand',
                logoBase64: serviceUsesSvg ? png : svg,
              ),
            ),
          );
          _expectPdf(bytes, pages: 1);
          final text = _pdfText(bytes);
          expect(text, contains('Owner brand'));
          expect(text, contains('Client brand'));
          expect(latin1.decode(bytes), contains('/Subtype/Image'));
        }
      },
    );
  });

  group('owner ledger PDF reports', () {
    final earnings = [
      EarningModel(
        category: 'Sold Scrap',
        amount: 100,
        note: 'Later income',
        date: DateTime(2026, 12, 9),
      ),
      EarningModel(
        category: 'Installed Bracket',
        amount: 40.25,
        note: 'Bracket ۱۲',
        technicianName: 'Ali',
        date: _day,
      ),
      EarningModel(
        category: 'HIDDEN-INCOME',
        amount: 9999,
        date: _day,
        isDeleted: true,
      ),
    ];
    final expenses = [
      ExpenseModel(
        category: 'House Rent',
        expenseType: 'home',
        amount: 90,
        note: 'Rent ١٢',
        date: DateTime(2026, 12, 9),
      ),
      ExpenseModel(category: 'Petrol', amount: 20.5, date: _day),
      ExpenseModel(
        category: 'HIDDEN-EXPENSE',
        amount: 8888,
        date: _day,
        isDeleted: true,
      ),
    ];
    final installs = [
      AcInstallModel(
        splitShare: 2,
        splitTotal: 4,
        windowShare: 1,
        windowTotal: 2,
        date: _day,
      ),
      AcInstallModel(
        splitShare: 99,
        splitTotal: 99,
        date: _day,
        isDeleted: true,
      ),
    ];

    test(
      'monthly report groups by calendar day and calculates work/home/net',
      () async {
        final monthTable = PdfReportContent.inOutMonthTable(
          [
            earnings[0],
            earnings[1],
            EarningModel(amount: 9.75, date: DateTime(2026, 12, 8, 23, 59)),
          ],
          expenses.take(2).toList(),
          null,
        );
        expect(_texts(monthTable.rows[0]), [
          '08/12/2026',
          '50',
          '20.50',
          '0',
          '20.50',
          '29.50',
        ]);
        expect(_texts(monthTable.rows[1]), [
          '09/12/2026',
          '100',
          '0',
          '90',
          '90',
          '10',
        ]);
        expect(_texts(monthTable.totals!), [
          'Total',
          '150',
          '20.50',
          '90',
          '110.50',
          '39.50',
        ]);

        final bytes = await PdfGenerator.generateInOutReport(
          earnings: earnings,
          expenses: expenses,
          installs: installs,
          date: _day,
          monthly: true,
        );
        _expectPdf(bytes);
        final text = _pdfText(bytes);
        for (final value in [
          'Monthly In / Out Report',
          'December 2026',
          'SAR 140',
          'SAR 21',
          'SAR 90',
          'SAR 30',
          '140.25',
          '110.50',
          '29.75',
          'Bracket 12 - Ali',
          'Rent 12',
          '2 / 4',
          '1 / 2',
        ]) {
          expect(text, contains(value));
        }
        expect(text, isNot(contains('HIDDEN-')));
        expect(text, isNot(contains('99 / 99')));
        expect(
          text.indexOf('Bracket 12'),
          lessThan(text.indexOf('Later income')),
        );
      },
    );

    test(
      'daily losses are signed and installs total personal/invoice units',
      () async {
        final table = PdfReportContent.installsTable([
          installs.first,
          AcInstallModel(
            freestandingShare: 1,
            freestandingTotal: 3,
            date: _day,
          ),
        ], null);
        expect(_texts(table.rows.first), [
          '08/12/2026',
          '2 / 4',
          '1 / 2',
          '',
          '3',
          '6',
        ]);
        expect(_texts(table.totals!), ['Total', '', '', '', '4', '9']);
        final bytes = await PdfGenerator.generateInOutReport(
          earnings: [EarningModel(amount: 10, date: _day)],
          expenses: [ExpenseModel(amount: 30, category: 'Tools', date: _day)],
          installs: installs,
          date: _day,
        );
        _expectPdf(bytes, pages: 1);
        final text = _pdfText(bytes);
        expect(text, contains('Daily In / Out Report'));
        expect(text, contains('08/12/2026'));
        expect(text, contains('-SAR 20'));
        expect(text, contains('Tools'));
        expect(text, contains('AC Installs'));
        expect(text, isNot(contains('Summary')));
        final month = PdfReportContent.inOutMonthTable(
          [const EarningModel(amount: 10)],
          [const ExpenseModel(amount: 30)],
          null,
        );
        expect(month.rows.single.last.text, '-20');
      },
    );

    test(
      'empty monthly report renders all sections and clear empty states',
      () async {
        final bytes = await PdfGenerator.generateInOutReport(
          earnings: [],
          expenses: [],
          date: _day,
          monthly: true,
        );
        _expectPdf(bytes, pages: 1);
        final text = _pdfText(bytes);
        expect(RegExp('No entries').allMatches(text).length, 4);
        expect(text, contains('In (Earnings)'));
        expect(text, contains('Out (Expenses)'));
        expect(text, contains('AC Installs'));
        expect(text, contains('SAR 0'));
      },
    );
  });

  group('bilingual PDF layout', () {
    for (final language in ReportLanguage.values) {
      test(
        '${language.code} embeds bundled font and preserves bilingual content',
        () async {
          final job = _job(payment: JobPaymentStatus.paid).copyWith(
            clientName: 'عميل ١٢',
            technicianName: 'علی ۳۴',
            paymentStatus: JobPaymentStatus.paid,
            paidAt: null,
          );
          final table = PdfReportContent.jobsReportTable([job], language);
          final paymentIndex = table.columns.indexWhere(
            (c) => c.label == ReportLabels.payment,
          );
          expect(table.rows.single[paymentIndex].text, 'Paid');
          expect(
            table.rows.single[paymentIndex].local,
            ReportLabels.paid.local(language),
          );
          expect(_cell(table, 0, ReportLabels.client), 'عميل 12');
          expect(_cell(table, 0, ReportLabels.technician), 'علی 34');
          final bytes = await PdfGenerator.generateJobsReport(
            jobs: [job],
            language: language,
            rtlFontBytes: font,
          );
          _expectPdf(bytes, pages: 1);
          expect(latin1.decode(bytes), contains('/FontFile2'));
          final savedText = _pdfText(bytes);
          expect(savedText, contains('Jobs Report'));
          expect(savedText, contains('12'));
          expect(
            savedText,
            isNot(matches(RegExp(r'[\u0660-\u0669\u06f0-\u06f9]'))),
          );

          final ledger = PdfReportContent.expensesTable([
            ExpenseModel(category: 'Petrol', amount: 25.5, date: _day),
            ExpenseModel(
              category: 'House Rent',
              expenseType: 'home',
              amount: 100,
              date: _day,
            ),
          ], language);
          expect(
            ledger.rows.first[1].local,
            language == ReportLanguage.arabic ? 'وقود' : 'پٹرول',
          );
          expect(ledger.rows.first[2].local, ReportLabels.work.local(language));
          expect(ledger.rows.last[2].local, ReportLabels.home.local(language));
          expect(ledger.totals!.last.text, '125.50');
          final earnings = PdfReportContent.earningsTable([
            EarningModel(category: 'Sold Scrap', amount: 50, date: _day),
          ], language);
          expect(earnings.rows.single[1].local, isNotEmpty);
          expect(earnings.totals!.last.text, '50');
          final ledgerBytes = await PdfGenerator.generateInOutReport(
            earnings: [
              EarningModel(category: 'Sold Scrap', amount: 50, date: _day),
            ],
            expenses: [
              ExpenseModel(category: 'Petrol', amount: 25.5, date: _day),
            ],
            date: _day,
            installs: [
              AcInstallModel(splitShare: 1, splitTotal: 2, date: _day),
            ],
            language: language,
            rtlFontBytes: font,
            monthly: true,
          );
          _expectPdf(ledgerBytes);
          expect(latin1.decode(ledgerBytes), contains('/FontFile2'));
          expect(_pdfText(ledgerBytes), contains('Monthly In / Out Report'));
          expect(_pdfText(ledgerBytes), contains('25.50'));
        },
      );
    }

    test(
      'Arabic data selects bundled font even in an English report',
      () async {
        final first = PdfReportKit.loadRtlFontBytes();
        final second = PdfReportKit.loadRtlFontBytes();
        expect(identical(first, second), isTrue);
        expect(await first, orderedEquals(font));
        final bytes = await PdfGenerator.generateJobsReport(
          jobs: [_job().copyWith(clientName: 'عميل ١٢٣')],
        );
        _expectPdf(bytes, pages: 1);
        expect(latin1.decode(bytes), contains('/FontFile2'));
        expect(
          await PdfReportKit.fontBytesFor(
            language: null,
            dataText: ['Latin only'],
          ),
          isNull,
        );
      },
    );
  });
}
