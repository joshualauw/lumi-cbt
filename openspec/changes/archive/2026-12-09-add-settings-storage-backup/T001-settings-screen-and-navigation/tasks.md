# Tasks

## 1. Settings screen

- [x] 1.1 [feat] Create `lib/features/settings/widgets/storage_action_tile.dart`: a plain list tile (no card) of at least 48 high with a normal-size icon on the left centered against the tile, a bold title and a smaller muted description, an optional destructive style using the error colour, disabled when `onTap` is null, spoken as `<title>, <description>`, matching the mockup frame "Storage section at natural size"; verify `flutter analyze` is clean
- [x] 1.2 [feat] Create `storage_section.dart`: a small primary-coloured Storage label and three plain tiles, Export data (`Icons.output`), Import data (`Icons.input`) and Delete everything (`Icons.delete_forever_outlined`), with no card or dividers (all disabled for now), and the line that backup files are not encrypted; verify `flutter analyze` is clean
- [x] 1.3 [feat] Create `lib/features/settings/screens/settings_screen.dart`: a Scaffold titled Settings with no app-bar actions showing the Storage section first, matching the mockup frame "Settings screen"; verify `flutter analyze` is clean
- [x] 1.4 [test] Add widget tests under `test/features/settings/`: the title Settings, Storage first, the three plain tiles in order with their descriptions and icons, the privacy line, Delete everything in the error colour with a different icon, each action a single button of at least 48 high, the bold title and smaller muted description, the spoken label of Import data, and no trash icon in the app bar; verify the tests pass (covers SE-001, SE-002, SE-003, SE-004, SE-005, SE-006, SE-007, SE-008, SE-009, SE-012, DA-008)

## 2. Navigation

- [x] 2.1 [feat] In `lib/app/router.dart` add a third branch for `/settings` and in `lib/app/app_shell.dart` a third destination Settings; the app still opens on Thoughts; verify the tests in 2.2 pass
- [x] 2.2 [test] Update `test/app/app_shell_test.dart`: the bar lists Thoughts, Exercises and Settings, tapping Settings shows the Settings screen with Settings selected, tapping Thoughts returns, the bar stays visible, the app still opens on Thoughts; verify the tests pass (covers AN-001, AN-002, AN-003, AN-004, AN-005, AN-007, AN-008)
- [x] 2.3 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass

## Workflow follow-up

- At archive, edit the Purpose in `openspec/specs/app-navigation/spec.md` by hand: it still says two top-level areas.
- Archive the change once all four tickets are done; GLOSSARY.md and ARCHITECTURE.md are updated at archive through `/domain-expert` and `/architect`, never by a task.
