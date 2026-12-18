import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Result of requesting Android notification and exact-alarm permissions.
enum ReminderPermissionResult { granted, notificationDenied, exactAlarmDenied }

/// Abstraction over local notification scheduling so Settings can be tested
/// without platform channels.
abstract interface class DiaryReminderScheduler {
  Future<void> initialize({VoidCallback? onTap});
  Future<ReminderPermissionResult> ensurePermissions();
  Future<void> scheduleDaily({required int hour, required int minute});
  Future<void> cancel();
}

/// Android local-notification implementation using [FlutterLocalNotificationsPlugin].
class LocalDiaryReminderScheduler implements DiaryReminderScheduler {
  LocalDiaryReminderScheduler({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int _notificationId = 1;
  static const String _channelId = 'diary_reminder';
  static const String _channelName = 'Diary reminder';
  static const String _channelDescription =
      'Daily reminder to log your Diary entry.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _tzInitialized = false;

  @override
  Future<void> initialize({VoidCallback? onTap}) async {
    if (_initialized) return;
    _initialized = true;
    await _ensureTimezone();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload == '/diary') {
          onTap?.call();
        }
      },
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails != null &&
        launchDetails.didNotificationLaunchApp &&
        launchDetails.notificationResponse?.payload == '/diary') {
      onTap?.call();
    }
  }

  Future<void> _ensureTimezone() async {
    if (!_tzInitialized) {
      tz_data.initializeTimeZones();
      _tzInitialized = true;
    }
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Fall back to UTC if the platform timezone cannot be resolved.
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<ReminderPermissionResult> ensurePermissions() async {
    await initialize();
    final android = _android;
    if (android == null) return ReminderPermissionResult.granted;

    final notifGranted = await android.requestNotificationsPermission() ?? true;
    if (!notifGranted) return ReminderPermissionResult.notificationDenied;

    var exactAllowed = await android.canScheduleExactNotifications() ?? true;
    if (!exactAllowed) {
      exactAllowed = await android.requestExactAlarmsPermission() ?? false;
    }
    if (!exactAllowed) return ReminderPermissionResult.exactAlarmDenied;

    return ReminderPermissionResult.granted;
  }

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async {
    await initialize();
    await _ensureTimezone();

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );

    await _plugin.zonedSchedule(
      id: _notificationId,
      title: 'Time for your Diary',
      body: 'Take a moment to check in with your day.',
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: '/diary',
    );
  }

  @override
  Future<void> cancel() async {
    await initialize();
    await _plugin.cancel(id: _notificationId);
  }
}
