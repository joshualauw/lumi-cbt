# Tasks

## 1. Theme Tokens and Shared Pieces

- [x] 1.1 [feat] Update `lib/theme/summary_colors.dart` with softer, lighter Thoughts-summary colors (`summaryBeliefLowColor`, `summaryBeliefMediumColor`, `summaryBeliefHighColor`, and softened `summaryExposureVeryRoughColor` to `summaryExposureGreatColor`), plus `summaryHeatmapCellFill(Color bucketColor, Color surface)`, and update `test/theme/fixed_colors_contrast_test.dart` — verify `flutter test test/theme/` passes
- [x] 1.2 [refactor] Extract the metric chip from `mood_trend_card.dart` into `lib/features/summary/widgets/metric_chip.dart`, extract the Mood empty-state layout into `lib/features/summary/widgets/summary_empty_state.dart` (icon, title, text, optional tonal button), and add an optional `color` to `MetricBarRowData` that overrides the bar color in `MetricBreakdownCard` — verify the existing Mood tests in `test/features/summary/` still pass unchanged

## 2. Thoughts Summary Widgets

- [x] 2.1 [feat] Rebuild `lib/features/summary/widgets/thought_chooser.dart` as a Material `DropdownButtonFormField<int>` (`OutlineInputBorder`, `labelText: 'Thought'`) matching `ExposureFormScreen`'s thought picker, showing `situation` + `anxiousThought` in menu items and no Priority label (mockup: f1, f3) — verify `flutter analyze` passes
- [x] 2.2 [test] Update `test/features/summary/widgets/thought_chooser_test.dart` for the Priority order, choosing an item closing the dropdown menu and updating the chosen thought, no Priority label and the touch target — verify `flutter test test/features/summary/widgets/thought_chooser_test.dart` passes (covers TS-003, TS-004, TS-005, TS-007, TS-008, TS-010)
- [x] 2.3 [feat] Update `lib/features/summary/widgets/thought_heatmap_card.dart` to use `summaryBelief*` / softened `summaryExposure*` tokens with soft tinted cell fills (`summaryHeatmapCellFill`) and `onSurface` / `summaryCellTextColorFor` numbers (mockup: f1, f2, f6) — verify `flutter analyze` passes
- [x] 2.4 [test] Update `test/features/summary/widgets/thought_heatmap_card_test.dart` for the tinted cell fills and readable >= 4.5:1 contrast in Light and Dark — verify `flutter test test/features/summary/widgets/thought_heatmap_card_test.dart` passes (covers TS-011, TS-012, TS-013, TS-014, TS-015, TS-016, TS-017, TS-018, TS-020, TS-021, TS-024, TS-025, TS-026, TS-028, TS-029, TS-039, TS-040, TS-046, TS-047)
- [x] 2.5 [feat] Update `lib/features/summary/widgets/thought_breakdown_cards.dart` to use the adjusted `summaryBelief*` and `summaryExposure*` bar colors matching the heatmap (mockup: f1, f2, f6) — verify `flutter analyze` passes
- [x] 2.6 [test] Update `test/features/summary/widgets/thought_breakdown_cards_test.dart` for the adjusted bar colors matching the heatmap — verify `flutter test test/features/summary/widgets/thought_breakdown_cards_test.dart` passes (covers TS-030, TS-031, TS-032, TS-033, TS-034, TS-035, TS-036)

## 3. Summary Screen Integration

- [x] 3.1 [feat] Update `lib/features/summary/screens/summary_screen.dart`: Mood and Thoughts type chips that switch the body, the shared Month chooser above both, and a `ThoughtsSummaryBody` with chooser, heatmap and cards, the empty month state with the Go to latest activity button, and the no-thoughts state (mockup: f1, f4, f5) — verify `flutter analyze` passes
- [x] 3.2 [feat] Update the About Summary lines in `summary_screen.dart` to mention Thoughts — verify `flutter analyze` passes
- [x] 3.3 [test] Update `test/features/summary/screens/summary_screen_test.dart` for the type selector, switching types, the month kept across types, the Thoughts body content, month reload, the empty month state and its button, the no-thoughts state, live updates and the About Summary sheet — verify `flutter test test/features/summary/ test/app/ test/theme/` passes (covers SU-001, SU-002, SU-038, SU-039, SU-040, SU-042, SU-051, SU-052, SU-053, SU-054, TS-001, TS-002, TS-037, TS-038, TS-041, TS-042, IS-040)

## Workflow follow-up

- Run `flutter analyze` and `flutter test test/features/summary/ test/theme/ test/app/` before starting T003.
- Delete the throwaway `test/mockups/add-thought-summary_mockup.dart` after T002 and T003 are implemented, keeping `mockup.html` and `frames/*.png`.

