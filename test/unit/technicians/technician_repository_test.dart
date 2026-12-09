import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/features/technicians/data/technician_repository.dart';

TechnicianPhone _phone(String e164, {bool primary = false}) =>
    TechnicianPhone(e164: e164, country: 'PK', isPrimary: primary);

void main() {
  late FakeFirebaseFirestore firestore;
  late OwnerPaths paths;
  late TechnicianRepository repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    paths = OwnerPaths(firestore, 'owner-1');
    repo = TechnicianRepository(paths);
  });

  test(
    'create assigns an id, trims, normalizes and stores under the owner',
    () async {
      final saved = await repo.save(
        TechnicianProfile(
          name: '  Ali  ',
          note: ' north ',
          phones: [_phone('0300 1234567')],
        ),
      );

      expect(saved.id, isNotEmpty);
      expect(saved.name, 'Ali');
      expect(saved.note, 'north');
      expect(saved.phones.single.e164, '+923001234567');
      expect(saved.phones.single.isPrimary, isTrue);

      final doc = await paths.technicians.doc(saved.id).get();
      expect(doc.exists, isTrue);
      expect(doc.data()!.containsKey('id'), isFalse);
      expect(doc.data()!['createdAt'], isNotNull);
      final other = await firestore
          .collection(AppConstants.usersCollection)
          .doc('owner-2')
          .collection(AppConstants.techniciansCollection)
          .get();
      expect(other.docs, isEmpty);
    },
  );

  test('blank name is rejected', () async {
    await expectLater(
      repo.save(const TechnicianProfile(name: '   ')),
      throwsA(
        isA<TechnicianException>().having(
          (e) => e.code,
          'code',
          'technician_save_failed',
        ),
      ),
    );
  });

  test('invalid phone and too many phones are rejected, not dropped', () async {
    await expectLater(
      repo.save(TechnicianProfile(name: 'A', phones: [_phone('12345')])),
      throwsA(isA<TechnicianException>()),
    );
    await expectLater(
      repo.save(
        TechnicianProfile(
          name: 'B',
          phones: [
            _phone('0300 1000001'),
            _phone('0300 1000002'),
            _phone('0300 1000003'),
            _phone('0300 1000004'),
            _phone('0300 1000005'),
          ],
        ),
      ),
      throwsA(isA<TechnicianException>()),
    );
    expect((await paths.technicians.get()).docs, isEmpty);
  });

  test(
    'exactly one primary: first marked wins, else the first phone',
    () async {
      final marked = await repo.save(
        TechnicianProfile(
          name: 'A',
          phones: [
            _phone('0300 1000001'),
            _phone('0300 1000002', primary: true),
            _phone('0300 1000003', primary: true),
          ],
        ),
      );
      expect(marked.phones.map((p) => p.isPrimary), [false, true, false]);
      expect(marked.primaryPhone, '+923001000002');

      final unmarked = await repo.save(
        TechnicianProfile(
          name: 'B',
          phones: [_phone('0300 2000001'), _phone('0300 2000002')],
        ),
      );
      expect(unmarked.phones.map((p) => p.isPrimary), [true, false]);
    },
  );

  test('repeated numbers inside one profile are collapsed', () async {
    final saved = await repo.save(
      TechnicianProfile(
        name: 'A',
        phones: [_phone('03001234567'), _phone('+92 300 1234567')],
      ),
    );
    expect(saved.phones, hasLength(1));
  });

  test('update keeps createdAt and changes fields', () async {
    final created = await repo.save(
      TechnicianProfile(name: 'Ali', phones: [_phone('03001234567')]),
    );
    final before = (await paths.technicians.doc(created.id).get())
        .data()!['createdAt'];

    final updated = await repo.save(
      created.copyWith(name: 'Ali Khan', note: 'x'),
    );
    expect(updated.id, created.id);

    final data = (await paths.technicians.doc(created.id).get()).data()!;
    expect(data['name'], 'Ali Khan');
    expect(data['note'], 'x');
    expect(data['createdAt'], before);
    expect((await paths.technicians.get()).docs, hasLength(1));
  });

  test('updating a missing profile throws notFound', () async {
    await expectLater(
      repo.save(
        const TechnicianProfile(id: 'ghost', name: 'Ghost'),
        allowDuplicatePhone: true,
      ),
      throwsA(
        isA<TechnicianException>().having(
          (e) => e.code,
          'code',
          'technician_not_found',
        ),
      ),
    );
  });

  group('duplicate phones', () {
    late TechnicianProfile ali;

    setUp(() async {
      ali = await repo.save(
        TechnicianProfile(name: 'Ali', phones: [_phone('03001234567')]),
      );
    });

    test('another active profile with the same e164 is rejected', () async {
      await expectLater(
        repo.save(
          TechnicianProfile(name: 'Bilal', phones: [_phone('+92 300 1234567')]),
        ),
        throwsA(
          isA<TechnicianException>().having(
            (e) => e.code,
            'code',
            'technician_duplicate_phone',
          ),
        ),
      );
      expect((await paths.technicians.get()).docs, hasLength(1));
    });

    test('allowDuplicatePhone lets it through', () async {
      final bilal = await repo.save(
        TechnicianProfile(name: 'Bilal', phones: [_phone('03001234567')]),
        allowDuplicatePhone: true,
      );
      expect(bilal.id, isNot(ali.id));
    });

    test('a profile does not clash with itself on update', () async {
      final updated = await repo.save(ali.copyWith(name: 'Ali Khan'));
      expect(updated.name, 'Ali Khan');
    });

    test('archived profiles do not block a number', () async {
      await repo.setArchived(ali.id, true);
      final bilal = await repo.save(
        TechnicianProfile(name: 'Bilal', phones: [_phone('03001234567')]),
      );
      expect(bilal.phones.single.e164, '+923001234567');
    });
  });

  test(
    'setArchived toggles the flag and watchAll still returns archived',
    () async {
      final ali = await repo.save(const TechnicianProfile(name: 'Ali'));
      await repo.setArchived(ali.id, true);
      expect((await repo.getById(ali.id))!.archived, isTrue);

      final all = await repo.watchAll().first;
      expect(all.single.archived, isTrue);

      await repo.setArchived(ali.id, false);
      expect((await repo.getById(ali.id))!.archived, isFalse);
    },
  );

  test('setArchived on a missing profile throws notFound', () async {
    await expectLater(
      repo.setArchived('ghost', true),
      throwsA(isA<TechnicianException>()),
    );
  });

  test('watchAll is ordered by name', () async {
    await repo.save(const TechnicianProfile(name: 'Zaid'));
    await repo.save(const TechnicianProfile(name: 'Adnan'));
    await repo.save(const TechnicianProfile(name: 'Maaz'));
    final all = await repo.watchAll().first;
    expect(all.map((t) => t.name), ['Adnan', 'Maaz', 'Zaid']);
  });

  test('getById returns null for unknown or empty ids', () async {
    expect(await repo.getById('nope'), isNull);
    expect(await repo.getById(''), isNull);
  });

  test('creating beyond the roster cap throws limitReached', () async {
    final col = paths.technicians;
    final batch = firestore.batch();
    for (var i = 0; i < AppConstants.maxTechniciansPerOwner; i++) {
      batch.set(col.doc('t$i'), {'name': 'T$i', 'archived': i.isEven});
    }
    await batch.commit();

    await expectLater(
      repo.save(const TechnicianProfile(name: 'One too many')),
      throwsA(
        isA<TechnicianException>().having(
          (e) => e.code,
          'code',
          'technician_limit_reached',
        ),
      ),
    );
    expect(
      (await col.get()).docs,
      hasLength(AppConstants.maxTechniciansPerOwner),
    );
  });
}
