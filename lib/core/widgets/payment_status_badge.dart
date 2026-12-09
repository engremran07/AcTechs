import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

/// Manual payment badge for a job. When paid and [paidAt] is known, a tooltip
/// shows the payment date.
class PaymentStatusBadge extends StatelessWidget {
  const PaymentStatusBadge({
    super.key,
    required this.status,
    this.paidAt,
    this.fontSize = 12,
  });

  final JobPaymentStatus status;
  final DateTime? paidAt;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final palette = StatusPalette.of(context);
    final isPaid = status == JobPaymentStatus.paid;
    final pill = StatusPill(
      icon: isPaid ? Icons.paid_rounded : Icons.hourglass_empty_rounded,
      label: isPaid ? l.paymentStatusPaid : l.unpaid,
      color: isPaid ? palette.success : palette.warning,
      fontSize: fontSize,
    );
    final date = paidAt;
    if (!isPaid || date == null) return pill;
    return Tooltip(
      message: '${l.paidOn} ${AppFormatters.date(date)}',
      child: pill,
    );
  }
}
