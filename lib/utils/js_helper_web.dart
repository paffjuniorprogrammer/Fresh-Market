// ignore_for_file: avoid_web_libraries_in_flutter
// ignore: deprecated_member_use
import 'dart:js' as js;

abstract class JsHelper {
  static void setOnAppInstallable(void Function() callback) {
    js.context['onAppInstallable'] = callback;
  }

  static Future<bool> triggerAppInstall() async {
    final result = await js.context.callMethod('triggerAppInstall');
    return result == true;
  }

  static void setOnAppUpdateAvailable(void Function() callback) {
    js.context['onAppUpdateAvailable'] = callback;
  }

  static void reloadApp() {
    js.context.callMethod('reloadApp');
  }

  static void cleanAuthCallbackUrl() {
    final path = js.context['location']['pathname'] as String;
    js.context['history'].callMethod('replaceState', [null, '', path]);
  }

  static String getNotificationPermission() {
    if (js.context['Notification'] != null) {
      return js.context['Notification']['permission'] as String;
    }
    return 'default';
  }
}
