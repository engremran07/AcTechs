import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/technicians/data/technician_repository.dart';

export 'package:ac_techs/features/technicians/data/technician_repository.dart'
    show technicianRepositoryProvider;

/// Every roster profile, archived included. Empty while signed out.
final techniciansProvider = StreamProvider<List<TechnicianProfile>>((ref) {
  final uid = ref.watch(ownerUidProvider);
  if (uid == null) return Stream.value(const <TechnicianProfile>[]);
  return ref.watch(technicianRepositoryProvider).watchAll();
});

/// Non-archived profiles, in roster (name) order.
final activeTechniciansProvider = Provider<AsyncValue<List<TechnicianProfile>>>(
  (ref) {
    return ref
        .watch(techniciansProvider)
        .whenData(
          (list) => list.where((t) => !t.archived).toList(growable: false),
        );
  },
);

/// The profile with [id], archived or not; null when unknown or still loading.
final technicianByIdProvider = Provider.family<TechnicianProfile?, String>((
  ref,
  id,
) {
  final list = ref.watch(techniciansProvider).value;
  if (list == null) return null;
  for (final tech in list) {
    if (tech.id == id) return tech;
  }
  return null;
});
