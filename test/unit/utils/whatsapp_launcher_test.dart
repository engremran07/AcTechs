import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/utils/whatsapp_launcher.dart';

void main() {
  tearDown(WhatsAppLauncher.resetLauncher);

  group('WhatsAppLauncher.buildWhatsAppUri', () {
    test('uses wa.me with digits only', () {
      expect(
        WhatsAppLauncher.buildWhatsAppUri('+923001234567').toString(),
        'https://wa.me/923001234567',
      );
      expect(
        WhatsAppLauncher.buildWhatsAppUri('0501234567').toString(),
        'https://wa.me/966501234567',
      );
    });

    test('url-encodes the optional message and ignores blank ones', () {
      expect(
        WhatsAppLauncher.buildWhatsAppUri(
          '+966501234567',
          message: 'Hi & welcome',
        ).toString(),
        'https://wa.me/966501234567?text=Hi%20%26%20welcome',
      );
      expect(
        WhatsAppLauncher.buildWhatsAppUri(
          '+966501234567',
          message: '  ',
        ).toString(),
        'https://wa.me/966501234567',
      );
    });

    test('returns null for an invalid number', () {
      expect(WhatsAppLauncher.buildWhatsAppUri('12345'), isNull);
      expect(WhatsAppLauncher.buildTelUri(''), isNull);
    });
  });

  test('buildTelUri builds a tel: uri with the E.164 number', () {
    expect(
      WhatsAppLauncher.buildTelUri('03001234567').toString(),
      'tel:+923001234567',
    );
  });

  group('open / call', () {
    test(
      'open launches the whatsapp:// scheme so the user can pick the app',
      () async {
        final launched = <Uri>[];
        WhatsAppLauncher.launchUri = (uri) async {
          launched.add(uri);
          return true;
        };
        await WhatsAppLauncher.open('+923001234567', message: 'Salam');
        expect(launched, hasLength(1));
        expect(
          launched.single.toString(),
          'whatsapp://send?phone=923001234567&text=Salam',
        );
      },
    );

    test('open falls back to wa.me when no app handles the scheme', () async {
      final launched = <Uri>[];
      WhatsAppLauncher.launchUri = (uri) async {
        launched.add(uri);
        return uri.scheme != 'whatsapp';
      };
      await WhatsAppLauncher.open('+923001234567', message: 'Salam');
      expect(launched, hasLength(2));
      expect(launched.first.scheme, 'whatsapp');
      expect(launched.last.toString(), 'https://wa.me/923001234567?text=Salam');
    });

    test('call launches the tel: uri', () async {
      Uri? launched;
      WhatsAppLauncher.launchUri = (uri) async {
        launched = uri;
        return true;
      };
      await WhatsAppLauncher.call('+966501234567');
      expect(launched.toString(), 'tel:+966501234567');
    });

    test('open throws a typed exception when launching fails', () async {
      WhatsAppLauncher.launchUri = (_) async => false;
      await expectLater(
        WhatsAppLauncher.open('+923001234567'),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            'whatsapp_unavailable',
          ),
        ),
      );
    });

    test('open maps platform errors to a typed exception', () async {
      WhatsAppLauncher.launchUri = (_) async =>
          throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
      await expectLater(
        WhatsAppLauncher.open('+923001234567'),
        throwsA(isA<AppException>()),
      );
    });

    test('call throws a typed exception when launching fails', () async {
      WhatsAppLauncher.launchUri = (_) async => false;
      await expectLater(
        WhatsAppLauncher.call('+923001234567'),
        throwsA(
          isA<AppException>().having((e) => e.code, 'code', 'call_unavailable'),
        ),
      );
    });

    test('invalid numbers are rejected without launching', () async {
      var called = false;
      WhatsAppLauncher.launchUri = (_) async {
        called = true;
        return true;
      };
      await expectLater(
        WhatsAppLauncher.open('nope'),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            'contact_invalid_number',
          ),
        ),
      );
      expect(called, isFalse);
    });
  });
}
