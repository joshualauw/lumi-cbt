# Tasks

## 1. View History Opens Summary

- [x] 1.1 [feat] In `lib/features/thoughts/screens/thought_detail_screen.dart` make View history call `showThoughtInSummary(ref, thought.id)` and `context.go('/summary')`, and drop the sheet import (mockup: f7) — verify `flutter analyze` passes
- [x] 1.2 [feat] Delete `lib/features/thoughts/widgets/rating_history_sheet.dart` and its widget test `test/features/thoughts/widgets/rating_history_sheet_test.dart` — verify `flutter analyze` passes and no file imports the sheet
- [x] 1.3 [test] Update `test/features/thoughts/screens/thought_detail_test.dart`: remove the timeline tests and add tests that View history lands on Summary with Thoughts selected, this thought chosen and the current month shown (also after Summary was left on Mood in another month), no sheet opens, Summary is marked selected in the bottom bar, and a rescored thought shows the new rating in today's heatmap cell — verify `flutter test test/features/thoughts/ test/features/summary/ test/app/` passes (covers TD-001, TD-005, TD-006, TD-019, TD-084, TD-085, TD-086, TD-087, TD-088)

## Workflow follow-up

- Delete the throwaway `test/mockups/add-thought-summary_mockup.dart`, keeping `mockup.html` and `frames/*.png`.
- Run `flutter analyze` and the full `flutter test` suite before archiving.
- Run `/opsx-archive` once all tasks are complete. After archive, hand the proposed `GLOSSARY.md` changes (Summary feature and term, Rescore term) to `/domain-expert`.
