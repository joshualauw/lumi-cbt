# Tasks

## 1. The sheet

- [x] 1.1 [feat] Change `SavedSheet` to a prominent Go to thought button and an Explore other exercises text button (no Rescore now, no Not now), and `showExerciseSavedSheet` to go to Thoughts then push the thought's detail for Go to thought, and to open `/exercises` for the second button and every dismissal; remove the rescore dialog import and follow-up; verify `flutter analyze` is clean and the three exercises still compile
- [x] 1.2 [refactor] Update the Purpose paragraph in `openspec/specs/exercise-saved-sheet/spec.md` so it no longer says the sheet invites a rescore or sends the user back to Thoughts; verify `openspec validate --specs --strict` passes

## 2. Tests

- [x] 2.1 [test] Rewrite the saved sheet tests for the new sheet: appears after Detective and Control check, stays, look, content with the two buttons and no Rescore, message per exercise, Go to thought opens the detail and Back from it lands on Thoughts, Explore other exercises opens the Exercises list, each dismissal (tap outside, swipe down, back) opens the Exercises list, no Rescore on the sheet while the opened detail still has its Rescore button, both buttons work while the checkmark animates (covers ES-001, ES-002, ES-003, ES-004, ES-006, ES-017, ES-019, ES-020, ES-021, ES-022, ES-023, ES-024)
- [x] 2.2 [test] Update the Detective journey test and the sheet tests in the Control check and Body feelings form tests to the new buttons and destinations (covers ES-002, ES-016, ES-021, ES-022)
