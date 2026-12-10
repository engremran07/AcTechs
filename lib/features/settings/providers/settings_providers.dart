import 'package:ac_techs/core/data/phone_country_preference_repository.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/settings/data/account_wipe_service.dart';
import 'package:ac_techs/features/settings/data/branding_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final brandingRepositoryProvider = Provider<BrandingRepository>(
  (ref) => BrandingRepository(ref.watch(ownerPathsProvider)),
);

final phoneCountryPreferenceRepositoryProvider =
    Provider<PhoneCountryPreferenceRepository>(
      (ref) => PhoneCountryPreferenceRepository(ref.watch(ownerPathsProvider)),
    );

final accountWipeServiceProvider = Provider<AccountWipeService>(
  (ref) =>
      AccountWipeService(ref.watch(ownerPathsProvider), FirebaseAuth.instance),
);

/// Report branding for the signed-in owner; defaults when signed out.
final appBrandingProvider = FutureProvider.autoDispose<AppBrandingConfig>((
  ref,
) async {
  if (ref.watch(ownerUidProvider) == null) return AppBrandingConfig.defaults();
  return ref.watch(brandingRepositoryProvider).load();
});

/// The owner's saved default country; older accounts fall back to Pakistan.
final defaultPhoneCountryProvider = FutureProvider.autoDispose<String>((
  ref,
) async {
  if (ref.watch(ownerUidProvider) == null) return PhoneNormalizer.pakistan;
  return ref.watch(phoneCountryPreferenceRepositoryProvider).load();
});

/// Saves the owner's phone-country default, then refreshes its cached value.
final saveDefaultPhoneCountryProvider = Provider<Future<void> Function(String)>(
  (ref) {
    return (country) async {
      await ref.read(phoneCountryPreferenceRepositoryProvider).save(country);
      ref.invalidate(defaultPhoneCountryProvider);
    };
  },
);

/// Saves branding, then refreshes [appBrandingProvider].
final saveBrandingProvider = Provider<Future<void> Function(AppBrandingConfig)>(
  (ref) {
    return (config) async {
      await ref.read(brandingRepositoryProvider).save(config);
      ref.invalidate(appBrandingProvider);
    };
  },
);
