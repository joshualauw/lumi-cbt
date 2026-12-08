---
status: done
depends_on: [T002, T003]
---

# Design

## Context

After a valid save, `DetectiveFormScreen` awaits `showModalBottomSheet` with a private `_SavedSheet` (a "Go to Thoughts" button) and then always calls `context.go('/thoughts')`. T002 provides `showRescoreDialog`, and T003 the detail route. Behavior is in the `detective-exercise` delta (DE-017, DE-018, DE-020, DE-029 to DE-034).

## Goals / Non-Goals

**Goals:**
- The sheet's two buttons and the three outcomes: to the list, to the dialog then the list, to the dialog then the detail.

**Non-Goals:**
- No change to the Detective form, its validation or its delete.

## Decisions

- **The sheet returns a choice.** `_SavedSheet` pops `true` from "Rescore now" (a full-width `FilledButton`) and `false` from "Not now" (a `TextButton`). Swiping, tapping outside and Back return `null`. Only `true` leads to the dialog, so every other path keeps today's "go to Thoughts" (DE-020, DE-030).
- **Never stacked.** The sheet's future completes only after the sheet has closed, so the dialog opens after it, never over it (DE-031).
- **After the dialog.** Cancel: `context.go('/thoughts')`. Save: `context.go('/thoughts')` then `context.push('/thoughts/$id')`, so the detail sits on the list and Back lands there (DE-033, DE-034). Going straight to the detail would leave it with nothing to go back to.
- **The thought for the dialog** is the form's `widget.thought`, whose `currentRating` is the latest rating.
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [The form screen is unmounted between the sheet and the dialog] → it is not: navigation happens only after both have returned; each step checks `mounted`.
- [Existing sheet tests tap "Go to Thoughts"] → they are updated to the new buttons; the dismiss tests keep their expectations.
