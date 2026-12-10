import 'package:flutter_test/flutter_test.dart';
import 'package:vela/features/account/account_service.dart';
import 'package:vela/features/account/native_credentials.dart';

void main() {
  test(
    'Google requires the web client ID on both platforms and the iOS ID on iOS',
    () {
      for (final (iosId, webId, iosReady, androidReady) in [
        ('', '', false, false),
        ('ios', '', false, false),
        ('', 'web', false, true),
        ('ios', 'web', true, true),
      ]) {
        expect(
          hasGoogleClientIds(
            isIos: true,
            iosClientId: iosId,
            webClientId: webId,
          ),
          iosReady,
        );
        expect(
          hasGoogleClientIds(
            isIos: false,
            iosClientId: iosId,
            webClientId: webId,
          ),
          androidReady,
        );
      }
    },
  );

  test('Apple-linked accounts require iOS even when Google is also linked', () {
    for (final providers in [
      {'apple'},
      {'google', 'apple'},
    ]) {
      expect(
        () => requiresAppleDeletionCode(providers, isIos: false),
        throwsA(isA<AppleDeletionRequiresIos>()),
      );
      expect(requiresAppleDeletionCode(providers, isIos: true), isTrue);
    }
  });

  test(
    'anonymous and Google-only accounts can delete without an Apple code',
    () {
      for (final isIos in [true, false]) {
        expect(requiresAppleDeletionCode({}, isIos: isIos), isFalse);
        expect(requiresAppleDeletionCode({'google'}, isIos: isIos), isFalse);
      }
    },
  );
}
