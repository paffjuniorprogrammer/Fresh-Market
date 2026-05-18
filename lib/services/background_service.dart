import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class PotatoBackgroundService {
  static const notificationChannelId = 'fresh_market_orders';
  static const notificationChannelName = 'PAFLY Orders';
  static const notificationChannelDescription =
      'Local notification channel for PAFLY alerts';
  static const clientNotificationChannelId = 'fresh_market_updates';
  static const clientNotificationChannelName = 'PAFLY Updates';
  static const clientNotificationChannelDescription =
      'Payment and order update notifications for PAFLY clients';

  static Future<void> initializeService() async {
    if (kIsWeb) {
      debugPrint('Local notification channel setup skipped on Web.');
      return;
    }

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    const AndroidNotificationChannel orderChannel = AndroidNotificationChannel(
      notificationChannelId,
      notificationChannelName,
      description: notificationChannelDescription,
      importance: Importance.max,
    );
    const AndroidNotificationChannel clientChannel = AndroidNotificationChannel(
      clientNotificationChannelId,
      clientNotificationChannelName,
      description: clientNotificationChannelDescription,
      importance: Importance.max,
    );

    final androidNotifications = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidNotifications?.createNotificationChannel(orderChannel);
    await androidNotifications?.createNotificationChannel(clientChannel);
  }
}
