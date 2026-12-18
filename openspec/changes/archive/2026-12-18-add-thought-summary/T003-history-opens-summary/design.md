---
status: done
depends_on:
  - T002
---

# Design

## Context

`BeliefRatingCard` has a View history button that `ThoughtDetailScreen` wires to `showRatingHistorySheet` (`thoughts/widgets/rating_history_sheet.dart`). T001 provides `showThoughtInSummary(ref, thoughtId)`; T002 provides the Thoughts summary. Spec: `specs/thought-detail/spec.md`.

## Goals / Non-Goals

**Goals:**
- View history opens Summary on Thoughts, this thought and the current month.
- Remove the rating history sheet, its widget test and its detail-screen tests (TD-026 to TD-032, TD-039).

**Non-Goals:**
- Renaming the button, changing its look (TD-016, TD-025 stay) or changing the Rescore flow.
- Removing `ratingHistoryProvider`; Summary now uses it.

## Decisions

1. **Navigate with `context.go('/summary')` after `showThoughtInSummary`.** The detail is a top-level route outside the shell, so `go` swaps it for the Summary branch and the bottom bar marks Summary (TD-087). Alternative: `push` a standalone Summary route; rejected, it would duplicate the screen and its providers outside the bottom bar.
2. **State is set before navigating**, so the first frame of Summary already shows the thought and month; no query parameters.
3. **Button label stays "View history"**; it still shows the thought's history, now as a heatmap. Alternative: rename to "View in Summary"; deferred, easy to change later.
4. **Back from Summary does not return to the detail**, because `go` replaced it. The user taps Thoughts to return to the list. Accepted.

No cross-cutting deviations for `ARCHITECTURE.md`.

## Risks / Trade-offs

- [Users lose the exact date and time of each rating, since cells show days and no tap detail] → accepted by the user: recent months matter, not all-time history.
- [Removing a requirement retires codes TD-026 to TD-032 and TD-039] → the delta spec says so; codes are never reused.
