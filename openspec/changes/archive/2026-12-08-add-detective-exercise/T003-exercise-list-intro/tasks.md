# Tasks

Nothing is committed unless the user asks. Widget tests follow the same rules as T002 (real in-memory database through `tester.runAsync`, fixed fake time, unmount then pump before closing).

## 1. Cards

- [x] 1.1 [feat] Add `ExerciseInfo` and the one-entry catalog in `lib/features/exercises/widgets/exercise_catalog.dart`, and `ExerciseCard` in `lib/features/exercises/widgets/exercise_card.dart` (outlined card, tonal icon circle, name, one-line description, chevron, 48dp minimum, semantics label); verify `flutter analyze` passes
- [x] 1.2 [feat] Rewrite `ExercisesScreen` as a list of catalog cards that push the intro route; verify `flutter analyze` passes and the Exercises tab shows the Detective card
- [x] 1.3 [test] Replace `test/features/exercises/screens/exercises_screen_test.dart`: the Exercises area shows a Detective card with a magnifying-glass icon, its name and a description, shows no usage count, and tapping the card opens the intro; verify tests pass (covers EL-001, EL-002, EL-003)
- [x] 1.4 [feat] Wrap `ExercisesScreen` in a `Scaffold` with an `AppBar` titled "Exercises", like `ThoughtsScreen`, so the cards start below the status bar; verify `flutter analyze` passes and the Exercises tab shows the title with the cards under it
- [x] 1.5 [test] Add a title-bar check to `exercises_screen_test.dart` (the title is above the first card), and scope the bottom-bar tap in `test/app/detective_journey_test.dart` to the `NavigationBar` because the title adds a second "Exercises" text; verify `flutter test` passes (covers EL-010)

## 2. Intro page

- [x] 2.1 [feat] Add `ExerciseIntroScreen` in `lib/features/exercises/screens/` (what the exercise is, its three parts, Start to `/exercises/detective/pick`, and with no thoughts the message plus a "Capture a thought" button to `/thoughts/new` instead of Start, shown only once thoughts have loaded) and add `/exercises/detective` to the router; verify `flutter analyze` passes
- [x] 2.2 [test] Add `test/features/exercises/screens/exercise_intro_test.dart`: with a saved thought the intro names the three parts and shows Start, Start opens the picker, leaving returns to the cards, with no thoughts the message and capture button show and Start does not, the button opens the capture form, and after saving a thought and opening the intro again Start is shown; verify tests pass (covers EL-004, EL-005, EL-006, EL-007, EL-008, EL-009)

## 3. Navigation spec and full path

- [x] 3.1 [test] Run `test/app/app_shell_test.dart` against the new `ExercisesScreen` (it finds the screen by type and needs no database); fix anything that still assumes the placeholder text; verify `flutter test test/app` passes (covers AN-002, AN-004)
- [x] 3.2 [test] Add one end-to-end widget test across the real router: Exercises, Detective card, Start, choose a thought, write a statement, Save, dismiss the sheet, land on Thoughts; verify it passes along with `flutter test` and `flutter analyze` (covers EL-003, EL-005, DE-004, DE-017, DE-020)

## Workflow follow-up

- Archive the change once every ticket's design is `status: done` and all tasks are checked; the AN-008 removal syncs to the main `app-navigation` spec at that point.
