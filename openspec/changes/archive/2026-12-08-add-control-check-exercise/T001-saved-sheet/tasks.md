# Tasks

## 1. The checkmark

- [x] 1.1 [feat] Build `SavedCheckmark`: a circle that scales and fades in once, with a check drawn by a painter, finishing complete; at reduced motion it starts complete; verify it is complete after its duration and at once with reduced motion in a widget test
- [x] 1.2 [test] Cover the checkmark: animates once then stays, complete at once under reduced motion (covers ES-013, ES-014)

## 2. The shared sheet

- [x] 2.1 [feat] Build `SavedSheet` (plain surface, centered, small green checkmark at the top, Saved, a message, Rescore now, Not now) and `showExerciseSavedSheet` with the whole follow-up (sheet, rescore dialog, Thoughts, thought detail); verify Detective's sheet looks and works the same way through it
- [x] 2.2 [refactor] Make the Detective form call `showExerciseSavedSheet` with its message and delete the private `_SavedSheet`; verify `flutter analyze` is clean and Detective's tests pass
- [x] 2.3 [test] Move Detective's sheet tests to the shared sheet and its new codes, and add tests for the look, the message and usability while it animates (covers ES-001, ES-003, ES-004, ES-005, ES-006, ES-007, ES-008, ES-009, ES-010, ES-011, ES-012, ES-015)
