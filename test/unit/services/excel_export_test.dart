// ExcelExport workbook builders (solo model): jobs sheet + per-technician and
// per-company statements, In/Out summary math, archived-row exclusion, and
// header translation.
import 'dart:typed_data';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/excel_export.dart';
import 'package:ac_techs/core/services/report_branding.dart';
import 'package:ac_techs/core/services/xlsx_reader.dart';
import 'package:excel/excel.dart' as excel_pkg;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/export_share_fake.dart';

/// All non-empty cell texts of a sheet, row by row.
List<List<String>> sheetRows(excel_pkg.Sheet sheet) => [
  for (final row in sheet.rows)
    [
      for (final cell in row)
        if (cell?.value != null) cell!.value.toString(),
    ],
];

bool sheetContains(excel_pkg.Sheet sheet, String text) =>
    sheetRows(sheet).any((row) => row.contains(text));

List<String>? rowWith(excel_pkg.Sheet sheet, String first) {
  for (final row in sheetRows(sheet)) {
    if (row.isNotEmpty && row.first == first) return row;
  }
  return null;
}

JobModel job({
  String invoice = 'INV-100',
  String technicianName = 'Tech One',
  String companyName = 'AC Co',
  bool isDeleted = false,
}) => JobModel(
  invoiceNumber: invoice,
  clientName: 'Client',
  clientContact: '0500',
  technicianId: 'tech-1',
  technicianName: technicianName,
  companyId: 'company-1',
  companyName: companyName,
  acUnits: const [AcUnit(type: 'Split AC', quantity: 2)],
  date: DateTime(2026, 4, 1),
  isDeleted: isDeleted,
);

