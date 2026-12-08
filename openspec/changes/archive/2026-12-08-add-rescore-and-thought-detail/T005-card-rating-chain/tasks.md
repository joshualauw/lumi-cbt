# Tasks

Nothing is committed unless the user asks. Widget tests follow the same rules as T002. Comments follow `AGENTS.md`.

## 1. Summary fields

- [x] 1.1 [feat] Add `firstRating` and `ratingCount` to `ThoughtSummary` and the list query's subqueries, and update the hand-built summary in `picker_order_test.dart`; verify `flutter analyze` passes
- [x] 1.2 [test] Extend `test/db/thoughts_dao_test.dart`: a thought rated 8, 6, 10 and 4 has first rating 8, current rating 4 and count 4, and a single rating gives the same first and current with count 1; verify `flutter test test/db` passes (covers TL-028)

## 2. Formatting

- [x] 2.1 [feat] Add `lib/features/thoughts/logic/rating_chain.dart` with the " → " join and the collapsed values (one alone, otherwise first and latest); verify `flutter analyze` passes
- [x] 2.2 [test] Add `test/features/thoughts/logic/rating_chain_test.dart`: one value, two values, four values collapsed and in full; verify tests pass (covers TL-027, TL-028)

## 3. The card

- [x] 3.1 [feat] Show the chain in `ThoughtRow` with the Expand and Collapse button for three or more ratings, keep the expanded ids on `ThoughtsScreen`, read the full chain from `ratingHistoryProvider` only when expanded, and update the card's accessibility label; verify `flutter analyze` passes
- [x] 3.2 [test] Update `thoughts_list_test.dart` and add chain tests: the row content and rating look without "/10", the latest rating last, one rating alone, first and latest, no button for two ratings, Expand shows every rating oldest first and Collapse returns, the button does not open the detail, cards are collapsed after leaving and returning, and a long chain wraps; verify tests pass (covers TL-001, TL-004, TL-014, TL-027, TL-028, TL-029, TL-030, TL-031, TL-032, TL-033, TL-034)

## 4. Whole suite

- [x] 4.1 [test] Run the whole suite and the analyzer; fix anything the new summary fields or the card change broke; verify `flutter test` and `flutter analyze` pass (covers TL-024, TL-025, TL-026 still holding)
