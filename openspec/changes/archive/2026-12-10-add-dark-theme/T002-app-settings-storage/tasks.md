# Tasks

## 1. The table and its migration

- [x] 1.1 [feat] Add `lib/db/tables/app_settings.dart` (`key` text primary key, `value`, `updated_at`), register it in `AppDatabase`, bump `schemaVersion` to 11, add `from10To11` creating the table, and run `dart run drift_dev make-migrations` keeping the snapshot and step files; verify `flutter analyze` is clean
- [x] 1.2 [test] Add a migration test: a version 10 database with a thought and an exercise record opens at version 11 with its data intact and an empty `app_settings`, and update the schema-version and table-list assertions in the existing database tests; verify `flutter test test/db test/drift` passes

## 2. The DAO

- [x] 2.1 [feat] Add `lib/db/daos/app_settings_dao.dart` with `watchSetting(key)` (the stored value or null) and `saveSetting(key, value, {now})` (an upsert that sets `updated_at`); verify analyze is clean
- [x] 2.2 [test] DAO tests: nothing stored reads as null, a saved value is streamed, saving again replaces the value and keeps one row, and two keys do not touch each other; verify the tests pass (covers AT-008)

## 3. The theme choice

- [x] 3.1 [feat] Add `logic/theme_choice.dart` (`themeModeKey`, `themeModeFromStored`, `storedThemeMode`, `themeChoiceLabel`) and `providers/theme_providers.dart` (`appSettingsDaoProvider`, `themeModeProvider` that waits for `databaseReadyProvider` and then maps the stored value, and `setThemeMode`); verify analyze is clean
- [x] 3.2 [test] Logic and provider tests: a missing, unknown or empty stored value reads as System default, `light`, `dark` and `system` read as themselves, the labels are System default, Light and Dark, a fresh database gives System default, and a saved choice arrives on the stream and survives a new provider scope over the same database; verify the tests pass (covers AT-007, AT-008, AT-009)
- [x] 3.3 [test] Keep the choice out of the user's data: with Dark saved, an export holds no theme, importing a backup leaves it Dark, and Delete everything leaves it Dark; verify the tests pass (covers DB-055, DB-056, DV-014)
