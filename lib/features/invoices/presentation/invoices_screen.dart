import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/features/jobs/presentation/submit_job_screen.dart';

/// The ingestion tab uses the same form as job editing; job lists live in
/// Today and All Jobs, not in the intake screen.
class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key, this.fromDailyInvoiceId});

  final String? fromDailyInvoiceId;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    return SubmitJobScreen(
      key: ValueKey(location),
      fromDailyInvoiceId: fromDailyInvoiceId,
    );
  }
}
