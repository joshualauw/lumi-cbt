# Tasks

## 1. Table and migration

- [x] 1.1 [feat] Add `lib/db/tables/diary_entries.dart` (`id`, unique `day`, `mood`, `body` default empty, `created_at`, `updated_at`), register it in `AppDatabase`, raise `schemaVersion` to 8 and add `from7To8` creating the table; run `dart run build_runner build` and `dart run drift_dev make-migrations`, and verify `flutter analyze` is clean and `drift_schemas/` has the version 8 snapshot
- [x] 1.2 [test] Extend the migration tests so a version 7 database with a thought, a rating and a supplement item upgrades to 8 with all of that data intact and an empty `diary_entries` table; verify the generated drift migration test and `test/db/app_database_migration_test.dart` pass (covers none: schema-only, no scenario describes it)

## 2. Mood, day keys and month grid

- [x] 2.1 [feat] Add `lib/features/diary/logic/mood.dart` with `enum Mood` (value 0 to 5, emoji 😞 🙁 😐 🙂 😊 😄, labels Awful, Bad, Meh, Okay, Good, Great) and a `Mood.fromValue` that returns null outside 0 to 5; verify with the test in 2.4
- [x] 2.2 [feat] Add `lib/features/diary/logic/diary_day.dart` with `dayKey(DateTime)`, `parseDayKey(String)` (null unless a real calendar date in `YYYY-MM-DD`), `formatDayLong` ("Wednesday 9 December 2026") and `formatDayShort` ("9 December 2026"); verify with the test in 2.4
- [x] 2.3 [feat] Add `lib/features/diary/logic/month_grid.dart` building a month as rows of seven nullable days with Monday first, including leap years; verify with the test in 2.4
- [x] 2.4 [test] Unit-test the three helpers: six moods in order with their names and no numbers in labels, `dayKey` uses the local date (an instant at 00:10 local belongs to that day), `parseDayKey` rejects 2026-02-30 and "December 8", long and short formats, December 2026 starts with one blank and has 31 days, February 2028 has 29 days, the weekday row starts on Monday (covers DN-001, DN-002, DN-005, DN-023, DC-004, DC-005, DC-006)

## 3. The DAO

- [x] 3.1 [feat] Add `DiaryEntriesDao` in `lib/db/daos/` with `watchMonth`, `watchDay`, `saveEntry` (insert, or update in place keeping `created_at`, in one transaction), `deleteEntry`, and an `ArgumentError` for a mood outside 0 to 5; register it in `AppDatabase` and regenerate; verify with the test in 3.2
- [x] 3.2 [test] Add `test/db/diary_entries_dao_test.dart` on the in-memory database: saving a day twice leaves one entry with the latest mood and text, the same day number in two months is kept as two entries, `created_at` is unchanged by an edit while `updated_at` moves, `watchMonth` returns only that month's days, and a deleted entry leaves no row and the day can be saved again (covers DN-021, DN-022, DN-024, DN-029)
