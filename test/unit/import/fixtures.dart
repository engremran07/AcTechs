/// In-memory spreadsheet fixtures for three imaginary companies whose sheets
/// are laid out differently (rows are normalized strings, as the reader
/// returns them).
library;

List<String> _row(List<String> cells, int width) => [
  ...cells,
  for (var i = cells.length; i < width; i++) '',
];

/// Company A: English headers, banner rows above the header, Western digits,
/// dd/MM/yyyy dates (the 13th proves day-first), a `Tech` column.
List<List<String>> companyASheet() => [
  _row(['Cool Breeze Trading Co.'], 11),
  _row([], 11),
  _row(['Daily installation report'], 11),
  [
    'Date',
    'Invoice No.',
    'Customer Name',
    'Mobile',
    'Tech',
    'Split',
    'Window',
    'Delivery',
    'Status',
    'Payment',
    'Remarks',
  ],
  [
    '08/12/2026',
    'INV-1001',
    'Ahmed Khan',
    '0300 1234567',
    'Ali',
    '2',
    '1',
    '50',
    'Completed',
    'Paid',
    '',
  ],
  [
    '09/12/2026',
    'INV-1002',
    'Sara',
    '0501234567',
    'Bilal',
    '1',
    '',
    '',
    'Pending',
    'Unpaid',
    'call first',
  ],
  [
    '13/12/2026',
    'INV-1003',
    'Omar',
    '+92 321 7654321',
    'Ali',
    '',
    '3',
    '',
    'Done',
    'paid',
    '',
  ],
];

/// Company A's next-month file: same headers, different column order.
List<List<String>> companyAReorderedSheet() => [
  [
    'Invoice No.',
    'Date',
    'Tech',
    'Customer Name',
    'Split',
    'Window',
    'Mobile',
    'Payment',
    'Status',
    'Delivery',
    'Remarks',
  ],
  [
    'INV-1101',
    '14/01/2027',
    'Ali',
    'Hina',
    '1',
    '',
    '0300 1112233',
    'Unpaid',
    'Open',
    '',
    '',
  ],
  [
    'INV-1102',
    '15/01/2027',
    'Bilal',
    'Zubair',
    '',
    '2',
    '0311 2223344',
    'Paid',
    'Completed',
    '25',
    '',
  ],
];

/// Company B: Arabic headers and Arabic-Indic digits, a title row, and no
/// address/contact-name/remarks columns.
List<List<String>> companyBSheet() => [
  _row(['تقرير التركيب اليومي'], 9),
  [
    'التاريخ',
    'رقم الفاتورة',
    'اسم العميل',
    'الجوال',
    'الفني',
    'سبلت',
    'شباك',
    'حالة الدفع',
    'الحالة',
  ],
  [
    '٠٨/١٢/٢٠٢٦',
    '٢٠٠١',
    'محمد العتيبي',
    '٠٥٠١٢٣٤٥٦٧',
    'سعيد',
    '٢',
    '٠',
    'مدفوع',
    'مكتمل',
  ],
  [
    '٠٩/١٢/٢٠٢٦',
    '٢٠٠٢',
    'خالد',
    '٠٥٥٥٥٥٥٥٥٥',
    'سعيد',
    '',
    '١',
    'غير مدفوع',
    'مؤجل',
  ],
];

/// Company C: Urdu headers, a split column with no header, and a duplicated
/// `نوٹ` header; ISO dates.
List<List<String>> companyCSheet() => [
  [
    'تاریخ',
    'انوائس نمبر',
    'گاہک کا نام',
    'موبائل نمبر',
    'ٹیکنیشن',
    '',
    'ونڈو',
    'نوٹ',
    'نوٹ',
  ],
  [
    '2026-12-08',
    '5001',
    'Zahid',
    '0312-3456789',
    'Imran',
    '2',
    '1',
    'gate code 55',
    '',
  ],
  ['2026-12-10', '5002', 'Nadia', '03001234567', 'Imran', '1', '', '', ''],
];

/// A sheet that only carries a total quantity.
List<List<String>> totalOnlySheet() => [
  ['Date', 'Inv', 'Client', 'Qty'],
  ['01/02/2027', '77', 'Fahad', '3'],
  ['02/02/2027', '78', 'Reem', '1'],
  ['', '', 'Total', '4'],
];
