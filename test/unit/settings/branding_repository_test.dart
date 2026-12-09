import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/settings/data/branding_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late OwnerPaths paths;
  late BrandingRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    paths = OwnerPaths(firestore, 'owner-1');
    repository = BrandingRepository(paths);
  });

  test('load returns defaults when nothing is saved', () async {
    final config = await repository.load();

    expect(config.companyName, '');
    expect(config.logoBase64, '');
  });

  test('save then load round-trips under the owner subtree', () async {
    await repository.save(
      const AppBrandingConfig(
        companyName: 'Cool Air',
        phoneNumber: '+966512345678',
        logoBase64: 'abc',
      ),
    );

    final config = await repository.load();
    expect(config.companyName, 'Cool Air');
    expect(config.phoneNumber, '+966512345678');
    final raw = await firestore
        .doc(
          'users/owner-1/${AppConstants.settingsCollection}/'
          '${AppConstants.brandingDocId}',
        )
        .get();
    expect(raw.exists, isTrue);
  });

  test('save rejects logos over 300000 characters', () async {
    final tooLarge = AppBrandingConfig.defaults().copyWith(
      logoBase64: 'a' * (BrandingRepository.maxLogoBase64Length + 1),
    );

    await expectLater(
      repository.save(tooLarge),
      throwsA(
        isA<AppException>().having(
          (e) => e.code,
          'code',
          'branding_logo_too_large',
        ),
      ),
    );
    expect((await paths.brandingDoc.get()).exists, isFalse);
  });

  test('save accepts a logo of exactly 300000 characters', () async {
    final atLimit = AppBrandingConfig.defaults().copyWith(
      logoBase64: 'a' * BrandingRepository.maxLogoBase64Length,
    );

    await repository.save(atLimit);

    expect(
      (await repository.load()).logoBase64.length,
      BrandingRepository.maxLogoBase64Length,
    );
  });
}
