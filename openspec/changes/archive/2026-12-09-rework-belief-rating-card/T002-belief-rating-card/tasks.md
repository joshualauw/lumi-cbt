# Tasks

## 1. The card

- [x] 1.1 [refactor] Replace the circle card with the gauge card: add `BeliefGauge` and its painter (track plus an arc of rating out of 10 from the top, clockwise, rounded ends, colored by band, the number centered in dark text, 72dp), then rebuild `BeliefRatingCard` as the plain outlined card with the gauge, the title "Belief rating" and the line "How strongly you believe it now" in the header, and below it an outlined white View history button with a history icon and a filled Rescore button, equal width, stacking at large text; read as "Belief rating N out of 10"; verify `flutter analyze` is clean
- [x] 1.2 [test] Rework the gauge and card tests: the arc fills half for 5, the whole ring for 10 and nothing for 0, it starts at the top and runs clockwise, the arc color per band (0 and 3, 4 and 6, 7 and 10), the track color, the number in dark text, no "/10" and no head icon, the title and line, spoken label, View history white with a thin border and a history icon, Rescore filled, both at least 48dp tall and of equal width side by side, stacked at a large text scale with no overflow at 2x text on 320dp, the callbacks (covers TD-016, TD-017, TD-018, TD-020, TD-021, TD-022, TD-023, TD-025, TD-035, TD-036, TD-037, TD-038)

## 2. The detail page

- [x] 2.1 [refactor] Replace the title row, the ratings list and the ratings watch in `ThoughtDetailScreen` with `BeliefRatingCard`, wire View history to `showRatingHistorySheet` and Rescore to `showRescoreDialog`, and delete `RatingHistoryCard` and its file; verify `flutter analyze` is clean
- [x] 2.2 [test] Update the detail tests to the gauge card: the ring holds the latest rating, no list of ratings, View history opens the history sheet, Rescore opens the dialog and saving keeps the detail open with the ring showing the new rating and its new arc color, back and missing-thought behavior unchanged, priority still hidden (covers TD-001, TD-005, TD-006, TD-015, TD-017, TD-019, TD-024, TD-026, TD-034)
- [x] 2.3 [test] Remove or rewrite every remaining test that counts `RatingHistoryCard`, finds the "Belief ratings" title or checks Rescore sits on that row; verify `flutter test` passes, including the saved sheet test that finds Rescore on the detail
