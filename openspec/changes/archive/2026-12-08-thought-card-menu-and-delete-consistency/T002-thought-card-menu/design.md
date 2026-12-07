---
status: done
depends_on: [T001]
---

# Design

## Context

`ThoughtRow` is a whole-card `InkWell` that opens `/thoughts/:id`, the detail screen, which offers Edit and a red Delete button. The edit form lives at `/thoughts/:id/edit` and returns to the detail when saved. `ThoughtRow` cuts the situation to one line and the thought to two, shows the rating with a `psychology_outlined` icon in `bodyMedium`, and wraps everything in a `Semantics` button with `excludeSemantics: true`. `ThoughtForm.edit` shows a Cancel text button at the top right. T001 provides `DeleteIconButton`, `deleteIcon` and `confirmDelete`. Behavior is in the `thought-list`, `thought-capture` and `delete-actions` specs.

## Goals / Non-Goals

**Goals:**
- Cards that are not buttons, show their text in full, and carry an actions menu.
- An edit page with the trash icon, full-width Save, and Save returning to the list.
- The detail screen, its route and its tests gone.

**Non-Goals:**
- Rescore does nothing yet, and no Rescore screen.
- No change to the capture form, the rating picker or the data layer.

## Decisions

- **Card layout.** `ThoughtRow` keeps `Card.outlined` and puts a `Row` inside: the existing `Column` of texts in an `Expanded`, and the menu button at the top right. The right padding is reduced so the 48dp button does not push the text far from the edge. The situation and anxious thought lose `maxLines` and `overflow`; the list is already a scrolling `ListView`, so tall cards are fine. The rating is `Text('Belief rating: N/10')` in `bodyLarge` with the primary color, with no icon; `thoughtRatingIcon` is deleted.
- **Not a button.** The `InkWell` stays only for the ripple, with an empty `onTap` and `excludeFromSemantics: true`, so assistive tools do not announce a tap action that does nothing. The old `Semantics(button: true, excludeSemantics: true)` wrapper is replaced by a `Semantics` label on the text column only. It must not exclude the menu button, which has to stay reachable for screen readers. Alternative: no `InkWell` at all; rejected because the user asked for the ripple.
- **Menu.** A `PopupMenuButton<ThoughtAction>` (enum `edit`, `rescore`, `delete`) with `Icons.more_vert`, `iconSize: 20`, tooltip "Thought actions". Its default `IconButton` keeps the 48dp touch target (TL-021) while the glyph looks small. Items in order: Edit with `Icons.edit_outlined`, Rescore with `Icons.psychology_outlined`, Delete with the shared `deleteIcon`. `onSelected` is called after the menu closes, so the delete confirmation opens cleanly. Alternative: `Icons.more_horiz`; the vertical one is the Material default for a card menu and reads fine at 20.
- **Callbacks, not routing, in the row.** `ThoughtRow` takes `thought`, `onEdit`, `onRescore` and `onDelete`. `ThoughtsScreen` wires `onEdit` to `context.push('/thoughts/${id}/edit')`, `onRescore` to an empty function, and `onDelete` to `confirmDelete(...)` then `deleteThought`. The widget stays dumb and testable.
- **Thought delete wording** is shared by both entry points: title "Delete this thought?", message "Its ratings and exercise records are deleted too. This cannot be undone." (the old text only mentioned ratings; exercise records cascade with the thought). The wording lives in one function in `lib/features/thoughts/logic/` or beside the screens so the menu and the edit page cannot drift (DA-007).
- **Edit form.** `ThoughtForm.edit` drops `onCancel` and shows `DeleteIconButton` in its app-bar actions in place of Cancel; it takes an `onDelete` callback. `ThoughtForm.create` is untouched and keeps its Cancel. Leaving without saving is the back arrow. Save stays `FilledButton` with `Size.fromHeight(48)` in a stretched column, which is full width (TC-019); a test now asserts it.
- **Edit screen.** `EditThoughtScreen` saves, then `popOrGo(context, '/thoughts')`, since it is pushed from the list. Delete runs `confirmDelete` then `deleteThought`; the screen's existing listener closes it when the thought stream turns null, landing on the list (TC-021).
- **Removals.** Delete `thought_detail_screen.dart`, its `/thoughts/:id` route and import in `router.dart`, and `thought_detail_test.dart`. The edit route and its path stay. Detail-only tests and helpers go with it; anything still useful (the unknown-thought case) already exists for the edit screen.
- **Tests move, not vanish.** TC-012 and TC-013 move to the card menu tests, TC-021 and TC-022 to the edit screen tests, the TL-001 icon assertion flips, TL-003's two-line test becomes TL-013's full-text test, and the "detail also shows the situation" test is dropped with TL-009.
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [Very long text makes a card taller than the screen] → the list scrolls; acceptable and what was asked for.
- [A tappable-looking ripple on a card that does nothing] → this is the requested look; the ellipsis is the only affordance, and nothing opens on tap (TL-015).
- [`PopupMenuButton` swallows taps and tests need the menu open] → widget tests tap the button, settle with fixed fake time, then tap the item by its label.
- [The menu's `onSelected` runs after pop, so a `BuildContext` can be stale] → use the screen's `context` captured before the menu and check `mounted` after `confirmDelete`.
- [Removing the detail route breaks deep links or stale tests] → search for every reference (`ThoughtDetailScreen`, `/thoughts/$id` pushes, `thoughtRatingIcon`) before deleting, and finish with the full suite and analyzer.
