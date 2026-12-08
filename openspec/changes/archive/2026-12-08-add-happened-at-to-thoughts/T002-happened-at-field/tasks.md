# Tasks

Nothing is committed unless the user asks. Widget tests follow `ARCHITECTURE.md`: a real in-memory database through `tester.runAsync`, fixed fake time, unmount then pump before closing; start from `test/helpers/thoughts_test_app.dart`. Pickers are driven by tapping a day and the OK buttons through one shared test helper.

## 1. Input rules

- [x] 1.1 [feat] Add `happenedAt` to `ThoughtText` (so `NewThoughtInput` carries it), a `ThoughtField.happenedAt` and its message constant, and make `validateThoughtText` and `validateNewThought` take `happenedAt` and an optional `now`, failing on that field when it is later than `now`; verify `flutter analyze` passes for `lib/features/thoughts/logic`
- [x] 1.2 [test] Update `test/features/thoughts/logic/thought_input_test.dart`: a past moment and the current moment pass, a later moment fails with its message on the happened-at field only, the moment is kept unchanged in the result, and every existing text and rating rule still holds; verify tests pass (covers TC-027)

## 2. The field

- [x] 2.1 [feat] Add `HappenedAtField` in `lib/features/thoughts/widgets/happened_at_field.dart`: a tappable field labelled "When it happened" showing `formatThoughtDate(value)` and an error text, opening the Material date picker (from 1 January 2000 to today) and then the time picker, keeping the old value when either is cancelled, with a touch target of at least 48dp; verify `flutter analyze` passes
- [x] 2.2 [test] Add `test/features/thoughts/widgets/happened_at_field_test.dart`: it shows the formatted value, picking a date and a time reports the new value, cancelling the date picker or the time picker keeps the value, the error text shows under it, and its height is at least 48dp; verify tests pass (covers TC-026, TC-032)

## 3. In the forms

- [x] 3.1 [feat] In `ThoughtFormBody` add the field between the anxious thought and the rating, start create mode at the current moment and edit mode at `initial.happenedAt`, pass it to the validators and the callbacks, and take an optional `now` function; in `NewThoughtScreen`, the picker's create handler and `EditThoughtScreen` pass `happenedAt` through to `createThought` and `updateThoughtText`; verify `flutter analyze` passes
- [x] 3.2 [test] Update `thought_form_test.dart`, `capture_thought_test.dart`, `edit_thought_test.dart` and `exercise_pick_create_test.dart`: capture and the picker's form start at the fixed current moment, an earlier date and time is saved with the thought and its rating history is unchanged, a later moment shows the error on the field and saves nothing, the edit form shows the saved value, changing it updates the list and leaves the text, the rating and its history alone, and the edit form still has no slider; verify tests pass (covers TC-025, TC-026, TC-027, TC-028, TC-029, TC-030, TC-031)

## 4. The card and the order

- [x] 4.1 [feat] In `ThoughtRow` show `formatThoughtDate(thought.happenedAt)` on the existing line and in its accessibility label, so `createdAt` is no longer shown anywhere; verify `flutter analyze` passes
- [x] 4.2 [test] Update `thoughts_list_test.dart` and `exercise_pick_test.dart`: the row shows the date and time it happened and not the save time, a thought that happened earlier but was saved later is listed below, and the picker keeps newest-first by when it happened within the not-done and done groups; verify tests pass (covers TL-001, TL-002, TL-022, TL-023, ET-004, ET-006, ET-016)

## 5. Whole suite

- [x] 5.1 [test] Run the whole suite and the analyzer, including `test/app/detective_journey_test.dart`; fix anything the new field broke; verify `flutter test` and `flutter analyze` pass (covers TC-008, TC-009, TC-010, TC-011, TC-018, TC-019 still holding)

## Workflow follow-up

- At archive, hand the glossary change to `/domain-expert`: a Thought gains "when it happened" (for example the term "Happened at"), distinct from when it was captured. It is not edited here.
