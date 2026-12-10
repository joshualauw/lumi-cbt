---
status: done
depends_on: [T001]
---

# Design

## Context

`ThingsILikeScreen` shows `_Lines`: a muted "n of 10" counter, then `rows = max(thingsILikeMax, items.length)` `_LineRow`s, each a 24-wide number column and the text in `bodyLarge`, minimum height 40, with a row not yet written showing only its number. It is read only and read aloud as "n, text" or "n, not written". `CatalogCard` (`lib/shared/catalog_card.dart`) is the look to match: a `Card.outlined` with a 16 padding and a `CircleAvatar` in `primaryContainer` and `onPrimaryContainer`. See proposal.md, the spec `things-i-like` (TI-001 to TI-006, TI-027 to TI-031, TI-033) and the mockup.

## Goals / Non-Goals

**Goals:**
- Each written line is a card with its number in a tonal circle, and the screen shows nothing for lines not yet written.

**Non-Goals:**
- No change to the empty state, the counter text, the edit screen or the data.
- No tap action: the cards stay read only.

## Decisions

- **A written line is a `_LineCard`**: a `Card.outlined(margin: zero)` with `Spacing.lg` padding holding a row of a `CircleAvatar` (radius 18, 36 across), a `Spacing.md` gap and the text in an `Expanded`. The circle holds the number in `labelLarge` (14) in `onPrimaryContainer`; "10" is about 16 wide, well inside 36 (TI-028). The text is `bodyLarge` as the theme gives it (16/24), with no size override, and never limited in lines (TI-005). The row is top-aligned, with the text offset 6 from the top so its first line is level with the circle's centre, so a long line reads from beside the circle and does not float in the middle of the card.
- **Size.** Smaller than the first mockup (44 circle, 18 text), which the user found a little big. The mockup keeps that earlier size as a comparison frame. If 16 later feels small, 17 is the next step: a one-line change.
- **Spacing.** `Spacing.md` (12) between cards, a little tighter than the catalog's `Spacing.lg` because up to ten cards stack on one screen; the list keeps its `Spacing.lg` padding.
- **Nothing for unwritten lines** (TI-002, TI-029): the list builds one card per saved line and no row, number or circle for the rest. The counter "n of 10" stays above the cards and is the only hint of the empty slots. With more than ten lines restored from a backup, every line is a card (TI-031); `thingsILikeMax` is now used only for the counter and the edit screen.
- **Accessibility** (TI-033): a card is one `Semantics(container, excludeSemantics)` labelled "n, text"; the counter stays as is. The "not written" reading goes with the rows it described.
- **No deviation from ARCHITECTURE.md**; the card is built in the screen, not in `shared/`, because the catalog card's layout (icon, title, hint, chevron) is different.

## Risks / Trade-offs

- [With few lines the screen is mostly empty below the cards] → That is what "show nothing for the rest" means, and the counter explains it.
- [16 may feel too small, or the earlier 18 right] → The comparison frame shows both; switching is a one-line change.
