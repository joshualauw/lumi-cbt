# Tasks

## 1. Packages & Android Setup

- [x] 1.1 [feat] Add `flutter_local_notifications`, `timezone`, and `flutter_timezone` to `pubspec.yaml`, enable core library desugaring (`isCoreLibraryDesugaringEnabled = true` + `desugar_jdk_libs`) in `android/app/build.gradle.kts`, and add `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, and the plugin's boot receivers to `android/app/src/main/AndroidManifest.xml` — verify `flutter pub get` and `flutter analyze` pass

## 2. Reminder Preference & Scheduler

- [x] 2.1 [feat] Add `DiaryReminderSetting` (`enabled`, `hour`, `minute`, encode/decode for `app_settings` key `diary_reminder`, default off at `20:00`) in `lib/features/settings/logic/diary_reminder.dart` — verify `flutter analyze` passes
- [x] 2.2 [test] Add `test/features/settings/logic/diary_reminder_test.dart` covering default decode, round-trip encode/decode, invalid stored values, and verifying `app_settings` is excluded from Backup and kept across Delete everything — verify `flutter test test/features/settings/logic/diary_reminder_test.dart` passes (covers DR-013, DR-014)
- [x] 2.3 [feat] Add `DiaryReminderScheduler` interface and `LocalDiaryReminderScheduler` implementation (`ensurePermissions`, exact daily `zonedSchedule`, `cancel`, and tap callback) in `lib/features/settings/logic/diary_reminder_scheduler.dart`, plus `diaryReminderProvider` and `diaryReminderSchedulerProvider` in `lib/features/settings/providers/diary_reminder_providers.dart` — verify `flutter analyze` passes
- [x] 2.4 [feat] Wire `LocalDiaryReminderScheduler.initialize(onTap: () => router.go('/diary'))` on app startup in `lib/app/lumi_app.dart` — verify `flutter analyze` passes
- [x] 2.5 [test] Add `test/features/settings/providers/diary_reminder_providers_test.dart` covering live updates, enabling/disabling/changing time through `FakeDiaryReminderScheduler`, and tap-to-Diary routing — verify `flutter test test/features/settings/providers/` passes (covers DR-005, DR-009, DR-011, DR-012, DR-015)

## Workflow follow-up

- Run `flutter analyze` and `flutter test test/features/settings/` before starting T002.
