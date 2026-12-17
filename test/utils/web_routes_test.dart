import 'package:flutter_test/flutter_test.dart';
import 'package:potato_app/utils/web_routes.dart';

void main() {
  group('webRouteForUri', () {
    test('resolves clean URLs to app screens', () {
      expect(
        webRouteForUri(Uri.parse('https://www.pafly.rw/login')),
        WebRoute.login,
      );
      expect(
        webRouteForUri(Uri.parse('https://www.pafly.rw/signup')),
        WebRoute.signup,
      );
      expect(
        webRouteForUri(Uri.parse('https://www.pafly.rw/home')),
        WebRoute.home,
      );
    });

    test('keeps the previous hash register URL working', () {
      expect(
        webRouteForUri(Uri.parse('https://www.pafly.rw/#/register')),
        WebRoute.signup,
      );
    });

    test('uses the app home for the root and unknown paths', () {
      expect(webRouteForUri(Uri.parse('https://www.pafly.rw/')), WebRoute.home);
      expect(
        webRouteForUri(Uri.parse('https://www.pafly.rw/unknown')),
        WebRoute.home,
      );
    });
  });
}
