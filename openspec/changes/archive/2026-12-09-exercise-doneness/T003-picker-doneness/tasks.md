# Tasks

## 1. Data and provider

- [x] 1.1 [feat] In `lib/db/daos/exercise_records_dao.dart` replace `watchDoneThoughtIds` with `watchAnswersByThought(exercise)` returning `Stream<Map<int, String>>` of thought id to answers text; verify `dart run build_runner build` leaves no diff to the committed `*.g.dart` and `flutter analyze` is clean
- [x] 1.2 [test] Update `test/db/exercise_records_dao_test.dart`: only thoughts with a record appear, answers text is returned as saved, the stream updates after a save and after a delete; verify the tests pass (covers ED-011, ED-028)
- [x] 1.3 [feat] Add `exerciseByKey(String key)` to `exercise_catalog.dart`, returning the catalog's `ExerciseInfo` or null; verify `flutter analyze` is clean
- [x] 1.4 [feat] In `exercise_providers.dart` replace `exerciseDoneIdsProvider` with `exerciseDonenessProvider`, a `StreamProvider.family<Map<int, Doneness>, String>` that evaluates each saved answers text with the exercise's parts, returns an empty map for an unknown key and leaves thoughts without a record out of the map; verify `flutter analyze` is clean
- [x] 1.5 [test] Update `test/features/exercises/providers/exercise_providers_test.dart`: a saved record gives the right `Doneness`, no record gives no entry, saving another part raises the count by one, emptying a part lowers it by one, deleting the record removes the entry; verify the tests pass (covers ED-011, ED-026, ED-027, ED-028)

## 2. Order

- [x] 2.1 [feat] Change `orderForPicker` in `picker_order.dart` to take `Map<int, Doneness>`: thoughts with no record or an incomplete doneness first, complete ones after, each group keeping the incoming newest-first order, matching the mockup frame "Open dropdown" order; verify the tests in 2.2 pass
- [x] 2.2 [test] Update `test/features/exercises/logic/picker_order_test.dart`: newest first among not fully done, fully done below a newer thought, fully done newest first, a thought that becomes complete moves down, order follows when it happened, partly done above fully done whichever is newer; verify the tests pass (covers ET-004, ET-005, ET-006, ET-007, ET-016, ET-022)

## 3. Picker option

- [x] 3.1 [feat] In `exercise_pick_screen.dart` read `exerciseDonenessProvider` and render under a thought with a record an icon (`Icons.check_circle` when complete, `Icons.check_circle_outline` otherwise, size 16) and the text `m/n done`, matching the mockup frames "Partly done", "Fully done" and "Saved with nothing filled in"; show no label and no icon for a thought with no record, as in the "No record" frame; remove the `doneMark` constant; verify the tests in 3.3 pass
- [x] 3.2 [feat] Set the option's screen-reader label to end with `${done} of ${total} done` and never include a part name; verify the semantics assertion in 3.3 passes
- [x] 3.3 [test] Update `test/features/exercises/screens/exercise_pick_test.dart`: option content, the label with its icon for partly done, fully done and an empty record, no label without a record, no part name anywhere in the option, choosing a thought opens the form, and one case per exercise showing its `m/n done` after save and none after delete; verify the tests pass (covers ET-001, ET-002, ET-003, ET-017, ET-018, ET-019, ET-020, ET-021, ED-031, CC-018, BF-028, PA-022, DE-027)
- [x] 3.4 [test] Update `test/features/exercises/screens/exercise_pick_create_test.dart` so a thought created in the picker and left without saving is listed with no doneness label; verify the test passes (covers ET-013)

## 4. Integration

- [x] 4.1 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass and that the unchanged picker scenarios (ET-008, ET-009, ET-010, ET-011, ET-012, ET-014, ET-015) still pass (covers ET-008, ET-009, ET-010, ET-011, ET-012, ET-014, ET-015)

## Workflow follow-up

- Archive the change once all three tickets are done; the archive step hands GLOSSARY.md (new term "Doneness", "(required)" notes in the starter-exercise table) to `/domain-expert`.
