import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'platform_info.dart';

/// Local notification when a required item is missing after a scan.
abstract class NotificationService {
  Future<void> showMissing({required String title, required String body});
}

/// Used on Windows/web/tests — records nothing, never touches a plugin.
class NoopNotificationService implements NotificationService {
  const NoopNotificationService();

  @override
  Future<void> showMissing({required String title, required String body}) async {}
}

/// Android implementation (flutter_local_notifications). Any failure is
/// swallowed: a notification must never break the scan flow.
class LocalNotificationService implements NotificationService {
  LocalNotificationService([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    const AndroidInitializationSettings android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(android: android);
    await _plugin.initialize(settings: settings);
    _ready = true;
  }

  @override
  Future<void> showMissing({required String title, required String body}) async {
    try {
      await _init();
      const AndroidNotificationDetails android = AndroidNotificationDetails(
        'bagsense_missing',
        'Missing items',
        channelDescription: 'Alert when an item is missing after a scan',
        importance: Importance.high,
        priority: Priority.high,
      );
      await _plugin.show(
        id: 1001,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(android: android),
      );
    } catch (_) {
      // never crash the UI for a notification
    }
  }
}

/// Android → local notifications; everywhere else → no-op.
NotificationService createNotificationService() =>
    isAndroidOs ? LocalNotificationService() : const NoopNotificationService();
