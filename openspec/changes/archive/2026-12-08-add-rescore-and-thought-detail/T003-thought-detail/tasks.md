# Tasks

Nothing is committed unless the user asks. Widget tests follow the same rules as T002. Comments follow `AGENTS.md`.

## 1. Shared actions

- [x] 1.1 [feat] Add `lib/shared/edit_action.dart` with `editIcon` and `EditIconButton`, and use `editIcon` for the card menu's Edit item; verify `flutter analyze` passes and `thought_card_menu_test.dart` still passes
- [x] 1.2 [refactor] Add `confirmAndDeleteThought` in `lib/features/thoughts/widgets/delete_thought.dart` and use it in `ThoughtsScreen` and `EditThoughtScreen` in place of their own confirm-then-delete code; verify `flutter analyze` passes and `thought_card_menu_test.dart` and `edit_thought_test.dart` pass unchanged

## 2. Shared cards

- [x] 2.1 [feat] Add `ThoughtQuoteCard` (grey card: situation, anxious thought, date it happened) and `RatingHistoryCard` (value without "/10" and when it was given) in `lib/features/thoughts/widgets/`; verify `flutter analyze` passes
- [x] 2.2 [refactor] Replace the Detective form's inline grey block with `ThoughtQuoteCard`; verify `flutter analyze` passes and the Detective form tests still pass (the card now also shows the date)

## 3. Detail page

- [x] 3.1 [feat] Add `ThoughtDetailScreen` and the `/thoughts/:id` route (after `/thoughts/new`): app bar with `EditIconButton` then `DeleteIconButton` (via `confirmAndDeleteThought`), `ThoughtQuoteCard`, the "Belief ratings" row with a right-aligned tonal Rescore button opening `showRescoreDialog`, the history from `ratingHistoryProvider`, and leaving to the list when the thought is gone; verify `flutter analyze` passes
- [x] 3.2 [feat] Give `ThoughtRow` an `onOpen` called by the card's tap (no longer hidden from assistive tools) and push `/thoughts/$id` from `ThoughtsScreen`; verify `flutter analyze` passes
- [x] 3.3 [test] Add `test/features/thoughts/screens/thought_detail_test.dart`: the grey card's content, ratings newest first, a rating card's value and time without "/10", the capture rating alone, Back to the list, a missing thought closes, the pencil left of the trash at the top right, Edit opens the form and saving or leaving returns to the detail, Delete confirmed lands on the list without it, Delete cancelled stays, deleting from an edit form opened from the detail lands on the list, the Rescore button on the title's row, and a rescore saved there stays with the new rating first; verify tests pass (covers TD-001, TD-002, TD-003, TD-004, TD-005, TD-006, TD-007, TD-008, TD-009, TD-010, TD-011, TD-012, TD-013, TD-014)
- [x] 3.4 [test] Update `thought_card_menu_test.dart`: replace "tapping a card opens nothing" with tapping a card opening its detail, and add that tapping the ellipsis opens the menu and not the detail; verify tests pass (covers TL-024, TL-026)

## 4. Whole suite

- [x] 4.1 [test] Run the whole suite and the analyzer; fix anything the tappable card or the shared pieces broke; verify `flutter test` and `flutter analyze` pass (covers TL-016, TL-017, TL-018, TL-020, TL-021, DA-007 still holding)
