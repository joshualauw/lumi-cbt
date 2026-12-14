# Tasks

## 1. Drift Schema v15, DAOs & Migration

- [x] 1.1 [feat] Add nullable `sleepStart` (`IntColumn`) and `sleepEnd` (`IntColumn`) to `lib/db/tables/daily_basics.dart`, bump `schemaVersion` to `15` in `lib/db/app_database.dart`, run `dart run drift_dev make-migrations` and `dart run build_runner build --delete-conflicting-outputs`, and add `deleteSetting(String key)` to `lib/db/daos/app_settings_dao.dart` — verify `flutter analyze` passes
- [x] 1.2 [feat] Update `DailyBasicsDao.saveForDay` in `lib/db/daos/daily_basics_dao.dart` to accept optional `sleepStart` and `sleepEnd` and validate continuous `sleepHours` (`> 0.0 && <= 24.0`) — verify `flutter analyze` passes
- [x] 1.3 [test] Run Drift migration tests (`test/drift/`) and update/add DAO tests covering v14→v15 migration, `sleepStart`/`sleepEnd` persistence, and `AppSettingsDao.deleteSetting` — verify `flutter test test/drift/ test/db/daos/` passes

## 2. Sleep Duration Logic, Backup Codec & Summary Bucket Continuity

- [x] 2.1 [feat] Update `lib/features/diary/logic/daily_basics.dart` to validate continuous `sleepHours` (`> 0.0 && <= 24.0`), format exact hours/minutes (`7 h 20 m`, `7 h`), and add `computeSleepWindow(wakeDate, bedtime, wakeTime)` handling midnight crossing — verify `flutter analyze` passes
- [x] 2.2 [feat] Update `lib/features/settings/logic/backup_codec.dart` to serialize/deserialize optional `sleepStart`/`sleepEnd` and validate continuous `sleepHours` (`> 0 && <= 24`) + `sleepEnd > sleepStart` — verify `flutter analyze` passes
- [x] 2.3 [feat] Update `SleepBucket.fromHours` in `lib/features/summary/logic/mood_summary.dart` to continuous ranges (`Good` `7.0–9.0`, `Okay` `6.0..<7.0` or `>9.0..10.0`, `Poor` `<6.0` or `>10.0`) — verify `flutter analyze` passes
- [x] 2.4 [test] Update unit tests for `daily_basics.dart`, `backup_codec.dart`, and `mood_summary_test.dart` covering continuous sleep validation/formatting, midnight-crossing windows, non-half-hour backup round-trip/validation, and continuous `SleepBucket` boundaries — verify `flutter test test/features/diary/logic/ test/features/settings/logic/ test/features/summary/logic/` passes (covers DB-059, DB-060, DB-061, DB-062, DB-063, DB-064, DB-065, DB-077, SU-010, SU-011, SU-012)
