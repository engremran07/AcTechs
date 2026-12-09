import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// What the owner entered in the add/edit AC installation sheet: for each AC
/// type the units on the invoice and the units personally installed.
class InstallDraft {
  const InstallDraft({
    required this.splitTotal,
    required this.splitShare,
    required this.windowTotal,
    required this.windowShare,
    required this.freestandingTotal,
    required this.freestandingShare,
    required this.note,
    required this.date,
  });

  final int splitTotal;
  final int splitShare;
  final int windowTotal;
  final int windowShare;
  final int freestandingTotal;
  final int freestandingShare;
  final String note;
  final DateTime date;
}

/// Bottom sheet to add or edit one AC installation record. Returns `null`
/// when dismissed without saving.
Future<InstallDraft?> showInstallEntrySheet(
  BuildContext context, {
  required DateTime initialDate,
  AcInstallModel? initial,
}) {
  return showModalBottomSheet<InstallDraft>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _InstallEntrySheet(
      initialDate: initial?.date ?? initialDate,
      initial: initial,
    ),
  );
}

class _InstallEntrySheet extends StatefulWidget {
  const _InstallEntrySheet({required this.initialDate, required this.initial});

  final DateTime initialDate;
  final AcInstallModel? initial;

  @override
  State<_InstallEntrySheet> createState() => _InstallEntrySheetState();
}

class _InstallEntrySheetState extends State<_InstallEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _splitTotal;
  late final TextEditingController _splitShare;
  late final TextEditingController _windowTotal;
  late final TextEditingController _windowShare;
  late final TextEditingController _freestandingTotal;
  late final TextEditingController _freestandingShare;
  late final TextEditingController _note;
  late DateTime _date;
  bool _showEmptyError = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    String countText(int? value) => value == null || value == 0 ? '' : '$value';
    _splitTotal = TextEditingController(text: countText(initial?.splitTotal));
    _splitShare = TextEditingController(text: countText(initial?.splitShare));
    _windowTotal = TextEditingController(text: countText(initial?.windowTotal));
    _windowShare = TextEditingController(text: countText(initial?.windowShare));
    _freestandingTotal = TextEditingController(
      text: countText(initial?.freestandingTotal),
    );
    _freestandingShare = TextEditingController(
      text: countText(initial?.freestandingShare),
    );
    _note = TextEditingController(text: initial?.note ?? '');
    _date = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
  }

  @override
  void dispose() {
    _splitTotal.dispose();
    _splitShare.dispose();
    _windowTotal.dispose();
    _windowShare.dispose();
    _freestandingTotal.dispose();
    _freestandingShare.dispose();
    _note.dispose();
    super.dispose();
  }

  int _count(TextEditingController controller) =>
      int.tryParse(controller.text.trim()) ?? 0;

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
    final draft = InstallDraft(
      splitTotal: _count(_splitTotal),
      splitShare: _count(_splitShare),
      windowTotal: _count(_windowTotal),
      windowShare: _count(_windowShare),
      freestandingTotal: _count(_freestandingTotal),
      freestandingShare: _count(_freestandingShare),
      note: _note.text.trim(),
      date: _date,
    );
    final totalUnits =
        draft.splitTotal +
        draft.splitShare +
        draft.windowTotal +
        draft.windowShare +
        draft.freestandingTotal +
        draft.freestandingShare;
    if (totalUnits <= 0) {
      setState(() => _showEmptyError = true);
      return;
    }
    Navigator.of(context).pop(draft);
  }

  Widget _typeFields(
    String label,
    TextEditingController total,
    TextEditingController share,
  ) {
    final l = context.l10n;
    final formatters = <TextInputFormatter>[
      const WesternDigitsInputFormatter(),
      FilteringTextInputFormatter.digitsOnly,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: ArcticSpacing.sm),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: total,
                keyboardType: TextInputType.number,
                inputFormatters: formatters,
                decoration: InputDecoration(
                  labelText: l.totalOnInvoice,
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: ArcticSpacing.sm),
            Expanded(
              child: TextFormField(
                controller: share,
                keyboardType: TextInputType.number,
                inputFormatters: formatters,
                decoration: InputDecoration(
                  labelText: l.yourShare,
                  isDense: true,
                ),
                validator: (value) {
                  final shareCount = int.tryParse(value?.trim() ?? '') ?? 0;
                  if (shareCount > _count(total)) {
                    return l.enterValidAmount;
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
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
                Text(
                  widget.initial == null ? l.logAcInstallations : l.editEntry,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: ArcticSpacing.lg),
                _typeFields(l.splitAcLabel, _splitTotal, _splitShare),
                const SizedBox(height: ArcticSpacing.md),
                _typeFields(l.windowAcLabel, _windowTotal, _windowShare),
                const SizedBox(height: ArcticSpacing.md),
                _typeFields(
                  l.freestandingAcLabel,
                  _freestandingTotal,
                  _freestandingShare,
                ),
                const SizedBox(height: ArcticSpacing.md),
                TextFormField(
                  controller: _note,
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
                if (_showEmptyError) ...[
                  const SizedBox(height: ArcticSpacing.sm),
                  Text(
                    l.enterValidAmount,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: ArcticTheme.arcticError,
                    ),
                  ),
                ],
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
