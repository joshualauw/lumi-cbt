---
status: done
depends_on: [T002]
---

# Design

## Context

T002 left a panel under the calendar that shows only the selected day's date. `confirmDelete` and `DeleteIconButton` in `lib/shared/delete_action.dart` give every delete the same modal and trash icon. Cards elsewhere are `Card.outlined` with 16 padding and a top-right icon column. See proposal.md, the spec `diary-entry`, and the mockup frames "Day panel", "Day panel, long entry", "Day panel, mood only", "Day panel, empty day" and "Delete this entry".

## Goals / Non-Goals

**Goals:**
- The day panel with its three states (entry, mood only, empty), and deleting an entry after confirming.

**Non-Goals:**
- No writing yet: the pencil and the Add entry button arrive in T004.

## Decisions

- **`DayPanel`** is a `Card.outlined` under the calendar, fed by `dayEntryProvider(day)` (a stream family over `watchDay`). Layout: the long date ("Wednesday 9 December 2026") in `titleMedium`; for an entry, the mood emoji (28 sp) with its name in `titleMedium`, then the text in `bodyLarge` after a 12 gap, in full with no `maxLines`. A mood-only entry shows no text block (DN-007). The text is not selectable.
- **Empty state**: "Nothing written for this day." in `bodyMedium`, muted, inside the same card. T004 adds the Add entry button below it.
- **Icons**: when an entry exists a trash icon is placed at the card's top right, with the 48 target. The pencil sits beside it from T004. The trash uses the shared `DeleteIconButton` with the tooltip "Delete entry".
- **Delete**: `confirmDelete` with title "Delete this entry?" and message "The entry for 9 December 2026 will be deleted. This cannot be undone.", then `deleteEntry(day)`. The panel and the calendar update from their streams, so the day returns to empty and its emoji disappears (DN-027).
- **Scrolling**: the panel is part of T002's scrolling page, so a long entry scrolls with the calendar and no inner scroll view is needed (DN-006).
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [A very long entry pushes the calendar off screen] → That is the chosen reading flow; the user scrolls back up. A sticky calendar was rejected as it would use too much of a small screen.
