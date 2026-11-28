import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Seoul'));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(settings);
  }

  static Future<void> requestPermissions() async {
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  static Future<void> syncChecklistNotification(
    Map<String, dynamic> checklist,
  ) async {
    final int notificationId = int.tryParse(checklist['id'].toString()) ?? 0;
    final String? rawAlarm = checklist['alarm_time']?.toString();
    final List items = (checklist['items'] as List?) ?? [];

    final checkedNames = items
        .where((it) => it['is_checked']?.toString() == '1')
        .map((it) => it['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList();

    final parsedTime = _parseTime(rawAlarm);
    if (parsedTime == null || checkedNames.isEmpty) {
      await cancelNotification(notificationId);
      return;
    }

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      parsedTime.$1,
      parsedTime.$2,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final bodyText = '잠깐만! ${checkedNames.join(', ')} 챙기세요';

    const androidDetails = AndroidNotificationDetails(
      'jamkkanman_alarm_channel',
      '챙김 알림',
      channelDescription: '지정한 시간에 선택된 물품을 알려줍니다.',
      importance: Importance.max,
      priority: Priority.high,
    );

    await _notifications.zonedSchedule(
      notificationId,
      '잠깐만',
      bodyText,
      scheduledDate,
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    debugPrint('알림 예약: $scheduledDate -> $bodyText');
  }

  static Future<void> cancelNotification(dynamic checklistId) async {
    final int notificationId = int.tryParse(checklistId.toString()) ?? 0;
    await _notifications.cancel(notificationId);
  }

  static (int, int)? _parseTime(String? rawAlarm) {
    if (rawAlarm == null) return null;
    final str = rawAlarm.trim();
    if (str.isEmpty || str.toLowerCase() == 'null') return null;

    final isAm = str.startsWith('오전');
    final isPm = str.startsWith('오후');
    final timePart = str.replaceFirst(RegExp(r'^(오전|오후)\s*'), '');

    final parts = timePart.split(':');
    if (parts.length < 2) return null;

    int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;

    if (isAm && hour == 12) hour = 0;
    if (isPm && hour < 12) hour += 12;

    return (hour, minute);
  }
}
