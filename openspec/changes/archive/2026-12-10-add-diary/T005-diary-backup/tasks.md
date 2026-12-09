# Tasks

## 1. Snapshot and codec

- [x] 1.1 [feat] Add `diaryEntries` (default empty) to `DatabaseSnapshot` and read, insert and clear it in `BackupDao.readAll`, `replaceAll` and `deleteAll`, all inside the existing transactions; verify with the test in 1.3
- [x] 1.2 [feat] In `backup_codec.dart` encode a `diaryEntries` list of `{id, day, mood, text, createdAt, updatedAt}` (the codec maps `text` to the `body` column) and decode it as an optional list with the checks: id, day and mood present with the right types, `day` a real date by `parseDayKey`, `mood` a whole number from 0 to 5, ids unique, days unique, other fields ignored, text defaulting to empty; every failure throws the "damaged" problem; verify with the test in 1.3
- [x] 1.3 [test] Extend the backup DAO and codec tests: the file carries the five lists, an entry round trips through encode and decode, an older backup without the list imports with an empty Diary, an entry with no text imports with empty text, mood 6 and -1, the days 2026-02-30 and "December 8", a day used twice, a missing id and a mood written as text each throw "damaged" and change nothing, and an extra field is ignored (covers DB-007, DB-035, DB-036, DB-037, DB-038, DB-039, DB-040, DB-041)

## 2. Delete everything and Settings text

- [x] 2.1 [feat] Change the Delete everything modal message in `settings_screen.dart` to "All thoughts, ratings, exercises, supplements and diary entries will be deleted. This cannot be undone." and the tile description in `storage_section.dart` to "Delete all thoughts, ratings, exercises, supplements and diary entries", matching mockup frames "T005 - DV-001, DV-002" and "T005 - SE-004"; update the existing tests that assert the old wording; verify with the test in 2.2
- [x] 2.2 [test] Widget-test Delete everything with diary entries stored: the modal names diary entries and nothing is deleted before Delete, Delete empties the Diary so no day shows a mood and the panel shows the empty message (mockup frame "T005 - DV-012"), a failed delete keeps the entries and shows "Could not delete everything", and the Settings tile reads the new description (covers DV-001, DV-002, DV-008, DV-012, SE-004)

## 3. Round trip

- [x] 3.1 [test] Widget-test through Settings with the fake backup file service: with 8 December (Good, text) and 9 December (Bad, no text) stored, Export, Delete everything and Import give back both days with the same mood and text and Diary shows them; Import over a Diary that holds a different day shows the file's day and not the old one; a failing import keeps the old entries and shows "Could not import the backup" (covers DB-009, DB-024, DB-033, DB-034)

## 4. Wrap-up

- [x] 4.1 [test] Run `dart format`, `flutter analyze` and the full `flutter test`; verify no warnings and all tests pass (covers none: whole-suite check)
