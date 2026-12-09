import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/features/technicians/data/technician_repository.dart';

/// Records writes for roster widget tests; no Firebase involved.
class FakeTechnicianRepository implements TechnicianRepository {
  final List<TechnicianProfile> saved = [];
  final List<(String, bool)> archivedCalls = [];

  @override
  OwnerPaths get paths => throw UnsupportedError('unused in widget tests');

  @override
  Stream<List<TechnicianProfile>> watchAll() => const Stream.empty();

  @override
  Future<TechnicianProfile?> getById(String id) async => null;

  @override
  Future<TechnicianProfile> save(
    TechnicianProfile profile, {
    bool allowDuplicatePhone = false,
  }) async {
    saved.add(profile);
    return profile.id.isEmpty ? profile.copyWith(id: 'new-id') : profile;
  }

  @override
  Future<void> setArchived(String id, bool archived) async {
    archivedCalls.add((id, archived));
  }
}
