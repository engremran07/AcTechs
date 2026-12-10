import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/data/phone_country_preference_repository.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late OwnerPaths ownerPaths;
  late PhoneCountryPreferenceRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    ownerPaths = OwnerPaths(firestore, 'owner-1');
    repository = PhoneCountryPreferenceRepository(ownerPaths);
  });

  test('missing preference uses the Pakistan fallback', () async {
    expect(await repository.load(), 'PK');
  });

  test('saves and reloads the preference inside the owner subtree', () async {
    await repository.save('SA');

    expect(await repository.load(), 'SA');
    expect(
      (await firestore
              .doc('users/owner-1/settings/phone_country_preference')
              .get())
          .exists,
      isTrue,
    );
    expect(
      await PhoneCountryPreferenceRepository(
        OwnerPaths(firestore, 'owner-2'),
      ).load(),
      'PK',
    );
  });

  test('rejects unsupported countries without writing', () async {
    await expectLater(
      repository.save('ZZ'),
      throwsA(
        isA<SettingsException>().having(
          (error) => error.code,
          'code',
          'settings_invalid_phone_country',
        ),
      ),
    );
    expect((await ownerPaths.phoneCountryPreferenceDoc.get()).exists, isFalse);
  });

  test(
    'invalid stored country reports a sync error instead of defaulting',
    () async {
      await ownerPaths.phoneCountryPreferenceDoc.set({
        'defaultPhoneCountry': 'ZZ',
      });

      await expectLater(
        repository.load(),
        throwsA(
          isA<NetworkException>().having(
            (error) => error.code,
            'code',
            'network_sync_failed',
          ),
        ),
      );
    },
  );
}
