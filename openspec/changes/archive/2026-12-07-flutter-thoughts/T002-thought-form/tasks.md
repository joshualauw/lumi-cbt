# Tasks

Scenario codes come from the existing `thought-capture` spec (no spec delta in this change). TC-001's list display is finished in T003.

## 1. Rating slider

- [x] 1.1 [feat] Add `RatingPicker` in `lib/features/thoughts/widgets/`: a Material `Slider` from 0 to 10 with 10 divisions, no number readout (the slider alone shows the rating), end labels "0 = not at all" and "10 = completely", and a "Belief rating" semantic label; verify `flutter analyze` passes
- [x] 1.2 [test] Add `test/features/thoughts/widgets/rating_picker_test.dart`: it starts at 5, reports only whole numbers from 0 to 10 when dragged to either end, and shows no number readout; verify tests pass (covers TC-006, TC-015)

## 2. Form

- [x] 2.1 [feat] Add `ThoughtForm` in `lib/features/thoughts/widgets/` with create mode (situation, anxious thought, rating, Save, Cancel) and edit mode (starts from the saved text, no rating); validate with the T001 rules on Save and show each error under its field; verify `flutter analyze` passes
- [x] 2.2 [test] Add `test/features/thoughts/widgets/thought_form_test.dart`: create mode submits text and the rating, an empty or spaces-only field shows its error and submits nothing, edit mode shows no slider and submits text only; verify tests pass (covers TC-002, TC-003, TC-005, TC-009, TC-010)

## 3. Screens and routes

- [x] 3.1 [feat] Add `NewThoughtScreen` and `EditThoughtScreen` in `lib/features/thoughts/screens/`: save through `ThoughtsDao`, then return to the Thoughts list (create) or the detail (edit); Cancel and system Back save nothing; edit of an unknown id leaves at once; verify `flutter analyze` passes
- [x] 3.2 [feat] Add top-level routes `/thoughts/new` and `/thoughts/:id/edit` (beside the shell, so the bottom bar is hidden) to `lib/app/router.dart`; verify `flutter analyze` passes and the routes resolve in the next task's tests
- [x] 3.3 [test] Add `test/features/thoughts/screens/capture_thought_test.dart`: filling both fields and saving stores the thought with the chosen rating, saving without touching the slider stores 5, leaving without saving stores nothing; verify tests pass (covers TC-001, TC-007, TC-015)
- [x] 3.4 [test] Add `test/features/thoughts/screens/edit_thought_test.dart`: saving new text keeps the same rating, clearing a field shows an error and keeps the old text, there is no slider, leaving without saving keeps the old text; verify tests pass (covers TC-008, TC-009, TC-010, TC-011)
