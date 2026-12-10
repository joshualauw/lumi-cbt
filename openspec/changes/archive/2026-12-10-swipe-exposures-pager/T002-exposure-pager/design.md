---
status: done
depends_on: [T001]
---

# Design

## Context

`ThoughtExposuresSection` is a `ConsumerStatefulWidget`: a title with the count, then a `Card.outlined` holding a `ListView.separated` of `_ExposureHistoryRow`s, wrapped in a `ConstrainedBox(maxHeight: thoughtExposuresMaxHeight)` and a `Scrollbar`. It watches `exposuresForThoughtProvider`, which streams the thought's exposures newest first. A row opens its day through `showDiaryDay`. The thought detail is a vertically scrolling page. See proposal.md, the spec `exposure-history` (EH-001 to EH-022) and T001's `WindowedDots`.

## Goals / Non-Goals

**Goals:**
- Replace the list with a swipeable timeline of cards, one steady height, opening on the newest, with the dots from T001 below.

**Non-Goals:**
- No change to the provider, the DAO, the Diary or the exposure data.
- No peeking, counter or animation beyond the page snap.

## Decisions

- **Order.** The provider stays newest first, and the section lays the cards out oldest at the left to newest at the right (EH-004), using the same data without a DAO change.
- **The pager is a horizontal scroll view, not a `PageView`.** The section needs every page at the height of the tallest card (EH-017), and `PageView` needs a fixed height. The pager is a `SingleChildScrollView` (horizontal, `reverse: true`, `PageScrollPhysics`) holding an `IntrinsicHeight(Row(...))` of cards, each a `SizedBox` as wide as the viewport (from a `LayoutBuilder`). The row, and so the scroll view, takes the height of the tallest card with no measuring code, no hidden copies of the cards, and no height jump while swiping. All cards are built, which is fine for one person's exposures.
- **`reverse: true`** puts offset 0 at the right edge, so the section opens on the newest with no jump after the first frame (EH-004), and swiping right (finger moving right) increases the offset towards older cards (EH-019). The scroll view stops at both ends (EH-020).
- **Alternatives rejected**: `PageView` with hidden copies of every card in a `Stack` to measure the height (duplicate cards in the tree and in tests); `PageView` with `AnimatedSize` (the height, and the Exercises below it, would jump on swipe); estimating each note's height with `TextPainter` (breaks when the card's metrics or the text scale change).
- **Current page** is `round(offset / width)` counted from the newest, kept by a scroll listener on a `ScrollController`, and turned into a dot index from the oldest (`total - 1 - fromNewest`) for `WindowedDots`. The window therefore follows the swipe (EH-029).
- **A dot tap** animates the controller to `(total - 1 - index) * width` over 250 ms with ease-out, or jumps when `MediaQuery.disableAnimations` is on (EH-031, EH-032).
- **A card** is today's row without its divider: date, score pill and chevron on one line and the note in full below, inside the section's `Card.outlined`, padding `Spacing.lg`. Its tap still calls `showDiaryDay` (EH-009 to EH-012). The one card around the pager stays, so the dots sit below it, with no gap between the card and the 48-high dot row beyond the row's own padding.
- **Spoken label** gains a prefix: "Exposure n of total", where n counts from the oldest as the dots do, then the date, the score as "n out of 10", the note and "opens in Diary" (EH-016). Cards stay single 48-high buttons (EH-015). The dots are excluded (EH-023).
- **Gestures.** A horizontal drag on a card belongs to the pager and a vertical drag to the page; Flutter's gesture arena settles that by direction (EH-022).
- **With one exposure** the section is just the card and no dots (EH-018, T001). With none it keeps the empty message in the card as today (EH-006).
- **The cap is gone**: `thoughtExposuresMaxHeight` is deleted with the `Scrollbar` and the `ListView`.
- **No deviation from ARCHITECTURE.md** here; the dots' deviation is in T001.

## Risks / Trade-offs

- [One very long note makes every page as tall as it] → That is the steady-height rule. If it proves annoying, a cap with an inner scroll can follow, as a separate change.
- [`IntrinsicHeight` is more work per layout] → Only a handful of cards, and it runs on the thought detail only.
- [Existing tests drive the list] → The list tests in `thought_exposures_test.dart` are rewritten for the pager; a swipe is a horizontal drag on the pager.
