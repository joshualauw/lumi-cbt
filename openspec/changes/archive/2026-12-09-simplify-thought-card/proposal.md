# Proposal

## Why

The Thoughts list card carries a belief rating line ("Belief rating: 8 → 4") with an Expand and Collapse pill for three or more ratings. In use it is noise: the list is for finding a thought, and the rating, its history and Rescore already live on the thought's detail page and in the card menu. Dropping the line makes each card calmer and shorter, and removes a button, a state and a provider read from the list.

## What Changes

- **Card:** the belief rating line is removed from every thought card: no first-to-latest chain, no Expand or Collapse button, no trend hint, no ring or badge.
- **Date:** the saved date and time moves from the card's bottom-right corner to the line below the anxious thought, left-aligned with the text, small (`bodySmall`) and muted.
- **Kept as is:** situation above the anxious thought, the ellipsis menu (Edit, Rescore, Delete), the priority flag, tap to open the detail, newest first.
- **Rescore from the menu:** saving still keeps the Thoughts list open; the card no longer changes visibly, and the detail shows the new rating.
- **Screen reader:** the card is read without the rating (situation, anxious thought, priority, date).
- **Removed:** the requirement "Card shows how the belief rating changed" (TL-027 to TL-034) and the scenarios that put a rating on the card (TL-004, TL-014, TL-045).
- **Code cleanup:** the list's expanded state, the rating chain helpers, and the now unused first rating and rating count on the thought summary.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `thought-list`: the card shows no belief rating; the date sits under the anxious thought, muted and small; the rating-chain requirement is removed; Rescore from the menu no longer promises a new rating on the card.
- `thought-capture`: the edit scenarios TC-008 and TC-042 no longer expect the list to show the rating; they check that the rating is unchanged.

`thought-detail`, `rescore` and `data-backup` are unchanged: the detail still shows the latest rating, View history and Rescore, and nothing stored changes.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | card-without-rating | — | Remove the rating line, Expand button and expanded state from the card and list; move the date under the thought; update tests and delete the chain helpers |
| T002 | trim-thought-summary | T001 | Drop `firstRating` and `ratingCount` from `ThoughtSummary` and its query, now that nothing reads them |

## Impact

- **Users and features** (GLOSSARY.md): Me; Thought capture (the Thoughts list) and Rescore (still reachable from the card menu and the detail).
- **Out of scope**: any new at-a-glance sign of progress on the card, sorting or filtering by rating, and any change to the detail page, the history sheet or the rescore dialog.
- **Code**: `lib/features/thoughts/widgets/thought_row.dart`, `screens/thoughts_screen.dart` (expanded state and router listener), `logic/rating_chain.dart` (deleted), `lib/db/daos/thoughts_dao.dart` (summary fields and query). Tests: `thought_card_chain_test.dart` and `rating_chain_test.dart` deleted; `thoughts_list_test.dart`, `thought_card_menu_test.dart`, `edit_thought_test.dart`, `thought_card_priority_test.dart`, `thoughts_dao_test.dart` and two summary fixtures updated.
- **Data**: none. No schema, backup or migration change.
- **GLOSSARY.md**: no change expected. The Rescore term says earlier ratings are "shown on the thought", which the detail still does.
- **ARCHITECTURE.md**: no change expected.
- **UI**: yes, so `mockup.html` is expected. It covers the list with cards with and without a flag, long text, and a rescored thought, plus the Rescore flow.
