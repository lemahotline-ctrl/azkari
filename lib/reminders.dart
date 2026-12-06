import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'cities.dart';
import 'prayer_times.dart';

/// تنبيه أذكار الصباح بعد الفجر وأذكار المساء بعد العصر.
///
/// كل شيء محسوب على الجهاز: لا فايربيز ولا خادم ولا إنترنت.
class Reminders {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const MethodChannel _platform = MethodChannel('app.azkari/haptics');

  static const String _channelId = 'azkar_reminders';
  static const String _channelName = 'تنبيه الأذكار';
  static const String _channelDescription =
      'تنبيه بعد الفجر لأذكار الصباح وبعد العصر لأذكار المساء';

  /// عدد الأيام التي تُجدول مسبقًا حتى تعمل التنبيهات دون فتح التطبيق.
  static const int _daysAhead = 30;

  static bool _initialized = false;

  /// يُستدعى عند الضغط على التنبيه: 'morning' أو 'evening'.
  static void Function(String target)? onOpen;

  static Future<void> ensureInitialized() async {
    if (_initialized) {
      return;
    }
    tzdata.initializeTimeZones();
    const AndroidInitializationSettings android =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(android: android),
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final String? payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          onOpen?.call(payload);
        }
      },
    );
    _initialized = true;
  }

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// هل النظام يسمح لنا بإظهار تنبيهات الآن؟
  static Future<bool> hasPermission() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      await ensureInitialized();
      return await _android?.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// يطلب إذن التنبيهات إن لم يكن ممنوحًا، ويعيد النتيجة.
  /// إن كان مرفوضًا سابقًا فلن يظهر الطلب مرة أخرى، ويعيد false.
  static Future<bool> requestPermission() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      await ensureInitialized();
      if (await hasPermission()) {
        return true;
      }
      final bool granted = await _android?.requestNotificationsPermission() ?? false;
      if (granted) {
        await _android?.requestExactAlarmsPermission();
      }
      return granted;
    } catch (_) {
      return false;
    }
  }

  /// فتح شاشة إعدادات تنبيهات التطبيق في النظام.
  static Future<void> openSystemSettings() async {
    try {
      await _platform.invokeMethod<void>('openNotificationSettings');
    } catch (_) {
      // لا شيء: الجهاز لا يوفّر هذه الشاشة.
    }
  }

  static Future<void> cancelAll() async {
    try {
      await ensureInitialized();
      await _plugin.cancelAll();
    } catch (_) {
      // التنبيهات غير متاحة على هذا الجهاز.
    }
  }

  /// يمسح الجدول القديم ويبني جدول الشهر القادم من جديد، بتوقيت المدينة نفسها
  /// لا بتوقيت الجهاز، حتى يصيب التنبيه لحظته الصحيحة في أي مدينة.
  static Future<void> reschedule({
    required bool enabled,
    required AzkarCity city,
    required CalcMethod method,
    DateTime? from,
  }) async {
    await cancelAll();
    if (!enabled || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    try {
      await ensureInitialized();
      final tz.Location location = tz.getLocation(city.timeZone);
      final tz.TZDateTime now =
          from == null ? tz.TZDateTime.now(location) : tz.TZDateTime.from(from, location);
      const AndroidNotificationDetails details = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      );
      const NotificationDetails notificationDetails =
          NotificationDetails(android: details);

      for (int day = 0; day < _daysAhead; day++) {
        final tz.TZDateTime date =
            tz.TZDateTime(location, now.year, now.month, now.day + day);
        try {
          final DayPrayerTimes times = computeDayPrayerTimes(
            location: location,
            date: date,
            latitude: city.latitude,
            longitude: city.longitude,
            method: method,
          );
          await _scheduleOne(
            id: _idFor(date, 0),
            when: times.fajr,
            now: now,
            title: 'أذكار الصباح',
            body: 'حان وقت أذكار الصباح بعد صلاة الفجر',
            payload: 'morning',
            details: notificationDetails,
          );
          await _scheduleOne(
            id: _idFor(date, 1),
            when: times.asr,
            now: now,
            title: 'أذكار المساء',
            body: 'حان وقت أذكار المساء بعد صلاة العصر',
            payload: 'evening',
            details: notificationDetails,
          );
        } catch (_) {
          // يوم لا تُحسب مواقيته: نتجاوزه ونكمل بقية الشهر.
        }
      }
    } catch (_) {
      // إن فشل الجدول لا نُسقط التطبيق.
    }
  }

  static int _idFor(DateTime date, int slot) =>
      ((date.year % 100) * 10000 + date.month * 100 + date.day) * 2 + slot;

  static Future<void> _scheduleOne({
    required int id,
    required tz.TZDateTime when,
    required tz.TZDateTime now,
    required String title,
    required String body,
    required String payload,
    required NotificationDetails details,
  }) async {
    if (!when.isAfter(now)) {
      return;
    }
    final tz.TZDateTime scheduled = when;
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    } catch (_) {
      // لا إذن للمنبهات الدقيقة: نجدول بشكل تقريبي بدلًا من إسقاط التنبيه.
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    }
  }
}
