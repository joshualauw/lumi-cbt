# Tasks

## 1. Card and list

- [x] 1.1 [feat] In `thought_row.dart`, delete `_RatingLine`, the `expanded` and `onToggleRatings` parameters and the Positioned date; add the date as the last line of the text column (`bodySmall`, `onSurfaceVariant`, `Spacing.xs` under the thought); drop the rating from the spoken label. Verify `flutter analyze` is clean for the file
- [x] 1.2 [refactor] In `thoughts_screen.dart`, remove `_expanded`, `_toggle`, the router listener and the State class, leaving a `ConsumerWidget` that renders `ThoughtRow` without the removed parameters. Verify the Thoughts list opens in the app test
- [x] 1.3 [refactor] Delete `logic/rating_chain.dart` and `test/features/thoughts/logic/rating_chain_test.dart`; verify `flutter analyze` finds no reference

## 2. Tests

- [x] 2.1 [test] Delete `thought_card_chain_test.dart`; rewrite the content tests in `thoughts_list_test.dart` for the card without a rating and the date under the thought; verify they pass (covers TL-001, TL-002, TL-012, TL-013, TL-046, TL-047, TL-052, TL-053, TL-054, TL-055)
- [x] 2.2 [test] In `thought_card_menu_test.dart`, update the Rescore test and add tests for a rescored thought, four ratings, the spoken label and the detail still showing the latest rating; verify they pass (covers TL-025, TL-048, TL-049, TL-050, TL-051)
- [x] 2.3 [test] Remove the rating text expectations from `edit_thought_test.dart` and `thought_card_priority_test.dart`, checking the stored rating through the DAO instead; verify they pass (covers TC-008, TC-042, TL-041)
- [x] 2.4 [test] Run the full suite and `flutter analyze`; verify both are clean
