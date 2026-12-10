---
status: done
depends_on: [T003]
---

# Design

## Context

`ThoughtDetailScreen` shows `ThoughtQuoteCard`, `BeliefRatingCard` and `ThoughtExercisesSection` in one `ListView`. The app shell keeps each branch's state, and `diaryViewProvider` (a `Notifier`) holds the Diary's shown month and selected day. The thought detail route is outside the shell, above it. See proposal.md, the spec `exposure-history`, and the mockup frames "Thought detail: Exposures", "Thought detail: not faced yet" and "Jump to the Diary".

## Goals / Non-Goals

**Goals:**
- An Exposures section on the thought detail and a tap that opens the Diary on that day.

**Non-Goals:**
- Adding, editing or deleting from the thought detail, and any chart or average.

## Decisions

- **Section placement**: `ThoughtExposuresSection` goes after `BeliefRatingCard` and before `ThoughtExercisesSection`, with the same 24 gap above as the exercises title (EH-001).
- **Layout**: a title row "Exposures" (`titleMedium`) with the count muted at the right, then one outlined card holding the rows separated by `outlineVariant` dividers. Each row is a full-width `InkWell` of at least 56 high with 16 of padding above and below, so there is 16 of space on each side of the divider lines: a top line with the date as `formatDayLong` (`titleSmall`, muted), the score pill "6/10" (the same pill as the Diary's, shared in `lib/features/exposures/widgets/score_pill.dart`) and a small chevron to say it opens something, then the note on its own row in `bodyLarge` (the same size as a diary entry's text), 12 below, the same gap as between a diary entry's mood and its text, at the full width of the card when there is one. With no rows the card holds only "You have not faced this thought yet. Add an exposure from the Diary." (`bodyMedium`, muted) (EH-006).
- **A capped, inner-scrolling list**: the rows sit in a `ConstrainedBox(maxHeight: 300)` around a shrink-wrapped `ListView` with a visible `Scrollbar`. With few rows it is only as tall as they are (EH-018); with many it stops at 300 and scrolls inside, so the Exercises below keep their place (EH-017, EH-019). 300 is about three and a half rows with a note, and the cut-off fourth row with the scrollbar is the cue that there is more (EH-020). The card's border and corner clip the list.
- **Nested scrolling**: when the inner list reaches its end, a further drag does not carry over to the page; the page scrolls by dragging outside the card (the title, the gaps, the other sections). Chaining the two with overscroll notifications was considered and rejected as more code and more surprise for a short list.
- **Read model**: `exposuresForThoughtProvider` is a stream family over `watchForThought`, newest day first (EH-004). The section never reads the belief rating, and `BeliefRatingCard` is untouched (EH-014).
- **The jump**: `DiaryViewController.showDay(DateTime)` sets the shown month and the selected day, and does nothing for a day after today. A row calls it through a small helper `showDiaryDay(context, ref, date)` in `lib/features/diary/providers/` and then `context.go('/diary')`, which selects the Diary branch (EH-009 to EH-012). Setting the state first means the Diary is already on the right day when it builds.
- **A cross-feature import**: the thoughts feature imports the diary's helper, and the Diary imports the thoughts feature for the picker. The helper stays one function so the dependency is narrow.
- **Going back**: `go('/diary')` replaces the thought detail, because that route sits above the shell. Returning means tapping Thoughts, which lands on the list. Pushing the detail again would need a route that keeps it under the shell, which is a larger navigation change; recorded as accepted.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [A drag inside a long list never scrolls the page] → Stated above; the capped list is short, so the rest of the page is always within reach.
- [The jump loses the thought detail the user came from] → Accepted above; the Diary day shows the same exposure, and the thought is one tap away in Thoughts.
- [The Diary's shown month and selection persist after the jump] → That is how the Diary already behaves; the Today button returns to today.
