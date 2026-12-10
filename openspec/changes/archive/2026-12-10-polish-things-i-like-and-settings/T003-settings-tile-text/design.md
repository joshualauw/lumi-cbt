---
status: done
depends_on: []
---

# Design

## Context

`StorageActionTile` (`lib/features/settings/widgets/storage_action_tile.dart`) renders the title as `bodyLarge` with weight 600 and the description as `bodySmall`, with no gap between them. `CatalogCard` renders its title as `titleMedium`, a `Spacing.xs` gap, then its hint as `bodyMedium` in `onSurfaceVariant`. See proposal.md and the spec `settings` (SE-012).

## Goals / Non-Goals

**Goals:**
- The Settings tiles read like the Exercises and Supplements cards.

**Non-Goals:**
- The tiles stay plain tiles: no card, no chevron, the same icon on the left.
- No change to the Storage label, the privacy note, the tile's size rule or its disabled look.

## Decisions

- **Title** is `theme.textTheme.titleMedium` (no extra weight override) in `onSurface`, or `error` for a destructive tile. **Hint** is `theme.textTheme.bodyMedium` in `onSurfaceVariant`, or `error` for a destructive tile, with a `SizedBox(height: Spacing.xs)` between them.
- **Same tokens, not copies.** The tile reads the same theme styles as `CatalogCard`, so a theme change moves both together; it does not import the card.
- **Height.** The tile's 72 minimum and `Spacing.md` vertical padding stay. The hint grows from 12 to 14, so the longer descriptions wrap onto more lines; the tile grows with them.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [The long Delete everything hint wraps to three lines in red] → It is the same text as before at a slightly larger size; if it feels heavy, the wording can be shortened in a later change.
