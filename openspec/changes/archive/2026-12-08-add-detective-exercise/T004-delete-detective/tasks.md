# Tasks

Nothing is committed unless the user asks. Widget tests follow the same rules as T002 (real in-memory database through `tester.runAsync`, fixed fake time, unmount then pump before closing); start from `test/helpers/thoughts_test_app.dart`.

## 1. Data

- [x] 1.1 [feat] Add `deleteRecord(thoughtId, exercise)` to `ExerciseRecordsDao` in `lib/db/daos/exercise_records_dao.dart` (removes only that pair); verify code generation and `flutter analyze` pass
- [x] 1.2 [test] Extend `test/db/exercise_records_dao_test.dart`: deleting removes that thought's record for that exercise, leaves another thought's record and the same thought's other exercise record, leaves the thought and its belief ratings, and `watchRecord` is null afterwards; verify `flutter test test/db` passes (covers DE-026, DE-028)

## 2. Delete on the form

- [x] 2.1 [feat] In `DetectiveFormScreen` add a "Delete Detective" app-bar action shown only when the thought has a saved Detective, a confirmation dialog (Cancel and Delete) and, on confirm, `deleteRecord` then `popOrGo(context, '/exercises/detective/pick')`; verify `flutter analyze` passes
- [x] 2.2 [test] Add `test/features/exercises/screens/detective_delete_test.dart`: the action is shown for a thought with a Detective and not for one without, tapping it shows the confirmation and deletes nothing yet, confirming deletes the record and closes the form, cancelling keeps the record and the typed text, the picker no longer marks the thought as done afterwards, and opening the form again shows it empty; verify tests pass (covers DE-021, DE-022, DE-023, DE-024, DE-025, DE-027, DE-028)

## 3. Whole change

- [x] 3.1 [test] Run the whole suite and the analyzer; fix anything the new action broke in the existing form, sheet and journey tests; verify `flutter test` and `flutter analyze` pass (covers DE-012 to DE-020 still holding)
