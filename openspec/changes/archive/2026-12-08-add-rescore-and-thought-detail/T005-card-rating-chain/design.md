---
status: done
depends_on: [T001]
---

# Design

## Context

`ThoughtRow` shows "Belief rating: N/10" from `ThoughtSummary.currentRating`, which the list query reads as the latest `belief_ratings` row. T001 adds `ratingHistoryProvider`, and T003 makes the card tappable. Apply runs tickets in order, so this ticket builds on T003's row. Behavior is in the `thought-list` delta (TL-001, TL-004, TL-014, TL-027 to TL-034).

## Goals / Non-Goals

**Goals:**
- The collapsed "first → latest" rating without an extra query per card.
- Expand and Collapse for three or more ratings.

**Non-Goals:**
- No change to the detail page's history list.
- Remembering which cards were expanded after leaving the list.

## Decisions

- **Summary fields.** The list query gains two subqueries: `first_rating` (oldest by `created_at`, then `id`) and `rating_count`. `ThoughtSummary` gets `firstRating` and `ratingCount`, so a collapsed card needs nothing more. The hand-built summary in `picker_order_test.dart` gets the new fields.
- **Expanded chain.** Only an expanded card watches `ratingHistoryProvider(id)` and reverses it to oldest first. Alternative: put every rating into the summary; rejected because the list would carry every rating of every thought for a view most cards never open.
- **Formatting.** A pure `lib/features/thoughts/logic/rating_chain.dart` joins values with " → " and picks the collapsed values: one value alone, otherwise first and latest. It is tested without widgets.
- **Expanded state lives on the screen.** `ThoughtsScreen` keeps a set of expanded thought ids, so a card scrolled off screen keeps its state and everything resets when the screen is left (TL-033). `ThoughtRow` takes `expanded` and `onToggleRatings`.
- **Toggle.** A `TextButton` with small text but a 48dp touch target, shown only when `ratingCount >= 3`. It handles its own tap, so the card's open-detail tap never fires (TL-032). The chain is a wrapping `Text` (TL-034).
- **Accessibility.** The card's label says "Belief rating went from 8 to 4", or "Belief rating 8" for one rating.
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [The list query gets heavier] → two indexed subqueries per thought on a small personal list; acceptable.
- [An expanded card briefly shows nothing while its history loads] → it keeps showing the collapsed text until the history arrives.
