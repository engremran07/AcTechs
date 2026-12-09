// Owner-scoped job providers: clock seam, day selection, and signed-out
// isolation (owner guards must short-circuit to empty/null streams).
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/data/auth_repository.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockUser extends Mock implements User {}

void main() {
  final day = DateTime(2026, 4, 2);
  late FakeFirebaseFirestore firestore;
  late _MockAuthRepository authRepository;
  User? signedIn;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    authRepository = _MockAuthRepository();
    signedIn = null;
    when(() => authRepository.firestore).thenReturn(firestore);
    when(() => authRepository.currentUser).thenAnswer((_) => signedIn);
    when(
      () => authRepository.authStateChanges,
    ).thenAnswer((_) => Stream.value(signedIn));
  });

  ProviderContainer buildContainer({DateTime? now}) {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        if (now != null) jobClockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(ownerUidProvider, (_, _) {});
    addTearDown(sub.close);
    return container;
  }

  void signIn(String uid) {
    final user = _MockUser();
    when(() => user.uid).thenReturn(uid);
    signedIn = user;
  }

  Future<void> seedJob(String uid, String invoice) async {
    await OwnerPaths(firestore, uid).jobs.add(
      JobModel(
          invoiceNumber: invoice,
          clientName: 'Client',
          technicianId: 't1',
          technicianName: 'Tech',
          date: day.add(const Duration(hours: 9)),
        ).toFirestore()
        ..['date'] = Timestamp.fromDate(day.add(const Duration(hours: 9))),
    );
  }

  test('todayProvider strips the time and selectedDay starts there', () {
    final container = buildContainer(now: DateTime(2026, 4, 2, 15, 42, 7));

    expect(container.read(todayProvider), day);
    expect(container.read(selectedDayProvider), day);
  });

  test('day and detail providers are empty or null while signed out', () async {
    final container = buildContainer();

    final daySub = container.listen(dayJobsProvider(day), (_, _) {});
    addTearDown(daySub.close);
    final detailSub = container.listen(jobDetailProvider('j1'), (_, _) {});
    addTearDown(detailSub.close);

    expect(await container.read(dayJobsProvider(day).future), isEmpty);
    expect(await container.read(jobDetailProvider('j1').future), isNull);
    expect(
      await container.read(jobRangeProvider(JobQuery(from: day)).future),
      isEmpty,
    );
  });

  test('dayJobsProvider streams only the signed-in owner subtree', () async {
    await seedJob('owner-a', 'INV-A');
    await seedJob('owner-b', 'INV-B');
    signIn('owner-a');

    final container = buildContainer();
    final sub = container.listen(dayJobsProvider(day), (_, _) {});
    addTearDown(sub.close);

    final jobs = await container.read(dayJobsProvider(day).future);
    expect(jobs.map((j) => j.invoiceNumber), ['INV-A']);
  });

  test('todayJobsProvider follows the clock-derived day', () async {
    await seedJob('owner-a', 'INV-TODAY');
    signIn('owner-a');

    final container = buildContainer(now: DateTime(2026, 4, 2, 8));
    final sub = container.listen(todayJobsProvider, (_, _) {});
    addTearDown(sub.close);

    final jobs = await container.read(todayJobsProvider.future);
    expect(jobs.single.invoiceNumber, 'INV-TODAY');
  });
}
