import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/category_translator.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// What the owner entered in the add/edit entry sheet.
class LedgerEntryDraft {
  const LedgerEntryDraft({
    required this.category,
    required this.amount,
    required this.note,
    required this.date,
    this.expenseType = AppConstants.expenseTypeWork,
  });

  final String category;
  final double amount;
  final String note;
  final DateTime date;

  /// Only meaningful for expenses ('work' | 'home').
  final String expenseType;
}

/// Bottom sheet to add or edit one earning (In) or expense (Out) entry.
/// Returns `null` when dismissed without saving.
Future<LedgerEntryDraft?> showLedgerEntrySheet(
  BuildContext context, {
  required bool isEarning,
  required DateTime initialDate,
  bool isEdit = false,
  String? initialCategory,
  double? initialAmount,
  String initialNote = '',
  String initialExpenseType = AppConstants.expenseTypeWork,
}) {
  return showModalBottomSheet<LedgerEntryDraft>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _LedgerEntrySheet(
      isEarning: isEarning,
      isEdit: isEdit,
      initialDate: initialDate,
      initialCategory: initialCategory,
      initialAmount: initialAmount,
      initialNote: initialNote,
      initialExpenseType: initialExpenseType,
    ),
  );
}

class _LedgerEntrySheet extends StatefulWidget {
  const _LedgerEntrySheet({
    required this.isEarning,
    required this.isEdit,
    required this.initialDate,
    required this.initialCategory,
    required this.initialAmount,
    required this.initialNote,
    required this.initialExpenseType,
  });

  final bool isEarning;
  final bool isEdit;
  final DateTime initialDate;
  final String? initialCategory;
  final double? initialAmount;
  final String initialNote;
  final String initialExpenseType;

  @override
  State<_LedgerEntrySheet> createState() => _LedgerEntrySheetState();
}

class _LedgerEntrySheetState extends State<_LedgerEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late String _expenseType;
  late String _category;
  late DateTime _date;

  List<String> get _categories {
    if (widget.isEarning) return AppConstants.earningCategories;
    return _expenseType == AppConstants.expenseTypeHome
        ? AppConstants.homeChoreCategories
        : AppConstants.expenseCategories;
  }

  @override
  void initState() {
    super.initState();
    _expenseType = widget.initialExpenseType;
    final initialAmount = widget.initialAmount;
    _amountController = TextEditingController(
      text: initialAmount == null ? '' : AppFormatters.amount(initialAmount),
    );
    _noteController = TextEditingController(text: widget.initialNote);
    final initialCategory = widget.initialCategory;
    _category = initialCategory != null && _categories.contains(initialCategory)
        ? initialCategory
        : _categories.first;
    _date = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked == null) return;
    setState(() => _date = DateTime(picked.year, picked.month, picked.day));
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    final amount = double.parse(_amountController.text.trim());
    Navigator.of(context).pop(
      LedgerEntryDraft(
        category: _category,
        amount: amount,
        note: _noteController.text.trim(),
        date: _date,
        expenseType: widget.isEarning
            ? AppConstants.expenseTypeWork
            : _expenseType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final title = widget.isEdit
        ? l.editEntry
        : widget.isEarning
        ? l.addEarning
        : l.addExpense;
    return SafeArea(
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: ArcticSpacing.lg,
          end: ArcticSpacing.lg,
          bottom: MediaQuery.viewInsetsOf(context).bottom + ArcticSpacing.lg,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                const SizedBox(height: ArcticSpacing.lg),
                if (!widget.isEarning) ...[
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: AppConstants.expenseTypeWork,
                        label: Text(l.workExpenses),
                        icon: const Icon(Icons.work_outline_rounded),
                      ),
                      ButtonSegment(
                        value: AppConstants.expenseTypeHome,
                        label: Text(l.homeExpenses),
                        icon: const Icon(Icons.home_work_outlined),
                      ),
                    ],
                    selected: {_expenseType},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _expenseType = selection.first;
                        if (!_categories.contains(_category)) {
                          _category = _categories.first;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: ArcticSpacing.md),
                ],
                DropdownButtonFormField<String>(
                  key: ValueKey('ledger_category_$_expenseType'),
                  initialValue: _category,
                  isExpanded: true,
                  menuMaxHeight: 280,
                  decoration: InputDecoration(
                    labelText: l.category,
                    prefixIcon: Icon(
                      widget.isEarning
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      color: ArcticTheme.arcticTextSecondary,
                    ),
                  ),
                  items: [
                    for (final category in _categories)
                      DropdownMenuItem(
                        value: category,
                        child: Text(translateCategory(category, l)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _category = value);
                  },
                ),
                const SizedBox(height: ArcticSpacing.md),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: const [WesternDigitsInputFormatter()],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l.amountSar,
                    prefixIcon: const Icon(
                      Icons.payments_outlined,
                      color: ArcticTheme.arcticTextSecondary,
                    ),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) return l.enterAmount;
                    final parsed = double.tryParse(text);
                    if (parsed == null || parsed <= 0) {
                      return l.enterValidAmount;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: ArcticSpacing.md),
                TextFormField(
                  controller: _noteController,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: l.remarksOptional,
                    prefixIcon: const Icon(
                      Icons.note_outlined,
                      color: ArcticTheme.arcticTextSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: ArcticSpacing.md),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event_rounded),
                  label: Text('${l.date}: ${AppFormatters.date(_date)}'),
                ),
                const SizedBox(height: ArcticSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l.cancel),
                      ),
                    ),
                    const SizedBox(width: ArcticSpacing.md),
                    Expanded(
                      child: FilledButton(
                        onPressed: _submit,
                        child: Text(l.save),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
