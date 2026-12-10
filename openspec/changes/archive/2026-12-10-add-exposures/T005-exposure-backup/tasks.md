# Tasks

## 1. Snapshot and codec

- [x] 1.1 [feat] Add `exposures` (default empty) to `DatabaseSnapshot` and read, insert (after the thoughts) and clear (before the thoughts) it in `BackupDao.readAll`, `replaceAll` and `deleteAll`, all inside the existing transactions; verify with the test in 1.3
- [x] 1.2 [feat] In `backup_codec.dart` encode an `exposures` list of `{id, thoughtId, day, score, note, createdAt, updatedAt}` and decode it as an optional list with the checks: id, thoughtId, day and score present with the right types, `day` a real date by `parseDayKey`, `score` a whole number from 0 to 10, `thoughtId` among the file's thoughts, ids unique, `(thoughtId, day)` unique, other fields ignored, note defaulting to empty; every failure throws the "damaged" problem; verify with the test in 1.3
- [x] 1.3 [test] Extend the backup DAO and codec tests: the file carries the six lists, exposures round trip through encode and decode with their thought, day, score, note and times, an older backup without the list imports with none, an exposure with no note imports with empty text, score 11 and -1, an unknown thought id, the days 2026-02-30 and "December 8", a repeated id, a repeated thought and day, a missing id and a score written as text each throw "damaged" and change nothing, and an extra field is ignored (covers DB-007, DB-042, DB-044, DB-045, DB-046, DB-047, DB-048, DB-049, DB-050, DB-051)

## 2. Delete everything and Settings text

- [x] 2.1 [feat] Change the Delete everything modal message in `settings_screen.dart` to "All thoughts, ratings, exercises, supplements, diary entries and exposures will be deleted. This cannot be undone." and the tile description in `storage_section.dart` to "Delete all thoughts, ratings, exercises, supplements, diary entries and exposures", matching mockup frames "T005 - DV-001, DV-002" and "T005 - SE-004"; update the existing tests that assert the old wording; verify with the test in 2.2
- [x] 2.2 [test] Widget-test Delete everything with exposures stored: the modal names exposures and nothing is deleted before Delete, Delete empties them so every day's Exposures card says "No exposures this day." (mockup frame "T005 - DV-013"), a failed delete keeps them and shows "Could not delete everything", and the Settings tile reads the new description (covers DV-001, DV-002, DV-008, DV-013, SE-004)

## 3. Round trip

- [x] 3.1 [test] Widget-test through Settings with the fake backup file service: with an exposure on 8 December (score 9, note) and one on 5 December (score 4, no note) stored, Export, Delete everything and Import give both back on the same thought, day, score and note, and the Diary card and the thought detail section show them; Import over different exposures shows the file's and not the old ones; a failing import keeps the old exposures and shows "Could not import the backup" (covers DB-009, DB-024, DB-042, DB-043)

## 4. Wrap-up

- [x] 4.1 [test] Run `dart format`, `flutter analyze` and the full `flutter test`; verify no warnings and all tests pass (covers none: whole-suite check)
