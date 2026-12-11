# Tasks

## 1. Domain Logic, Table, and DAO

- [x] 1.1 [feat] Add pure-Dart `MovementLevel`, `EatingQuality`, and sleep-hours validation/formatting helpers in `lib/features/diary/logic/daily_basics.dart` and verify `flutter analyze` passes
- [x] 1.2 [feat] Add `DailyBasics` Drift table (`lib/db/tables/daily_basics.dart`), `DailyBasicsDao` (`lib/db/daos/daily_basics_dao.dart`), bump `AppDatabase.schemaVersion` to `12` with `from11To12` migration, and regenerate Drift code and `drift_schemas/drift_schema_v12.json` via `build_runner` and `drift_dev make-migrations`; verify codegen and `flutter analyze` succeed
- [x] 1.3 [feat] Add `dailyBasicsDaoProvider` and `dayDailyBasicsProvider(day)` in `lib/features/diary/providers/diary_providers.dart` and verify `flutter analyze` passes
- [x] 1.4 [test] Add DAO and migration (`v11 -> v12`) unit tests in `test/db/daos/daily_basics_dao_test.dart` and `test/drift/` verifying upsert-in-place, createdAt preservation, whitespace-only notes, empty-save deletion, and migration; verify `flutter test` passes (covers BA-013, BA-016, BA-023, BA-024)

## 2. Backup and Delete Everything

- [x] 2.1 [feat] Add `dailyBasics` to `DatabaseSnapshot`, `BackupDao.readAll`, `BackupDao.replaceAll`, and `BackupDao.deleteAll` (`lib/db/daos/backup_dao.dart`), and regenerate `backup_dao.g.dart`; verify `flutter analyze` passes
- [x] 2.2 [feat] Serialize, parse, and validate `dailyBasics` in `lib/features/settings/logic/backup_codec.dart` (optional on older backups, strict field/range/uniqueness checks, unknown fields ignored) and verify `flutter analyze` passes
- [x] 2.3 [test] Add backup codec and round-trip tests in `test/features/settings/logic/backup_codec_test.dart` and `test/db/daos/backup_dao_test.dart` verifying export contents, round trip, replace, older-backup compatibility, and damaged-file validation; verify `flutter test` passes (covers DB-007, DB-024, DB-057, DB-058, DB-059, DB-060, DB-061, DB-062, DB-063, DB-064, DB-065)
- [x] 2.4 [feat] Update Delete everything tile description (`lib/features/settings/widgets/storage_section.dart`) and confirmation dialog message (`lib/features/settings/screens/settings_screen.dart`) to include daily basics; verify `flutter analyze` passes
- [x] 2.5 [test] Update and extend Delete everything tests in `test/features/settings/` verifying confirmation copy, atomic rollback, and clearing of daily basics; verify `flutter test` passes (covers DV-001, DV-002, DV-008, DV-015)
