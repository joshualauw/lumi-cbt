# Tasks

Nothing is committed unless the user asks. Widget tests follow the same rules as T002. Comments follow `AGENTS.md`.

## 1. The sheet

- [x] 1.1 [feat] Change `_SavedSheet` to a full-width "Rescore now" `FilledButton` (pops true) and a "Not now" `TextButton` (pops false); after the sheet closes, go to Thoughts unless the result is true, otherwise open `showRescoreDialog` for the thought and on Save go to Thoughts and push the thought's detail, on Cancel go to Thoughts; verify `flutter analyze` passes
- [x] 1.2 [test] Update `test/features/exercises/screens/detective_sheet_test.dart`: the sheet appears and stays, it has both buttons, Not now and every dismissal open Thoughts, Rescore now closes the sheet before the dialog shows, cancelling the dialog opens Thoughts, saving opens the detail with the new rating first, and Back from it opens Thoughts; verify tests pass (covers DE-017, DE-018, DE-020, DE-029, DE-030, DE-031, DE-032, DE-033, DE-034)

## 2. Whole suite

- [x] 2.1 [test] Run the whole suite and the analyzer, including `test/app/detective_journey_test.dart`; fix anything the sheet change broke; verify `flutter test` and `flutter analyze` pass (covers DE-012, DE-014 still holding)

## Workflow follow-up

- At archive, hand the glossary change to `/domain-expert`: the Open question "Should Rescore keep history of all ratings (assumed yes)?" is answered yes. Not edited here.
