# Tasks

T002 is tooling and styling; it adds no spec behavior, so its tests carry no scenario codes.

## 1. Theme

- [x] 1.1 [feat] Add `lib/theme/app_theme.dart` with `buildAppTheme()` (Material 3, `ColorScheme.fromSeed` from `#3F6148`, light only) and `lib/theme/spacing.dart` with the 4, 8, 12, 16, 24, 32 scale; verify `flutter analyze` passes
- [x] 1.2 [test] Add `test/theme/app_theme_test.dart`: the theme uses Material 3, its color scheme matches the seeded scheme, and the spacing scale is ascending; verify `flutter test test/theme` passes

## 2. Database

- [x] 2.1 [feat] Add `lib/db/app_database.dart` with `AppDatabase` (no tables, `schemaVersion` 1, `MigrationStrategy` calling `createAll()`, constructor taking a `QueryExecutor`, default connection `driftDatabase(name: 'lumi')`) and run `dart run build_runner build`; verify `app_database.g.dart` exists and `flutter analyze` passes
- [x] 2.2 [feat] Record the version 1 schema snapshot in `drift_schemas/` with `drift_dev`'s migration tooling, or, if it refuses an empty schema, note the deferral to `flutter-thoughts` in T002's design Decisions; verify the snapshot file exists or the note is written
- [x] 2.3 [feat] Add `lib/db/database_provider.dart` with `databaseProvider` (closes the database on dispose) and `databaseReadyProvider` (a `FutureProvider` running `SELECT 1`); verify `flutter analyze` passes
- [x] 2.4 [test] Add `test/db/app_database_test.dart` using `NativeDatabase.memory()`: the database opens, `schemaVersion` is 1, `SELECT 1` returns 1, and `databaseReadyProvider` completes with the database overridden; verify `flutter test test/db` passes
