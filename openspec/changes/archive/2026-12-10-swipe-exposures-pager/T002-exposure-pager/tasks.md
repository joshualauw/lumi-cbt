# Tasks

## 1. The pager

- [x] 1.1 [feat] In `thought_exposures_section.dart` replace the capped `ListView` with the pager from the mockup: a horizontal `SingleChildScrollView` (`reverse: true`, `PageScrollPhysics`) holding an `IntrinsicHeight` row of viewport-wide cards laid out oldest at the left to newest at the right, opening on the newest, and delete `thoughtExposuresMaxHeight` and the `Scrollbar`; verify the section opens on the newest card and swiping right shows older ones
- [x] 1.2 [feat] Turn the row into the page card of the mockup (date, score pill and chevron on one line, note in full below, `Spacing.lg` padding), keep its tap opening the day through `showDiaryDay`, and add the "Exposure n of total" prefix, counted from the oldest, to its spoken label; verify the card is one button at least 48 high
- [x] 1.3 [feat] Add a `ScrollController` listener that turns the offset into the current dot index, place `WindowedDots` under the card, and make a dot tap animate to its page (jump when `MediaQuery.disableAnimations`); verify swiping moves the dots and tapping a dot moves the pager
- [x] 1.4 [test] Rewrite the section tests for the pager: the title with its count, card content and no empty note area, opens on the newest and swiping right shows older ones in order, only this thought's exposures, the empty message, a newly added exposure included, and the card spoken label with its position; verify the tests pass (covers EH-001, EH-002, EH-003, EH-004, EH-005, EH-006, EH-007, EH-008, EH-015, EH-016)
- [x] 1.5 [test] Pager behavior tests: a tap opens the Diary on that day (and an older one after swiping), no Edit or Delete and no belief rating, swiping stops at both ends, every page is as tall as the tallest card and the Exercises below start at the same place on every page, a long note is shown in full, one exposure has no dots and is as tall as its card, a vertical drag scrolls the page without changing the card, swiping moves the window, tapping a dot and a small dot shows that exposure, and the dots are not in the semantics tree; verify the tests pass (covers EH-009, EH-010, EH-011, EH-012, EH-013, EH-014, EH-017, EH-018, EH-019, EH-020, EH-021, EH-022, EH-023, EH-029, EH-031, EH-032)

## 2. Checks

- [x] 2.1 [test] Run the whole suite and `flutter analyze`; verify both pass and `grep -rn thoughtExposuresMaxHeight lib test` finds nothing
