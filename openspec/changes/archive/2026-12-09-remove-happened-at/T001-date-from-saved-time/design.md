---
status: done
depends_on: []
---

# Design

## Context

`thoughts` still has both `happened_at` and `created_at` (schema 5). `ThoughtsDao.watchThoughts` sorts by `happened_at DESC, created_at DESC, id DESC`. `thought_row.dart` and `thought_quote_card.dart` format `thought.happenedAt`; the exercise picker takes its order from `watchThoughts` (`orderForPicker` only regroups). The row is a `Stack`: a padded text column (48 right padding for the menu button), the menu button and the priority flag positioned at the right. See proposal.md - Why, and the mockup for the look.

## Goals / Non-Goals

**Goals:**
- Show and sort by `created_at` on the list, the detail and the picker, with the date against the card's right edge, as in the mockup.

**Non-Goals:**
- No schema change, no form change: `happened_at` stays in the table, the DAO and the forms until T002 and T003.

## Decisions

- **Order**: `watchThoughts` orders by `t.created_at DESC, t.id DESC`. The picker needs no change of its own because it keeps the incoming order within each group (ET-004 to ET-006, ET-022).
- **Date on the list card**: the date `Text` is taken out of the text column and placed with `Positioned(right: Spacing.lg, bottom: Spacing.lg)` in the card's `Stack`; the column keeps a `Spacing.md` gap and one `bodySmall` line of height below the rating line, so the card is as tall as before and the date sits on that bottom line. The style stays `bodySmall` in `onSurfaceVariant`. Rationale: the text column stops 48 short of the card's edge for the menu button, so aligning inside it would not reach the edge. Alternative: `Align(centerRight)` inside the column, rejected for that reason. The priority flag sits near the top right and the date at the bottom right, so they do not collide.
- **Semantics**: the card's spoken label already ends with the date; it now reads the saved date, unchanged otherwise.
- **Detail**: the quote card formats `createdAt`, left aligned as now (TD-001).
- **Format**: `formatThoughtDate` is unchanged, `DD/MM/YYYY HH:mm` (TL-046).
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [A long wrapped line could reach the date] → The column's bottom gap is one date line tall and the date is placed within it, so text never runs under it.
- [Existing thoughts with a backdated `happened_at` change place] → Expected: the user accepted it; T003 makes it permanent.
