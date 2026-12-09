# Tasks

## 1. Wording and checks

- [x] 1.1 [feat] Change the Delete everything tile description in `storage_section.dart` and the confirmation message in `settings_screen.dart` to the text in the design, matching the mockup frames "Delete everything modal" and "Settings"; verify `flutter analyze` is clean
- [x] 1.2 [test] Update `test/features/settings/screens/` (`settings_screen_test.dart`, `delete_everything_test.dart`): the tile and the modal say supplements, and Delete everything empties seeded coping methods and Things I like lines; verify the tests pass (covers SE-004, DV-002, DV-010, DV-011)
- [x] 1.3 [test] Add a backup test (codec or import) with Things I like lines and coping methods: an export, a wipe and an import give back the lines in order and the methods; verify the test passes (covers DB-009, DB-032)
- [x] 1.4 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass and run `flutter build apk --debug`; verify it builds

## Workflow follow-up

- Archive the change once all four tickets are done; at archive `/domain-expert` updates GLOSSARY.md (the starter supplement becomes Things I like about myself and built, and the Backup and Delete everything terms say supplement), never by a task.
