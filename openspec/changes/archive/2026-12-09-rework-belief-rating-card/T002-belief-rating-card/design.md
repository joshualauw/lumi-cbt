---
status: done
depends_on: [T001]
---

# Design

## Context

See proposal.md and the `thought-detail` delta. `ThoughtDetailScreen` shows `ThoughtQuoteCard`, then `BeliefRatingCard`. Earlier versions of the card were tinted all over, then plain with a colored number circle; the user tried both, and chose the gauge ring design from a mockup instead. T001 provides the band rule, the muted ring colors and `showRatingHistorySheet`. The rescore dialog (`showRescoreDialog`) is unchanged.

## Goals / Non-Goals

**Goals:**
- A plain card with a gauge ring that shows the rating by arc length and color, with View history and Rescore below it.
- No dead code left from the list.

**Non-Goals:**
- The rescore dialog, the thought list card, the edit form.

## Decisions

- **Gauge widget**: `lib/features/thoughts/widgets/belief_gauge.dart` with `BeliefGauge`, a 72dp square holding a `CustomPaint` and the rating number centered on top in the theme's dark text. The painter, `BeliefGaugePainter` (public, with `progress`, `color`, `trackColor` and `strokeWidth` fields), draws a full-circle track and an arc of `rating / 10` of the circle starting at the top and running clockwise, with rounded ends, about 8dp thick. Rating 0 draws no arc and 10 a full circle. Alternative: `CircularProgressIndicator(value:)`; rejected, its cap and gap depend on the Flutter version and cannot be checked here, while a painter gives the exact look and is testable through its fields, as the saved sheet's checkmark painter is.
- **Colors**: the arc color is `beliefRingColorFor(rating)` from T001. The track is the theme's neutral (`colorScheme.outlineVariant`), so it follows the theme. The number is the theme's dark text; there is no card tint and no circle fill.
- **Card widget**: `lib/features/thoughts/widgets/belief_rating_card.dart`, taking the `ThoughtSummary` and two callbacks. It is the normal plain `Card.outlined`. The header is a row: `BeliefGauge`, then a column with the title "Belief rating" and the line "How strongly you believe it now" in the `onSurfaceVariant` color. Below the header, the buttons.
- **Buttons**: **View history** is an `OutlinedButton.icon` with `Icons.history`, a white background and a thin outline border, at least 48dp tall. **Rescore** is a `FilledButton` (primary, filled), at least 48dp tall, calling `showRescoreDialog`; saving needs no navigation because the card reads `thoughtProvider`. They sit in a two-column row of equal width with an 8dp gap. When the text scale is above 1.3 they stack one above the other, each full width, so nothing overflows; a test at 2x text on a 320dp screen checks it. This reverses the earlier tonal Rescore and border-free View history.
- **Spoken label**: the header is one semantics node reading "Belief rating N out of 10", with the gauge and the title lines excluded, and the two buttons still reachable on their own.
- **Detail screen**: already shows `ThoughtQuoteCard`, then `BeliefRatingCard`, with View history calling `showRatingHistorySheet` and Rescore calling `showRescoreDialog`; only the card widget changes.
- **Retired codes**: TD-002, TD-003, TD-004, TD-013 and TD-014 describe the removed list and title row. They are retired, never reused, and replaced by the new TD codes.
- **Tests**: new tests for the painter (the arc fraction, the start at the top, the color, a rating of 0 and of 10) and for the gauge; the card tests change to the gauge card, the two equal-width buttons and their looks, and no overflow at a large text scale; the detail tests that read the circle color now read the arc color through the painter.
- **Deviation from ARCHITECTURE.md**: none.

## Risks / Trade-offs

- [The saved sheet test expects a Rescore button on the detail after Go to thought] → the card's Rescore button keeps that true; the test runs unchanged.
- [A large number or large text scale overflows the ring or the buttons] → the number is scaled to fit inside the ring, and the buttons stack at large text; a test runs at 2x text on 320dp.
- [The arc looks wrong at the ends, for example 10 leaving a gap or 0 drawing a dot] → the painter treats 0 as no arc and 10 as a full circle, and both are tested.
