import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/job_model.dart';

/// Recompute only the aggregate. Receipt and lifecycle never imply payout.
Map<String, dynamic> payoutFields(
  JobModel current,
  JobModel target,
  DateTime now, {
  Map<String, dynamic>? activePayouts,
  Set<String>? paidIds,
}) {
  final records = activePayouts ?? current.materializedActivePayouts(now);
  final assigned = target.assignedTechnicianIds;
  final retained = Map<String, dynamic>.fromEntries(
    records.entries.where((entry) => assigned.contains(entry.key)),
  );
  final active =
      (paidIds ??
              {
                for (final id in current.assignedTechnicianIds)
                  if (current.technicianIsPaid(id)) id,
              })
          .intersection(assigned);
  final paid = assigned.isNotEmpty && assigned.every(active.contains);
  return {
    'payoutsVersioned': true,
    'technicianPayouts': current.technicianPayouts,
    'activeTechnicianPayouts': retained,
    'paidTechnicianIds': active.toList()..sort(),
    'paymentStatus': paid ? 'paid' : 'unpaid',
    'paidAt': paid
        ? (current.isPaid && current.paidAt != null
              ? Timestamp.fromDate(current.paidAt!)
              : Timestamp.fromDate(now))
        : null,
  };
}
