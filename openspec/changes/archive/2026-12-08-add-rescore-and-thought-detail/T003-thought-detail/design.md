---
status: done
depends_on: [T002]
---

# Design

## Context

`ThoughtRow` is a card whose `InkWell` has an empty `onTap` hidden from screen readers, with a text column under a `Semantics` label and an ellipsis menu. The list screen and the edit screen each run `confirmDelete` with the shared thought wording, then `deleteThought`. The Detective form shows the thought in an inline grey `Container`. There is no `/thoughts/:id` route. Behavior is in the `thought-detail` spec and TL-024, TL-026.

## Goals / Non-Goals

**Goals:**
- The detail page, opened by tapping a card.
- Shared pieces: a grey thought card, a rating history card, one edit icon, one thought-delete helper.

**Non-Goals:**
- No Detective sheet change (T004).
- No new delete or edit behavior; both reuse what exists.

## Decisions

- **Route.** `/thoughts/:id` builds `ThoughtDetailScreen`, listed after `/thoughts/new` so "new" is never read as an id. The edit route stays `/thoughts/:id/edit`.
- **Card tap.** `ThoughtRow` gains `onOpen`; the `InkWell`'s `onTap` calls it and it is no longer hidden from assistive tools, so the card reads as a button. The ellipsis button sits on top and keeps its own tap (TL-026). The list pushes `/thoughts/$id`.
- **`ThoughtQuoteCard`** in `features/thoughts/widgets`: the grey container (`surfaceContainerHighest`, 12 radius) with the situation, the anxious thought and `formatThoughtDate(happenedAt)`. It takes a `ThoughtSummary`. The Detective form replaces its inline block with it and so gains the date line.
- **`RatingHistoryCard`** in `features/thoughts/widgets`: an outlined card with the value in `titleLarge` and `formatThoughtDate(createdAt)` beside it. No "/10", no labels.
- **Detail layout.** App bar "Thought" with `EditIconButton` then `DeleteIconButton` in `actions`. Body: `ThoughtQuoteCard`, then a row with "Belief ratings" and a right-aligned `FilledButton.tonal` "Rescore" (48dp), then the history from `ratingHistoryProvider`. Rescore calls `showRescoreDialog`; the streams update the page.
- **Leaving when the thought is gone.** Like the edit screen, the detail listens to `thoughtProvider` and calls `popOrGo(context, '/thoughts')` when it turns null. Deleting from an edit screen opened from the detail closes the edit screen, then the detail, landing on the list (TD-012).
- **Shared edit icon.** `lib/shared/edit_action.dart` holds `editIcon` (`Icons.edit_outlined`) and `EditIconButton`, mirroring `delete_action.dart`. The card menu's Edit item uses `editIcon`.
- **One delete helper.** `confirmAndDeleteThought(BuildContext, WidgetRef, int id)` in `features/thoughts/widgets/delete_thought.dart` runs `confirmDelete` with the existing wording, then `deleteThought`, and returns whether it deleted. The list, the edit screen and the detail all call it, so their confirmations cannot drift (DA-007).
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [Making the card tappable again changes earlier tests] → the "tapping a card opens nothing" test is replaced by TL-024 and TL-026 tests.
- [Two screens closing on one delete] → covered by a test that opens detail, edit, deletes, and lands on the list.
- [The Detective form's grey card now shows a date] → its tests check the text it shows; the date is a new line, not a change to existing ones.
