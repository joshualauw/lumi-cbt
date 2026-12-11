# Tasks

## 1. Belief Bands, Colors, and Mockup Template Tokens

- [x] 1.1 [feat] Update `beliefBandOf` (`<= 4` low, `<= 7` medium, `>= 8` high) and add `BeliefBand.label` (`Comfortable`, `Manageable`, `Unapproachable`) in `lib/features/thoughts/logic/belief_band.dart`; verify `flutter analyze` passes
- [x] 1.2 [feat] Update `lib/theme/belief_colors.dart` to muted green (`#669858`), muted yellow/ochre (`#99843B`), and muted red (`#B5544B`), and sync `--m-belief-low`, `--m-belief-medium`, `--m-belief-high` in `openspec/schemas/lumi/templates/mockup.html`; verify `test/theme/` passes
- [x] 1.3 [test] Update `test/theme/belief_colors_test.dart` for the green/yellow/red hue ranges and verify all `test/theme/` guard tests pass (covers TD-020, TD-021, TD-022, TD-023)

## 2. Belief Rating Card and 1–10 Rating Picker

- [x] 2.1 [feat] Update `BeliefRatingCard` (`lib/features/thoughts/widgets/belief_rating_card.dart`) to show the band name (`Comfortable`, `Manageable`, `Unapproachable`) beside `"Belief rating"` in the gauge color (removing `"How strongly you believe it now"`) and update its semantic label; verify `flutter analyze` passes
- [x] 2.2 [feat] Parameterize `RatingPicker` (`lib/features/thoughts/widgets/rating_picker.dart`) with `minValue` (default `0`) and `showBeliefBand` (default `false`) so Capture (`ThoughtForm`) and `RescoreDialog` use `1–10` (`1 = comfortable`, `10 = unapproachable`) with `<N> · <Band>` colored above `"Last rating: N"` while `ExposureDialog` stays `0–10`; verify `flutter analyze` passes
- [x] 2.3 [test] Update and extend unit/widget tests in `test/features/thoughts/` covering `1–4` / `5–7` / `8–10` bands, colored band label beside `"Belief rating"`, `1–10` Capture and Rescore sliders, live band readout above `"Last rating: N"`, and legacy `0` handling; verify `flutter test` passes (covers TD-016, TD-017, TD-018, TD-020, TD-021, TD-022, TD-023, TD-024, TD-035, TC-006, RE-001, RE-002, RE-003)
- [x] 2.4 [feat] Restore `"How strongly you believe it now"` below `"Belief rating"` + colored band label in `BeliefRatingCard` (`lib/features/thoughts/widgets/belief_rating_card.dart`); verify `flutter analyze` passes
- [x] 2.5 [feat] Add full-size (`60dp`) `BeliefGauge` in its own left column on `ThoughtRow` (`lib/features/thoughts/widgets/thought_row.dart`) and include `"Belief rating N out of 10, <band>"` in the card's spoken label; verify `flutter analyze` passes
- [x] 2.6 [test] Update `belief_rating_card_test.dart`, `thought_row_test.dart`, and `thoughts_screen_test.dart` for the restored subtitle and Thoughts list left-column gauge (including live update on rescore and spoken label); verify `flutter test` passes (covers TD-016, TL-025, TL-056, TL-057, TL-058, TL-059, TL-060)

## 3. Verification

- [x] 3.1 [test] Run `flutter analyze` and full `flutter test` (including `test/theme/` and `test/features/exposures/`) and verify zero issues and all tests pass (covers TD-016, TC-006, RE-001, TL-025, TL-056)
