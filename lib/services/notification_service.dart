import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter/services.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();

    const settings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(settings);

    // 🔹 iOS
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    // 🔹 Android 13+ POST_NOTIFICATIONS
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Controlla se possiamo usare allarmi esatti
  static Future<void> checkExactAlarmPermission() async {
    if (Platform.isAndroid) {
      const channel = MethodChannel('alarm_permission');
      try {
        final granted =
            await channel.invokeMethod<bool>('checkExactAlarm') ?? false;
        if (!granted) {
          // 🔹 Apri impostazioni di sistema
          await channel.invokeMethod('openExactAlarmSettings');
        }
      } catch (e) {
        print("⚠️ Errore controllo exact alarm: $e");
      }
    }
  }

  static Future<void> scheduleLessonNotification({
    required String id,
    required String title,
    required DateTime start,
  }) async {
    final scheduled = start.subtract(const Duration(minutes: 30));
    if (scheduled.isBefore(DateTime.now())) return;

    print("⏰ Programmo notifica esatta per $title alle $scheduled");

    await _plugin.zonedSchedule(
      id.hashCode,
      'Lezione in arrivo 📚',
      '$title inizia tra 30 minuti!',
      tz.TZDateTime.from(scheduled, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'lezioni_channel',
          'Lezioni',
          channelDescription: 'Promemoria lezioni programmate',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelLessonNotification(String id) async {
    await _plugin.cancel(id.hashCode);
  }

  static Future<void> showTest() async {
    await _plugin.show(
      9999,
      'Test notifica 🚀',
      'Se la vedi, le notifiche sono attive',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'test_channel',
          'Test',
          channelDescription: 'Notifiche di test',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
