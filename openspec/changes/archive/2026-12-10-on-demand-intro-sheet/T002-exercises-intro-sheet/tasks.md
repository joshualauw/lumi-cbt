# Tasks

## 1. Cards open the picker

- [x] 1.1 [refactor] In `exercise_catalog.dart` rename `introRoute` to `basePath` (the prefix of `pickRoute` and `formPath`, so every URL stays the same), make `ExercisesScreen` push `exercise.pickRoute`, and delete `ExerciseIntroScreen` and its route in `lib/app/router.dart`; verify `flutter analyze` is clean and tapping a card opens the picker
- [x] 1.2 [test] Replace `exercise_intro_test.dart` with card-tap tests: every card opens its own exercise's picker, with no saved thoughts the picker shows the form to write a thought, and back returns to the Exercises cards; update `detective_journey_test.dart` to drop the Start step; verify the tests pass (covers EL-003, EL-014, EL-019, EL-024, EL-028, EL-029)

## 2. The info icon on the exercise screens

- [x] 2.1 [feat] Add `ExerciseInfoButton(exercise)` in `lib/features/exercises/widgets/` (an `InfoIconButton` named "About" and the exercise's name that calls `showIntroSheet` with the catalog's name, icon, about, "You will write down" and its numbered `parts.labels`), and put it first in `actions` on `ExercisePickScreen` and on the Control check, Body feelings, Detective and Brace yourself forms, ahead of the Delete icon; build to the mockup's picker and form frames and verify the icon on each
- [x] 2.2 [test] Icon and sheet tests: the icon is on the picker (also in the new-thought mode and with no saved thoughts) and on all four forms, left of Delete when a record is saved, named About and the exercise's name, the sheet of each exercise lists exactly its part labels numbered in order and the Brace yourself one ends with What is most likely, I understand closes it without opening a form or choosing a thought, and text typed in a form is kept; verify the tests pass (covers IS-001, IS-002, IS-003, IS-006, IS-012, IS-013, IS-014, IS-015, IS-023, ED-005)
- [x] 2.3 [test] Check the lists: the Exercises list and the Supplements list show no info icon; verify the test passes (covers IS-007)
