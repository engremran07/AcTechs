import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/company_selector_field.dart';
import 'package:ac_techs/core/widgets/technician_picker.dart';
import 'package:ac_techs/features/reports/presentation/monthly_statement_screen.dart'
    show MonthlyStatementArgs;
import 'package:ac_techs/l10n/l10n.dart';

/// Lets the owner pick the statement month and an optional technician or
/// company scope. Resolves with the chosen [MonthlyStatementArgs], or null
/// when dismissed.
Future<MonthlyStatementArgs?> showStatementScopeSheet(
  BuildContext context, {
  DateTime? initialMonth,
}) {
  return showModalBottomSheet<MonthlyStatementArgs>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _StatementScopeSheet(initialMonth: initialMonth),
  );
}

class _StatementScopeSheet extends StatefulWidget {
  const _StatementScopeSheet({this.initialMonth});

  final DateTime? initialMonth;

  @override
  State<_StatementScopeSheet> createState() => _StatementScopeSheetState();
}

class _StatementScopeSheetState extends State<_StatementScopeSheet> {
  late DateTime _month;
  String? _technicianId;
  String? _companyId;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialMonth ?? DateTime.now();
    _month = DateTime(initial.year, initial.month);
  }

  bool get _canGoNext {
    final now = DateTime.now();
    return _month.isBefore(DateTime(now.year, now.month));
  }

  void _shiftMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  void _submit() {
    Navigator.of(context).pop(
      MonthlyStatementArgs(
        month: _month,
        technicianId: _technicianId,
        companyId: _companyId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final previousIcon = isRtl ? Icons.chevron_right : Icons.chevron_left;
    final nextIcon = isRtl ? Icons.chevron_left : Icons.chevron_right;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(ArcticSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.monthlyStatement, style: theme.textTheme.titleLarge),
              const SizedBox(height: ArcticSpacing.sm),
              Text(
                l.reportsScopeHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: ArcticSpacing.lg),
              Text(l.selectMonth, style: theme.textTheme.labelLarge),
              const SizedBox(height: ArcticSpacing.xs),
              Row(
                children: [
                  IconButton(
                    icon: Icon(previousIcon),
                    onPressed: () => _shiftMonth(-1),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        AppFormatters.monthLabel(l, _month),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(nextIcon),
                    onPressed: _canGoNext ? () => _shiftMonth(1) : null,
                  ),
                ],
              ),
              const SizedBox(height: ArcticSpacing.lg),
              TechnicianPicker(
                selectedId: _technicianId,
                onChanged: (technician) =>
                    setState(() => _technicianId = technician?.id),
                allowArchived: true,
              ),
              const SizedBox(height: ArcticSpacing.md),
              CompanySelectorField(
                selectedCompanyId: _companyId,
                onChanged: (company) =>
                    setState(() => _companyId = company?.id),
                includeNoCompanyOption: true,
                labelText: l.company,
                hintText: l.reportsAllCompanies,
              ),
              const SizedBox(height: ArcticSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.receipt_long_rounded),
                  label: Text(l.viewMonthlyStatement),
                ),
              ),
              const SizedBox(height: ArcticSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}
