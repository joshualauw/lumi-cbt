---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md`. Both `DailyBasicsCard` (`lib/features/diary/widgets/daily_basics_card.dart`) and `ExposuresCard` (`lib/features/exposures/widgets/exposures_card.dart`) render inside `Card.outlined` (surface background, `outlineVariant` border) and currently separate inner rows with `const Divider(...)`.

## Goals / Non-Goals

**Goals:**
- Replace `Divider` separators in `DailyBasicsCard` and `ExposuresCard` with borderless tonal sub-tiles (`colorScheme.surfaceContainerLow`, 12px border radius, `Spacing.sm` vertical gap).
- Keep all existing semantics, touch targets (48x48 on `ExposuresCard` menu button), and empty states unchanged.

**Non-Goals:**
- No shared wrapper widget needed unless a third caller adopts it; keeping each card's sub-tile container local stays small and readable.
- No changes to `DayPanel`, `MonthCalendar`, or any form/dialog.

## Decisions

- **Use `colorScheme.surfaceContainerLow` with `BorderRadius.circular(12)` and `Spacing.sm` gap (no border, no `Divider`):**
  - *Why:* Sits one tonal step above `Card.outlined`'s `surface` background in both Light (`#f0f5ed` on `#f6fbf3`) and Dark (`#181d18` on `#101510`) themes without introducing competing borders, and visually binds each item's optional note to its own block.
  - *Alternative considered:* Thinned/low-opacity `Divider` or pure whitespace. Rejected because dividers still feel table-like inside an outlined card, and pure whitespace can blur where one exposure's note ends and the next begins.
- **Place `ScorePill` (`n/10`) and `PopupMenuButton` on a top header row inside each `ExposuresCard` sub-tile, and make the sub-tile tappable:**
  - *Why:* Sharing one row across situation/thought + score pill + 48dp ellipsis cramped the thought text. Moving `ScorePill` to the top-left opposite the 48×48 ellipsis gives the situation, anxious thought, and note full width while keeping `n/10` intact (`EX-040`). Wrapping the sub-tile in `Material(color: colors.surfaceContainerLow, borderRadius: BorderRadius.circular(12), clipBehavior: Clip.antiAlias)` with an `InkWell(onTap: () => context.push('/thoughts/${exposure.thoughtId}'))` provides a clean ripple and lets the user jump straight to the thought and return via Back.

## Risks / Trade-offs

- [Subtle contrast between `surface` and `surfaceContainerLow` in bright light] → Visually verified in the Flutter golden mockup in both Light and Dark themes before applying; if too faint on device, stepping up to `surfaceContainer` is a one-line token change.
