---
status: done
depends_on: []
---

# Design

## Context

Lumi stores device-local preferences in Drift's `app_settings` key-value table (`AppSettingsDao`, excluded from Backup and kept on Delete everything) and routes via `go_router` (`buildRouter` in `lib/app/router.dart`, default `/diary`). `android/app/build.gradle.kts` currently uses `JavaVersion.VERSION_17` without core library desugaring, and `AndroidManifest.xml` has no notification or alarm permissions. Specs: `specs/diary-reminder/spec.md`.

## Goals / Non-Goals

**Goals:**
- Persistence helpers for `DiaryReminderSetting` (`enabled`, `hour`, `minute`) in `app_settings`.
- Android notification scheduling & permission service behind a small testable interface (`DiaryReminderScheduler`).
- Riverpod providers (`diaryReminderProvider`, `diaryReminderSchedulerProvider`) and a controller/helper for enable, change time, and disable flows.
- Tap-to-Diary routing when the notification is tapped (both cold start and warm app).

**Non-Goals:**
- Settings UI widgets (T002).
- iOS notification setup or custom notification sound/actions.

## Decisions

1. **Packages (`ARCHITECTURE.md` addition)**: add `flutter_local_notifications`, `timezone`, and `flutter_timezone` to `pubspec.yaml` for exact daily local scheduling in the phone's local IANA timezone (`tz.local` resolved via `FlutterTimezone.getLocalTimezone()`). Alternative: `android_alarm_manager_plus` + custom notification plugin; rejected, `flutter_local_notifications` handles both scheduling and displaying in one maintained plugin.
2. **Android Gradle & Manifest (`ARCHITECTURE.md` addition)**: set `compileSdk = 37` (required by `flutter_local_notifications` 23.2.0 / `androidx.core:1.19.0`) and enable `isCoreLibraryDesugaringEnabled = true` in `android/app/build.gradle.kts` (`compileOptions`) with `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")`. Add `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED` permissions and `ScheduledNotificationReceiver` / `ScheduledNotificationBootReceiver` to `android/app/src/main/AndroidManifest.xml` so exact alarms survive reboots.
3. **Storage in `app_settings`**: store under a single key `diary_reminder` as `<0|1>:<HH>:<MM>` (e.g. `1:20:30`, default when unset: `enabled: false, hour: 20, minute: 0`). Single key keeps `AppSettingsDao.watchSetting` atomic when toggling or changing time.
4. **Testable scheduler interface**: define `abstract interface class DiaryReminderScheduler` in `lib/features/settings/logic/diary_reminder_scheduler.dart` with:
   - `Future<ReminderPermissionResult> ensurePermissions()` (requests `POST_NOTIFICATIONS` on Android 13+ and `SCHEDULE_EXACT_ALARM` on Android 14+ if not granted, returning `granted`, `notificationDenied`, or `exactAlarmDenied`).
   - `Future<void> scheduleDaily({required int hour, required int minute})` (`zonedSchedule` with `AndroidScheduleMode.exactAllowWhileIdle`, `DateTimeComponents.time`, fixed notification id `1`, channel `diary_reminder`, title `'Time for your Diary'`, body `'Take a moment to check in with your day.'`, payload `'/diary'`).
   - `Future<void> cancel()`.
   Default `diaryReminderSchedulerProvider` returns `LocalDiaryReminderScheduler`; widget tests override it with a fake.
5. **Tap-to-Diary routing**: initialize `LocalDiaryReminderScheduler` in `LumiApp` / `DatabaseGate` with a callback that calls `router.go('/diary')` when `onDidReceiveNotificationResponse` fires (and check `getNotificationAppLaunchDetails()` on startup; since `initialLocation` is already `'/diary'`, cold-start already lands on Diary).

## Risks / Trade-offs

- [Android 14+ denies `SCHEDULE_EXACT_ALARM` by default and sends the user to system Settings] → `ensurePermissions()` checks `canScheduleExactNotifications()` first, only prompts when false, and re-checks after returning; if still denied, leaves the switch off and returns `exactAlarmDenied` so UI can show a calm message.
- [Device timezone changes or DST] → `zonedSchedule` with `tz.local` and `DateTimeComponents.time` handles DST transitions for the local clock time; initializing `tz.local` at app startup and before scheduling keeps it current.
