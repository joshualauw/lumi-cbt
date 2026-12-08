# Tasks

Nothing is committed unless the user asks. Widget tests follow `ARCHITECTURE.md`: a real in-memory database through `tester.runAsync`, fixed fake time instead of `pumpAndSettle` while a spinner can show, and unmount then pump before closing the database. Start from `test/helpers/thoughts_test_app.dart`; the picker is exercised through Detective's catalog entry, the only exercise today.

## 1. Catalog, done set and order

- [x] 1.1 [feat] Add `formRoute` (thought id to the form's path) to `ExerciseInfo` with Detective's value, and replace `detectiveDoneIdsProvider` with `exerciseDoneIdsProvider` (a family by exercise key); update `exercise_providers_test.dart` to the new provider; verify `flutter analyze` passes and the provider test passes
- [x] 1.2 [feat] Add `lib/features/exercises/logic/picker_order.dart` with `orderForPicker(thoughts, doneIds)`: thoughts not done first, then done, each group keeping the incoming newest-first order; verify `flutter analyze` passes
- [x] 1.3 [test] Add `test/features/exercises/logic/picker_order_test.dart`: not-done thoughts keep newest first, a newer done thought goes below an older not-done one, done thoughts keep newest first below every not-done one, an empty list and an all-done list work; verify tests pass (covers ET-004, ET-005, ET-006)

## 2. The shared screen

- [x] 2.1 [feat] Replace `DetectivePickScreen` with `ExercisePickScreen` in `lib/features/exercises/screens/exercise_pick_screen.dart`: it takes an `ExerciseInfo`, titles itself with the exercise name, orders the options with `orderForPicker`, marks done options with the word "Done" (also in their accessibility label), asks "Which thought do you want to work on?" and opens `exercise.formRoute(id)`; build the router's pick routes from the catalog and delete `detective_pick_screen.dart`; verify `flutter analyze` passes and `/exercises/detective/pick` still opens the picker
- [x] 2.2 [test] Replace `detective_pick_test.dart` with `exercise_pick_test.dart`: each option shows the situation and a shortened thought, a done thought shows the word Done and not the exercise's name, not-done thoughts are listed newest first, a newer done thought is listed below an older not-done one, done thoughts are newest first below the rest, a thought moves down once its exercise is saved, and choosing a thought opens that exercise's form (also twice in a row); verify tests pass (covers ET-001, ET-002, ET-003, ET-004, ET-005, ET-006, ET-007)
- [x] 2.3 [test] Update `detective_delete_test.dart` for the renamed mark and screen so the mark checks use "Done"; verify tests pass (covers DE-027 still holding)

## 3. Whole suite

- [x] 3.1 [test] Run the whole suite and the analyzer; fix anything the rename or the changed order broke; verify `flutter test` and `flutter analyze` pass (covers DE-021, DE-022, DE-023, DE-024, DE-025, DE-028 still holding)
