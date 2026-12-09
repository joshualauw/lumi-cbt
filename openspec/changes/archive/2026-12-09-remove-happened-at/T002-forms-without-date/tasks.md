# Tasks

## 1. Input and validation

- [x] 1.1 [feat] In `lib/features/thoughts/logic/thought_input.dart` remove `happenedAt` from `ThoughtInput` and its subclasses, `ThoughtField.happenedAt`, `happenedAtFutureMessage` and the future-time check, and drop the arguments the validators only needed for it; verify `flutter analyze` is clean
- [x] 1.2 [test] Update `test/features/thoughts/logic/thought_input_test.dart`: the remaining rules (situation, anxious thought, rating, priority) still apply and no date is read or checked; verify the tests pass (covers TC-001, TC-002, TC-003, TC-005)

## 2. Forms and screens

- [x] 2.1 [feat] Remove `_happenedAt` and `HappenedAtField` from `thought_form_body.dart`, stop passing `happenedAt` in `new_thought_screen.dart`, `edit_thought_screen.dart` and `exercise_pick_screen.dart`, and delete `happened_at_field.dart` and its test; verify `flutter analyze` is clean
- [x] 2.2 [feat] In `thoughts_dao.dart` drop the `happenedAt` parameter from `createThought` (writing `happenedAt: timestamp` itself while the column exists) and from `updateThoughtText`, which never changes the date; verify `flutter analyze` is clean
- [x] 2.3 [test] Update the form, capture, edit and picker tests (`thought_form_test.dart`, `capture_thought_test.dart`, `edit_thought_test.dart`, `exercise_pick_create_test.dart`) and `thoughts_dao_test.dart`: the capture form, the edit form and the picker's new-thought form show no date or time field, a thought saved at a given time has that date, editing text and priority leaves the date as it was, and a rescore leaves it too; remove the date-picker and future-time tests; verify the tests pass (covers TC-023, TC-024, TC-046, TC-047, TC-048, TC-049)
- [x] 2.4 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass

## Workflow follow-up

- Archive the change once all three tickets are done; GLOSSARY.md is updated at archive through `/domain-expert`, never by a task.
