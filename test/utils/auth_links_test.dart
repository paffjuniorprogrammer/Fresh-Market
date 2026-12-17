import 'package:flutter_test/flutter_test.dart';
import 'package:potato_app/utils/auth_links.dart';

void main() {
  group('isAuthCallbackUri', () {
    test('ignores normal website URLs', () {
      expect(isAuthCallbackUri(Uri.parse('https://www.pafly.rw/')), isFalse);
      expect(
        isAuthCallbackUri(
          Uri.parse('https://www.pafly.rw/?utm_source=customer'),
        ),
        isFalse,
      );
      expect(
        isAuthCallbackUri(Uri.parse('https://www.pafly.rw/#/login')),
        isFalse,
      );
    });

    test('recognizes configured auth callback routes', () {
      expect(
        isAuthCallbackUri(Uri.parse('https://www.pafly.rw/auth-confirmation')),
        isTrue,
      );
      expect(isAuthCallbackUri(Uri.parse('pafly://reset-password')), isTrue);
    });

    test('recognizes Supabase callback parameters', () {
      expect(
        isAuthCallbackUri(Uri.parse('https://www.pafly.rw/?code=auth-code')),
        isTrue,
      );
      expect(
        isAuthCallbackUri(
          Uri.parse('https://www.pafly.rw/#access_token=token&type=recovery'),
        ),
        isTrue,
      );
      expect(
        isAuthCallbackUri(
          Uri.parse('https://www.pafly.rw/?error=access_denied'),
        ),
        isTrue,
      );
    });
  });
}