void main() {
  final generatedAt = DateTime(2026, 4, 2, 9);
  final share = ExportShareFake();
  setUpAll(share.install);
  setUp(share.reset);

  group('buildJobsWorkbook', () {
    test('writes the jobs table with headers, data and a totals row', () {
      final workbook = ExcelExport.buildJobsWorkbook(
        jobs: [job()],
        generatedAt: generatedAt,
      );

      final sheet = workbook['Jobs'];
      expect(sheetContains(sheet, 'Jobs Report'), isTrue);
      for (final header in [
        'Invoice',
        'Company',
        'Technician',
        'Payment Status',
        'Total Units',
      ]) {
        expect(sheetContains(sheet, header), isTrue, reason: header);
      }
      expect(sheetContains(sheet, 'INV-100'), isTrue);
      expect(sheetContains(sheet, 'Tech One'), isTrue);
      expect(rowWith(sheet, 'Totals'), isNotNull);
    });

    test('adds one statement sheet per technician and per company', () {
      final workbook = ExcelExport.buildJobsWorkbook(
        jobs: [job()],
        generatedAt: generatedAt,
      );

      final names = workbook.sheets.keys.toList();
      expect(names, contains('Jobs'));
      expect(names.where((n) => n.contains('Tech One')), isNotEmpty);
      expect(names.where((n) => n.contains('AC Co')), isNotEmpty);
    });

    test('excludes archived jobs from every sheet', () {
      final workbook = ExcelExport.buildJobsWorkbook(
        jobs: [
          job(),
          job(invoice: 'INV-GONE', isDeleted: true),
        ],
        generatedAt: generatedAt,
      );

      for (final name in workbook.sheets.keys) {
        expect(
          sheetContains(workbook[name], 'INV-GONE'),
          isFalse,
          reason: name,
        );
      }
    });
  });

  group('buildInOutWorkbook', () {
    test('splits expenses by type and computes the summary math', () {
      final workbook = ExcelExport.buildInOutWorkbook(
        earnings: [
          EarningModel(category: 'Bracket', amount: 300, date: generatedAt),
        ],
        expenses: [
          ExpenseModel(category: 'Fuel', amount: 100, date: generatedAt),
          ExpenseModel(
            category: 'Groceries',
            amount: 40,
            expenseType: 'home',
            date: generatedAt,
          ),
          ExpenseModel(
            category: 'Archived',
            amount: 999,
            isDeleted: true,
            date: generatedAt,
          ),
        ],
        reportDate: generatedAt,
        generatedAt: generatedAt,
      );

      expect(
        workbook.sheets.keys,
        containsAll(['Earnings', 'Work Expenses', 'Home Expenses', 'Summary']),
      );
      expect(sheetContains(workbook['Work Expenses'], 'Fuel'), isTrue);
      expect(sheetContains(workbook['Home Expenses'], 'Groceries'), isTrue);
      expect(sheetContains(workbook['Work Expenses'], 'Archived'), isFalse);

      final summary = workbook['Summary'];
      expect(rowWith(summary, 'Total Income')?.last, '300.0');
      expect(rowWith(summary, 'Total Expenses')?.last, '140.0');
      expect(rowWith(summary, 'Net Balance')?.last, '160.0');
    });
  });

  group('buildAcInstallsWorkbook', () {
    test('writes install rows and sums the totals row', () {
      final workbook = ExcelExport.buildAcInstallsWorkbook(
        installs: [
          AcInstallModel(
            technicianName: 'Tech One',
            splitTotal: 4,
            splitShare: 2,
            date: generatedAt,
          ),
          AcInstallModel(
            technicianName: 'Tech Two',
            splitTotal: 3,
            splitShare: 3,
            date: generatedAt,
          ),
        ],
        generatedAt: generatedAt,
      );

      final sheet = workbook['AC Installs'];
      expect(sheetContains(sheet, 'Tech Two'), isTrue);
      final totals = rowWith(sheet, 'Totals');
      expect(totals, isNotNull);
      expect(totals, containsAll(['7', '5']));
    });
  });

  group('translateHeader', () {
    test('returns localized text for ur and ar and echoes unknown keys', () {
      final en = ExcelExport.translateHeader('Invoice', ExcelLanguage.english);
      final ur = ExcelExport.translateHeader('Invoice', ExcelLanguage.urdu);
      final ar = ExcelExport.translateHeader('Invoice', ExcelLanguage.arabic);
      expect(en, 'Invoice');
      expect(ur, isNot('Invoice'));
      expect(ar, isNot('Invoice'));
      expect(ur, isNot(ar));
      expect(
        ExcelExport.translateHeader('Unknown Header', ExcelLanguage.urdu),
        'Unknown Header',
      );
    });
  });

  group('serialized financial reports', () {
    excel_pkg.Excel roundTrip(excel_pkg.Excel workbook) {
      final decoded = XlsxReader.tryDecode(
        Uint8List.fromList(workbook.save()!),
      );
      expect(decoded, isNotNull);
      return decoded!;
    }

    test('formula-like job text remains a literal text cell after export', () {
      for (final value in ['=1+1', '+1+1', '-1+1', '@SUM(A1:A2)']) {
        final workbook = roundTrip(
          ExcelExport.buildJobsWorkbook(
            jobs: [job(invoice: value)],
            generatedAt: generatedAt,
          ),
        );
        final sheet = workbook['Jobs'];
        final invoiceColumn = sheetRows(
          sheet,
        ).firstWhere((row) => row.contains('Invoice')).indexOf('Invoice');
        final row = sheet.rows.firstWhere(
          (cells) => cells.any((cell) => cell?.value.toString() == value),
        );
        final cell = row[invoiceColumn]!;

        expect(cell.value, isA<excel_pkg.TextCellValue>());
        expect(cell.value.toString(), value);
      }
    });

    test(
      'earnings roundtrip preserves typed amounts and blanks, branding and Western text',
      () {
        final workbook = roundTrip(
          ExcelExport.buildEarningsWorkbook(
            earnings: [
              EarningModel(
                category: 'Service ٢',
                amount: 125.75,
                technicianName: 'Tech ۳',
                date: generatedAt,
                note: 'Invoice ٤\npaid',
              ),
              const EarningModel(category: 'Zero', amount: 0),
              const EarningModel(
                category: 'Archived',
                amount: 900,
                isDeleted: true,
              ),
            ],
            language: ExcelLanguage.arabic,
            generatedAt: generatedAt,
            reportBranding: const ReportBrandingContext(
              serviceCompany: ReportBrandIdentity(
                name: ' AC ٢ ',
                phoneNumber: '٠٥٥',
              ),
              clientCompany: ReportBrandIdentity(name: 'Buyer ۳'),
            ),
          ),
        );
        expect(workbook.sheets.keys, ['Earnings']);
        final sheet = workbook['Earnings'];
        expect(rowWith(sheet, 'Service Company')?[1], 'AC 2');
        expect(rowWith(sheet, 'Service Phone')?[1], '055');
        expect(rowWith(sheet, 'Client Company')?[1], 'Buyer 3');
        expect(rowWith(sheet, 'Generated At')?[1], '02/04/2026  09:00');
        expect(rowWith(sheet, 'Service 2'), [
          'Service 2',
          '125.75',
          'Tech 3',
          '02/04/2026',
          'Invoice 4 paid',
        ]);
        final amount = sheet.rows
            .firstWhere((row) => row.first?.value.toString() == 'Service 2')[1]!
            .value;
        expect(amount, isA<excel_pkg.DoubleCellValue>());
        expect(
          rowWith(sheet, 'Zero')?.skip(1).every((cell) => cell.isEmpty),
          isTrue,
        );
        expect(sheetContains(sheet, 'Archived'), isFalse);
        expect(rowWith(sheet, 'Totals')?[1], '125.75');
        expect(sheetContains(sheet, 'المبلغ (ريال)'), isTrue);
      },
    );

    test(
      'expense summary separates today from other dates and excludes archived amounts',
      () {
        final workbook = roundTrip(
          ExcelExport.buildExpensesWorkbook(
            expenses: [
              ExpenseModel(category: 'Fuel', amount: 10.5, date: generatedAt),
              ExpenseModel(
                category: 'Old fuel',
                amount: 20,
                date: DateTime(2026, 4, 1),
              ),
              const ExpenseModel(category: 'Undated', amount: 7.25),
              ExpenseModel(
                category: 'Home',
                amount: 4.5,
                expenseType: 'home',
                date: generatedAt,
              ),
              ExpenseModel(
                category: 'Prior home',
                amount: 3,
                expenseType: 'home',
                date: DateTime(2026, 3, 2),
              ),
              ExpenseModel(
                category: 'Hidden',
                amount: 999,
                date: generatedAt,
                isDeleted: true,
              ),
            ],
            generatedAt: generatedAt,
            language: ExcelLanguage.urdu,
          ),
        );
        final summary = workbook['Summary'];
        expect(rowWith(summary, 'Work Expenses'), [
          'Work Expenses',
          '10.5',
          '37.75',
        ]);
        expect(rowWith(summary, 'Home Expenses'), [
          'Home Expenses',
          '4.5',
          '7.5',
        ]);
        expect(rowWith(summary, 'Totals'), ['Totals', '15', '45.25']);
        expect(sheetContains(workbook['Work Expenses'], 'Home'), isFalse);
        expect(sheetContains(workbook['Home Expenses'], 'Fuel'), isFalse);
        for (final sheet in workbook.sheets.values) {
          expect(sheetContains(sheet, 'Hidden'), isFalse);
        }
      },
    );

    test(
      'statement sheets group by identity and sanitize colliding long names without losing jobs',
      () {
        const longName = 'Very long technician name [group]/0123456789';
        final jobs = [
          job(
            invoice: 'A',
          ).copyWith(technicianId: 'one', technicianName: longName),
          job(
            invoice: 'B',
          ).copyWith(technicianId: 'two', technicianName: longName),
          job(invoice: 'C').copyWith(
            technicianId: '',
            technicianName: '',
            technicianPhone: '٠٥٥',
          ),
          job(
            invoice: 'D',
          ).copyWith(technicianId: '', technicianName: '', technicianPhone: ''),
          job(invoice: 'E').copyWith(technicianId: '', technicianName: 'Case'),
          job(invoice: 'F').copyWith(technicianId: '', technicianName: 'case'),
        ];
        final techs = roundTrip(
          ExcelExport.buildTechnicianStatementsWorkbook(
            jobs: jobs,
            generatedAt: generatedAt,
          ),
        );
        expect(techs.sheets, hasLength(4));
        expect(techs.sheets.keys.toSet(), hasLength(4));
        for (final entry in techs.sheets.entries) {
          expect(entry.key.length, lessThanOrEqualTo(31));
          expect(entry.key, isNot(matches(RegExp(r'[\[\]:*?/\\]'))));
        }
        expect(techs.sheets.keys.any((name) => name.endsWith(' (2)')), isTrue);
        final phoneSheet = techs.sheets.values.singleWhere(
          (sheet) => sheetContains(sheet, 'C'),
        );
        expect(rowWith(phoneSheet, 'Technician')?[1], '055');
        expect(sheetContains(phoneSheet, 'D'), isTrue);
        final caseSheet = techs.sheets.values.singleWhere(
          (sheet) => sheetContains(sheet, 'E'),
        );
        expect(sheetContains(caseSheet, 'F'), isTrue);

        final companies = roundTrip(
          ExcelExport.buildCompanyStatementsWorkbook(
            jobs: [
              job(
                invoice: 'No company',
              ).copyWith(companyId: '', companyName: ''),
              job(
                invoice: 'First',
              ).copyWith(companyId: '', companyName: 'AC ٢'),
              job(
                invoice: 'Second',
              ).copyWith(companyId: '', companyName: 'ac 2'),
            ],
            generatedAt: generatedAt,
          ),
        );
        expect(companies.sheets, hasLength(2));
        expect(companies.sheets.keys, contains('Co - No company'));
        final company = companies.sheets.values.singleWhere(
          (sheet) => sheetContains(sheet, 'First'),
        );
        expect(sheetContains(company, 'Second'), isTrue);
      },
    );

    test(
      'empty statement exports retain meaningful sheets and unnamed roster labels',
      () {
        final techs = ExcelExport.buildTechnicianStatementsWorkbook(jobs: []);
        final companies = ExcelExport.buildCompanyStatementsWorkbook(jobs: []);
        expect(techs.sheets.keys, ['Technicians']);
        expect(companies.sheets.keys, ['Companies']);
        final unassigned = ExcelExport.buildTechnicianStatementsWorkbook(
          jobs: [
            const JobModel(invoiceNumber: 'Unassigned invoice', clientName: ''),
          ],
        );
        expect(unassigned.sheets.keys, ['Tech - Unassigned']);
      },
    );

    test(
      'job amounts, lifecycle and payment dates survive Excel roundtrip',
      () {
        final workbook = roundTrip(
          ExcelExport.buildJobsWorkbook(
            jobs: [
              for (final status in JobStatus.values)
                job(invoice: status.name).copyWith(
                  status: status,
                  paymentStatus: status == JobStatus.completed
                      ? JobPaymentStatus.paid
                      : JobPaymentStatus.unpaid,
                  paidAt: generatedAt,
                  charges: const InvoiceCharges(
                    acBracket: true,
                    bracketCount: 2,
                    bracketAmount: 25.5,
                    deliveryCharge: true,
                    deliveryAmount: 10,
                  ),
                  acUnits: const [
                    AcUnit(type: 'Split AC', quantity: 2),
                    AcUnit(type: 'Custom equipment', quantity: 3),
                  ],
                ),
            ],
            includeStatements: false,
            generatedAt: generatedAt,
          ),
        );
        expect(workbook.sheets.keys, ['Jobs']);
        final sheet = workbook['Jobs'];
        final headers = sheetRows(
          sheet,
        ).firstWhere((row) => row.contains('Payment Status'));
        final data = sheetRows(
          sheet,
        ).firstWhere((row) => row.contains('completed'));
        String value(String label) => data[headers.indexOf(label)];
        expect(value('Total Units'), '5');
        expect(value('Other Units'), '3');
        expect(value('Bracket Amount'), '25.5');
        expect(num.parse(value('Delivery Amount')), 10);
        expect(value('Status'), 'Completed');
        expect(value('Payment Status'), 'Paid');
        expect(value('Paid At'), '02/04/2026');
        final unpaid = sheetRows(
          sheet,
        ).firstWhere((row) => row.contains('open'));
        expect(unpaid[headers.indexOf('Paid At')], '');
        expect(
          rowWith(sheet, 'Totals')?[headers.indexOf('Bracket Amount')],
          '127.5',
        );
      },
    );

    test(
      'daily combined report includes live install shares and negative net balance',
      () {
        final workbook = roundTrip(
          ExcelExport.buildInOutWorkbook(
            earnings: const [
              EarningModel(amount: 10),
              EarningModel(amount: 1000, isDeleted: true),
            ],
            expenses: const [ExpenseModel(amount: 25)],
            reportDate: generatedAt,
            generatedAt: generatedAt,
            dailyMode: true,
            acInstalls: const [
              AcInstallModel(
                windowTotal: 5,
                windowShare: 2,
                freestandingTotal: 3,
                freestandingShare: 1,
              ),
              AcInstallModel(windowTotal: 100, isDeleted: true),
            ],
          ),
        );
        expect(
          sheetContains(workbook['Summary'], 'Daily In/Out Report'),
          isTrue,
        );
        expect(num.parse(rowWith(workbook['Summary'], 'Net Balance')![1]), -15);
        final totals = rowWith(workbook['AC Installs'], 'Totals')!;
        expect(totals.sublist(4, 10), ['5', '2', '3', '1', '8', '3']);
      },
    );
  });

  group('Excel sharing boundary', () {
    final exports = <String, Future<void> Function()>{
      'jobs_report': () => ExcelExport.exportJobsToExcel(
        jobs: [job()],
        includeStatements: false,
      ),
      'earnings_report': () => ExcelExport.exportEarningsToExcel(
        earnings: const [EarningModel(category: 'Income ٢', amount: 27.5)],
      ),
      'expenses_report': () => ExcelExport.exportExpensesToExcel(
        expenses: const [ExpenseModel(category: 'Fuel ٣', amount: 8)],
      ),
      'daily_inout': () => ExcelExport.exportInOutToExcel(
        earnings: [],
        expenses: [],
        reportDate: generatedAt,
        dailyMode: true,
      ),
      'monthly_inout': () => ExcelExport.exportInOutToExcel(
        earnings: [],
        expenses: [],
        reportDate: generatedAt,
      ),
      'ac_installs_report': () =>
          ExcelExport.exportAcInstallsToExcel(installs: []),
    };
    for (final entry in exports.entries) {
      test('${entry.key} shares a named, readable XLSX attachment', () async {
        await entry.value();
        final params = share.calls.single;
        final file = params.files!.single;
        expect(
          params.fileNameOverrides!.single,
          matches(RegExp('^${entry.key}_\\d{4}_\\d{2}_\\d{2}\\.xlsx\$')),
        );
        expect(
          file.mimeType,
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        );
        final workbook = XlsxReader.tryDecode(await file.readAsBytes());
        expect(workbook, isNotNull);
        expect(workbook!.sheets, isNotEmpty);
        if (entry.key == 'earnings_report') {
          expect(rowWith(workbook['Earnings'], 'Income 2')?[1], '27.5');
        }
        if (entry.key == 'expenses_report') {
          expect(
            num.parse(rowWith(workbook['Work Expenses'], 'Fuel 3')![1]),
            8,
          );
        }
      });
    }
    test(
      'share failure is surfaced to the caller rather than reported as success',
      () async {
        final error = StateError('share unavailable');
        share.failure = error;
        await expectLater(
          ExcelExport.exportEarningsToExcel(earnings: []),
          throwsA(same(error)),
        );
      },
    );
  });
}
