import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/companies/data/company_repository.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late OwnerPaths paths;
  late CompanyRepository repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    paths = OwnerPaths(firestore, 'owner-1');
    repo = CompanyRepository(paths);
  });

  group('CompanyRepository.save', () {
    test(
      'create assigns id, trims name, stamps createdAt, keeps fields',
      () async {
        final saved = await repo.save(
          const CompanyModel(
            name: '  Gree Arabia  ',
            invoicePeriodStartDay: 26,
            invoicePeriodEndDay: 25,
            logoBase64: 'abc',
          ),
        );

        expect(saved.id, isNotEmpty);
        expect(saved.name, 'Gree Arabia');
        expect(saved.createdAt, isNotNull);

        final doc = await paths.companies.doc(saved.id).get();
        final stored = CompanyModel.fromFirestore(doc);
        expect(stored.name, 'Gree Arabia');
        expect(stored.invoicePeriodStartDay, 26);
        expect(stored.invoicePeriodEndDay, 25);
        expect(stored.logoBase64, 'abc');
        expect(stored.isActive, isTrue);
        expect(stored.createdAt, isNotNull);
        expect(doc.data()!.containsKey('id'), isFalse);
        expect(doc.data()!.containsKey('invoicePrefix'), isFalse);
      },
    );

    test('update changes fields and preserves createdAt', () async {
      final created = await repo.save(const CompanyModel(name: 'Old'));
      final createdAt = (await paths.companies.doc(created.id).get())
          .data()!['createdAt'];

      await repo.save(
        created.copyWith(
          name: ' New ',
          logoBase64: 'new-logo',
          createdAt: null,
        ),
      );

      final doc = await paths.companies.doc(created.id).get();
      expect(doc.data()!['name'], 'New');
      expect(doc.data()!['logoBase64'], 'new-logo');
      expect(doc.data()!.containsKey('invoicePrefix'), isFalse);
      expect(doc.data()!['createdAt'], createdAt);
      expect((await paths.companies.get()).docs, hasLength(1));
    });

    test('rejects blank name and out-of-range period days', () async {
      expect(
        () => repo.save(const CompanyModel(name: '   ')),
        throwsA(isA<NetworkException>()),
      );
      expect(
        () =>
            repo.save(const CompanyModel(name: 'X', invoicePeriodStartDay: 0)),
        throwsA(isA<NetworkException>()),
      );
      expect(
        () => repo.save(const CompanyModel(name: 'X', invoicePeriodEndDay: 32)),
        throwsA(isA<NetworkException>()),
      );
      expect((await paths.companies.get()).docs, isEmpty);
    });

    test('editing an older company removes its retired prefix', () async {
      final created = await repo.save(const CompanyModel(name: 'Old'));
      await paths.companies.doc(created.id).update({'invoicePrefix': 'OLD'});

      await repo.save(created.copyWith(name: 'Updated'));

      final data = (await paths.companies.doc(created.id).get()).data()!;
      expect(data['name'], 'Updated');
      expect(data, isNot(contains('invoicePrefix')));
      expect(data['createdAt'], isNotNull);
    });

    test('updating a missing company is wrapped as AppException', () async {
      expect(
        () => repo.save(const CompanyModel(id: 'ghost', name: 'Ghost')),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('CompanyRepository.setActive', () {
    test('toggles isActive', () async {
      final c = await repo.save(const CompanyModel(name: 'Toggle'));

      await repo.setActive(c.id, false);
      expect(
        (await paths.companies.doc(c.id).get()).data()!['isActive'],
        isFalse,
      );

      await repo.setActive(c.id, true);
      expect(
        (await paths.companies.doc(c.id).get()).data()!['isActive'],
        isTrue,
      );
    });

    test('missing company is wrapped as AppException', () async {
      expect(
        () => repo.setActive('ghost', false),
        throwsA(isA<NetworkException>()),
      );
    });

    test('toggling an older company also removes its retired prefix', () async {
      final company = await repo.save(const CompanyModel(name: 'Old'));
      await paths.companies.doc(company.id).update({'invoicePrefix': 'OLD'});

      await repo.setActive(company.id, false);

      final data = (await paths.companies.doc(company.id).get()).data()!;
      expect(data['isActive'], isFalse);
      expect(data, isNot(contains('invoicePrefix')));
    });
  });

  group('CompanyRepository.watchAll', () {
    test('orders by name and includes inactive companies', () async {
      await repo.save(const CompanyModel(name: 'Zed'));
      await repo.save(const CompanyModel(name: 'Alpha'));
      final mid = await repo.save(const CompanyModel(name: 'Mid'));
      await repo.setActive(mid.id, false);

      final list = await repo.watchAll().first;
      expect(list.map((c) => c.name), ['Alpha', 'Mid', 'Zed']);
      expect(list[1].isActive, isFalse);
    });

    test('is capped at the list limit', () async {
      for (var i = 0; i < CompanyRepository.listLimit + 5; i++) {
        await paths.companies.add({'name': 'C${i.toString().padLeft(4, '0')}'});
      }
      final list = await repo.watchAll().first;
      expect(list, hasLength(CompanyRepository.listLimit));
    });

    test('does not see another owner\'s companies', () async {
      await repo.save(const CompanyModel(name: 'Mine'));
      await CompanyRepository(
        OwnerPaths(firestore, 'owner-2'),
      ).save(const CompanyModel(name: 'Theirs'));

      final list = await repo.watchAll().first;
      expect(list.map((c) => c.name), ['Mine']);
    });
  });

  group('company providers', () {
    ProviderContainer container({String? uid = 'owner-1'}) {
      final c = ProviderContainer(
        overrides: [
          ownerUidProvider.overrideWithValue(uid),
          companyRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(c.dispose);
      c.listen(companiesProvider, (_, _) {});
      return c;
    }

    test('companiesProvider is empty when signed out', () async {
      final c = container(uid: null);
      expect(await c.read(companiesProvider.future), isEmpty);
    });

    test(
      'activeCompaniesProvider filters inactive and sorts by name',
      () async {
        await repo.save(const CompanyModel(name: 'beta'));
        await repo.save(const CompanyModel(name: 'Alpha'));
        final off = await repo.save(const CompanyModel(name: 'Off'));
        await repo.setActive(off.id, false);

        final c = container();
        await c.read(companiesProvider.future);
        final active = c.read(activeCompaniesProvider).value!;
        expect(active.map((x) => x.name), ['Alpha', 'beta']);
      },
    );

    test('companyByIdProvider finds a company or returns null', () async {
      final saved = await repo.save(const CompanyModel(name: 'Find me'));

      final c = container();
      await c.read(companiesProvider.future);
      expect(c.read(companyByIdProvider(saved.id))?.name, 'Find me');
      expect(c.read(companyByIdProvider('nope')), isNull);
    });
  });
}
