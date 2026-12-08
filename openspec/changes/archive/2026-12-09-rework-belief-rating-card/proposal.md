# Proposal

## Why

The thought detail shows every belief rating as its own card in a long list, with Rescore on a title row. The user wants one calm card that says how strongly they believe the thought right now, with the history one tap away. A gauge ring, filled in proportion to the rating, shows the level at a glance, and the card and its buttons stay plain so everything sits well together.

## What Changes

- **One belief rating card** on the thought detail, below the thought card, replaces the "Belief ratings" title row and the list of rating cards. It has a plain look, like the other cards:
  - A header with a **gauge ring** on the left, holding the latest rating as a number (no "/10"), and beside it the title "Belief rating" with the line "How strongly you believe it now".
  - Below the header, two equal-width buttons side by side: **View history**, an outlined white button with a history icon, and **Rescore**, a filled primary button that opens the existing rescore dialog.
- **The ring fills in proportion to the rating**: it starts at the top and runs clockwise over a light neutral track, so 5 fills half, 10 fills it all and 0 fills none.
- **The ring arc is colored softly by the rating**: 0 to 3 dusty blue-teal, 4 to 6 sage green, 7 to 10 dusty rose (10 is in the top band). The number is always shown and the rest of the card stays plain, so color is never the only signal.
- **View history** opens a modal bottom sheet titled "Belief rating history": a vertical timeline, latest on top, with a **plain, uncolored** circle holding each rating, its date and time beside it, and upward arrows joining the circles from older to newer. A single rating shows one circle and no arrow.
- The band rule lives in one pure function, used for the ring color.
- Not part of this change: the rescore dialog, the thought list card and its "8 → 4" chain, the edit form, priority, the exercises.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `thought-detail`: the ratings list and the "Belief ratings" row with its Rescore button are replaced by the plain belief rating card with its gauge ring, the history sheet and the card's Rescore button.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | rating-history-modal | — | The rating band function, the ring color tokens and the history sheet with its plain timeline |
| T002 | belief-rating-card | T001 | The gauge ring card with its two buttons on the detail, the old list and card removed, and the detail tests moved over |

## Impact

- Code: `lib/features/thoughts` (new band logic, gauge ring, card, history sheet; the detail screen; the old `RatingHistoryCard` is deleted), `lib/theme` (new muted ring color tokens next to the priority colors). No database change: the data still comes from the existing thought and rating history providers.
- Tests: new tests for the band, the ring colors and their contrast, the gauge, the card and the sheet; the thought detail tests change; the saved sheet test that checks the detail still has a Rescore button keeps passing.
- No new library.
- GLOSSARY.md: no change expected. The Belief rating term still says earlier ratings stay as history, shown on the thought.
- ARCHITECTURE.md: no change expected. The gauge and the timeline are custom widgets, which the UI section allows, and the colors are tokens in `lib/theme/`, as it provides.
- Out of scope: the rescore dialog and the `rescore` spec, the thought list card, the edit form, priority and the exercises.
