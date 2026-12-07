# Tasks

Nothing is committed unless the user asks. Widget tests follow `ARCHITECTURE.md`: a real in-memory database through `tester.runAsync`, fixed fake time instead of `pumpAndSettle` while a spinner can show, and unmount then pump before closing the database. DA-002 and DA-007 need a menu and two delete entry points, so they are covered in T002.

## 1. Shared delete helper

- [x] 1.1 [feat] Add `lib/shared/delete_action.dart` with `deleteIcon`, `DeleteIconButton` (tooltip and `onPressed`, for `AppBar.actions`) and `confirmDelete` (title, message, Cancel and Delete, true only on Delete, a dismissed dialog counts as Cancel); verify `flutter analyze` passes
- [x] 1.2 [test] Add `test/shared/delete_action_test.dart`: a `DeleteIconButton` in an app bar sits at the top right with the trash icon and its tooltip, `confirmDelete` shows its title and message with Cancel and Delete before returning anything, Cancel and tapping outside return false, Delete returns true; verify tests pass (covers DA-001, DA-004, DA-005, DA-006)

## 2. Detective form uses the helper

- [x] 2.1 [refactor] In `DetectiveFormScreen` replace the inline dialog with `confirmDelete` and the `IconButton` with `DeleteIconButton`, keeping the "Delete Detective" tooltip, the wording, the `_saving` guard and the leave-to-picker behavior; verify `flutter analyze` passes and `test/features/exercises/screens/detective_delete_test.dart` still passes unchanged
- [x] 2.2 [test] Extend `detective_delete_test.dart`: the trash icon is at the top right of the form's app bar and is the shared `deleteIcon`, and it is absent for a thought with no Detective; verify tests pass (covers DA-001, DA-003)

## 3. Whole suite

- [x] 3.1 [test] Run the whole suite and the analyzer; fix anything the refactor broke; verify `flutter test` and `flutter analyze` pass (covers DE-021, DE-022, DE-023, DE-024, DE-025 still holding)
