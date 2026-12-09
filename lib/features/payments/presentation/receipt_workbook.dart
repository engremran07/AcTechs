import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/services/xlsx_reader.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../import/mapping/column_matcher.dart';
import '../../../core/models/models.dart';
import '../data/payment_repository.dart';

/// Explicit sheet/header/column selection; ignores all monetary/status columns.
class ReceiptWorkbookDialog extends StatefulWidget {
  const ReceiptWorkbookDialog({super.key, required this.bytes});
  final Uint8List bytes;
  @override
  State<ReceiptWorkbookDialog> createState() => _ReceiptWorkbookDialogState();
}

class _ReceiptWorkbookDialogState extends State<ReceiptWorkbookDialog> {
  late final List<String> _sheets = XlsxReader.readSheetNames(widget.bytes);
  String? _sheet;
  List<List<String>> _rows = [];
  int _header = 0;
  int? _column;

  void _selectSheet(String sheet) {
    final data = XlsxReader.readSheet(widget.bytes, sheet);
    _sheet = sheet;
    _rows = data.rows;
    _header = data.preview.headerRowIndex < 0 ? 0 : data.preview.headerRowIndex;
    _suggest();
  }

  void _suggest() {
    _column = null;
    if (_rows.isEmpty) return;
    final suggestions = const ColumnMatcher().suggest(_rows[_header]);
    for (final entry in suggestions.entries) {
      if (entry.value.field == ImportField.invoiceNumber) _column = entry.key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.companyPaymentsWorkbook),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.companyPaymentsWorkbookHelp),
              DropdownButtonFormField<String>(
                initialValue: _sheet,
                decoration: InputDecoration(labelText: l.companyPaymentsSheet),
                items: [
                  for (final sheet in _sheets)
                    DropdownMenuItem(value: sheet, child: Text(sheet)),
                ],
                onChanged: (sheet) {
                  if (sheet == null) return;
                  try {
                    setState(() => _selectSheet(sheet));
                  } on XlsxReadException {
                    Navigator.of(context).pop(<String>[]);
                  }
                },
              ),
              if (_rows.isNotEmpty) ...[
                DropdownButtonFormField<int>(
                  key: ValueKey((_sheet, 'header')),
                  initialValue: _header,
                  decoration: InputDecoration(
                    labelText: l.companyPaymentsHeader,
                  ),
                  items: [
                    for (var i = 0; i < _rows.length && i < 50; i++)
                      DropdownMenuItem(value: i, child: Text('${i + 1}')),
                  ],
                  onChanged: (value) => setState(() {
                    _header = value!;
                    _suggest();
                  }),
                ),
                DropdownButtonFormField<int>(
                  key: ValueKey((_sheet, _header)),
                  initialValue: _column,
                  decoration: InputDecoration(labelText: l.invoiceLabel),
                  items: [
                    for (var i = 0; i < _rows[_header].length; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text('${i + 1}: ${_rows[_header][i]}'),
                      ),
                  ],
                  onChanged: (value) => setState(() => _column = value),
                ),
                const SizedBox(height: ArcticSpacing.sm),
                if (_column != null)
                  for (final row in _rows.skip(_header + 1).take(5))
                    Text(_column! < row.length ? row[_column!] : ''),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _column == null
              ? null
              : () {
                  final invoices = [
                    for (final row in _rows.skip(_header + 1))
                      if (row.any((cell) => cell.trim().isNotEmpty))
                        _column! < row.length ? row[_column!].trim() : '',
                  ];
                  // Return an explicit failure sentinel, never silently truncate.
                  Navigator.pop(
                    context,
                    invoices.length > PaymentRepository.maxWorkbookRows
                        ? <String>[]
                        : invoices,
                  );
                },
          child: Text(l.companyPaymentsPreview),
        ),
      ],
    );
  }
}
