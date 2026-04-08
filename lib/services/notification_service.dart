import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/expiry_item.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);
  }

  Future<void> scheduleExpiryAlert(ExpiryItem item) async {
    final alertDate = item.expiryDate.subtract(
      Duration(days: item.category.alertDaysBeforeExpiry),
    );

    if (alertDate.isBefore(DateTime.now())) return;

    final (title, body) = _buildNotificationContent(item);

    await _notifications.zonedSchedule(
      item.id.hashCode,
      title,
      body,
      tz.TZDateTime.from(alertDate, tz.local),
      NotificationDetails(
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          categoryIdentifier: item.category.name,
        ),
        android: AndroidNotificationDetails(
          'expiry_alerts',
          'Expiry Alerts',
          channelDescription: 'Alerts for expiring items',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  (String, String) _buildNotificationContent(ExpiryItem item) {
    switch (item.category) {
      case ItemCategory.food:
        return (
          '⚠️ Food Expiring Soon',
          '${item.name} expires tomorrow — use it or lose it!',
        );
      case ItemCategory.subscription:
        final priceText = item.price != null
            ? ' (\$${item.price!.toStringAsFixed(2)}/mo)'
            : '';
        return (
          '💳 Subscription Renewal Alert',
          '${item.name}$priceText renews in 2 days. Check for price hikes!',
        );
      case ItemCategory.document:
        return (
          '📄 Document Renewal Needed',
          '${item.name} expires in 3 months — start the renewal process now.',
        );
    }
  }

  Future<void> cancelAlert(String itemId) async {
    await _notifications.cancel(itemId.hashCode);
  }

  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}
