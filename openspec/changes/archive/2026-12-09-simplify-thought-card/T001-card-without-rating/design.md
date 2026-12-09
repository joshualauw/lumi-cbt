---
status: done
depends_on: []
---

# Design

## Context

`ThoughtRow` ([thought_row.dart](../../../../lib/features/thoughts/widgets/thought_row.dart)) stacks the situation, the anxious thought and a `_RatingLine`, with the date `Positioned` at the card's bottom right and a reserved `Spacing.md + 16` gap under the text for it. `_RatingLine` reads `ratingHistoryProvider` when expanded, and `ThoughtsScreen` keeps an `_expanded` set cleared by a router listener. See proposal.md for why.

## Goals / Non-Goals

**Goals:**
- A card of situation, anxious thought and date, nothing else in the text column.
- Less code in the list: no expanded state, no router listener, no history read.

**Non-Goals:**
- Any change to the detail page, history sheet, rescore dialog, menu or priority flag.
- The `ThoughtSummary` fields (T002).

## Decisions

- **Date in the text column.** The date becomes the last child of the `Column`, `bodySmall` in `onSurfaceVariant`, `Spacing.xs` under the anxious thought. The `Positioned` date and the reserved bottom gap go away; the column's bottom padding stays `Spacing.lg`. The 48dp right padding for the menu and the flag's position are unchanged, so a long date never meets them. Alternative: keep the date at the right edge: rejected, the user asked for it under the thought.
- **`ThoughtRow` drops `expanded` and `onToggleRatings`; `_RatingLine` is deleted.** It no longer needs `ConsumerWidget` pieces, so the file stops importing Riverpod and `thought_providers.dart`.
- **`ThoughtsScreen` becomes a plain `ConsumerWidget`.** Remove `_expanded`, `_toggle`, `_collapseWhenLeft`, the `GoRouter` listener and `didChangeDependencies`/`dispose`. The class comment drops "Cards start collapsed".
- **Spoken label** becomes `situation. anxious thought. [Priority x.] date.` (no rating part).
- **Delete `logic/rating_chain.dart`** and `rating_chain_test.dart`: nothing else uses them (checked by grep).
- **`ratingHistoryProvider` stays**: the history sheet uses it.
- **Tests.** Delete `thought_card_chain_test.dart` (TL-027 to TL-034 are gone). In `thoughts_list_test.dart`, replace the rating, size, gap and right-edge tests with tests for TL-001, TL-047 (no rating text), TL-052 to TL-055 (date under the thought, same left edge, smaller than the thought and muted, last line) and keep TL-002, TL-012, TL-013, TL-046. In `thought_card_menu_test.dart`, TL-025 asserts the saved rating through the DAO and that no "Belief rating" text is on the card; add TL-048 to TL-051 (rescored thought, four ratings, spoken label, detail shows the latest rating). `edit_thought_test.dart` and `thought_card_priority_test.dart` stop expecting rating text (TC-008, TC-042, TL-041).

## Risks / Trade-offs

- [The list no longer shows progress] → by request; the detail shows it. Not a regression to fix here.
- [A rescore gives no visible change on the list] → the dialog closes and the list stays; accepted, as the proposal states.
- [A long situation and thought make tall cards] → unchanged, text is already shown in full (TL-013).
