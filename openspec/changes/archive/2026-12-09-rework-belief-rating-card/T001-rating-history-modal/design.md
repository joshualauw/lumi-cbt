---
status: done
depends_on: []
---

# Design

## Context

See proposal.md and the `thought-detail` delta. Today the detail lists every rating as a `RatingHistoryCard` from `ratingHistoryProvider` (newest first, each with its value and given time, formatted by `formatThoughtDate`). The history now lives in a modal sheet. The band rule and the ring colors are needed by the card (T002), so they come first. The history sheet itself is plain: its circles are not colored.

## Goals / Non-Goals

**Goals:**
- One pure rating-to-band rule and one set of muted ring colors, used by the gauge ring in T002.
- A history sheet with a plain timeline of every rating that stays live when a rating is added.

**Non-Goals:**
- The card, the gauge, the buttons and the detail page changes (T002).
- Any change to the rescore dialog or the thought list.

## Decisions

- **Band function**: `lib/features/thoughts/logic/belief_band.dart` with `enum BeliefBand { low, medium, high }` and `beliefBandOf(int rating)`: 0 to 3 low, 4 to 6 medium, 7 to 10 high. A value below 0 reads as low and above 10 as high, so it never throws. Plain Dart, no UI. Unchanged from the first version.
- **Ring color tokens**: `lib/theme/belief_colors.dart` next to `priority_colors.dart` holds one color per band for the gauge arc: dusty blue-teal `0xFF658F9E` for low, sage green `0xFF669858` for medium and dusty rose `0xFFB27B79` for high. They are provisional, muted and soft, and a little darker than the first mockup colors so that each reaches 3:1 contrast against the card surface (the mockup values were 2.98, 2.87 and 3.02). There is no card background or circle fill color: only the arc is colored. A test checks the 3:1 contrast against the theme's surface, the three hues, and that nothing is saturated (ARCHITECTURE.md Accessibility). The tokens are the only place the colors are defined. Earlier versions used pastel fills and borders on a tinted card, then on a circle; both were dropped after the user tried them. `beliefRingColorFor(rating)` in `lib/features/thoughts/widgets/belief_band_colors.dart` maps a rating to its band color.
- **History sheet**: `lib/features/thoughts/widgets/rating_history_sheet.dart` with `showRatingHistorySheet(context, thoughtId)`, a `showModalBottomSheet` with a drag handle, tap-outside and swipe-down dismissal, and back closing it. The sheet content is a `ConsumerWidget` that watches `ratingHistoryProvider(thoughtId)`, so the timeline updates itself if a rating is added while it is open. It has the title "Belief rating history" and scrolls when there are many ratings.
- **Timeline**: a column of rows, latest on top (the provider already returns newest first). Each row has a plain circle, the theme's outline color for its border and the surface color for its fill, holding the rating in the theme's dark text, and the date and time from `formatThoughtDate` beside it. The circles are not colored and do not use the band function or the ring colors (TD-039). Between two consecutive circles an upward `Icons.arrow_upward` connector points from the older (below) to the newer (above). One rating gives one circle and no arrow. Each row is one spoken label, "Belief rating N, <date>", like the old card.
- **Old card**: `RatingHistoryCard` is left in place in this ticket and removed in T002, when the detail stops using it, so this ticket leaves the app working.
- **Deviation from ARCHITECTURE.md**: none. No new library.

## Risks / Trade-offs

- [The colors look too bright or too dull on a device] → they are tokens in one file; the contrast test keeps the arc visible whatever they become.
- [A long history makes the sheet tall] → the sheet scrolls and keeps its title visible.
- [The arrows are read by a screen reader as noise] → the connectors are excluded from semantics; each row already says its value and date.
