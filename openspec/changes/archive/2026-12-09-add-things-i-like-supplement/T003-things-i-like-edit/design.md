---
status: done
depends_on: [T002]
---

# Design

## Context

After T002 the view shows the lines read only, with no way to write. T001 gave `LineListField` with a maximum. `EditIconButton` (`shared/edit_action.dart`) is the app-bar pencil used on the thought detail. The Detective form saves a clue list as a whole with a Save button and drops blank lines in pure Dart. `popOrGo` returns from a pushed screen. See the spec `things-i-like` and the mockup frames "Edit things I like" and "Edit at ten".

## Goals / Non-Goals

**Goals:**
- A separate edit screen on the shared field, a save that keeps the written order, and the limit of ten.

**Non-Goals:**
- No reordering, no per-line delete confirmation and no unsaved-changes prompt (leaving discards, as in Detective).

## Decisions

- **Edit route**: `SupplementInfo` gets an optional `editBuilder` and an `editRoute` of `<openRoute>/edit`; the router registers it only when `editBuilder` is set, so the Coping kit is unaffected.
- **Entry points**: the view screen's app bar gets `EditIconButton(tooltip: 'Edit things I like')`, and the empty state gets a Start writing `FilledButton` on its own line, centered, 24 below the message (not inline with it); both push the edit route (TI-001, TI-008, TI-025).
- **Edit screen**: `ThingsILikeEditScreen` (a `ConsumerStatefulWidget`) titled "Edit things I like". It reads the saved lines once through `thingsILikeProvider` (a spinner until they arrive) and builds the form from them, so later stream events cannot reset typed text. The form is a scroll view with a `LineListField` (`title: 'Things I like about myself'`, `itemLabel: 'Thing <n>'`, `removeTooltip: 'Remove thing <n>'`, `addLabel: 'Add a line'`, `maxItems: thingsILikeMax`) and a full-width Save button of at least 48 high.
- **Cleaning**: `cleanThingsILike(List<String>)` in `logic/things_i_like.dart` trims each text and drops blanks, keeping the order; it does not cap the count, so lines restored beyond ten are never silently dropped (TI-022). The limit is the field's: no Add beyond ten.
- **Save**: `SupplementItemsDao.replaceItems(supplement, titles, now)` deletes the supplement's rows and inserts the titles in order in one transaction, so the order (by created time, then id) is the order written and a failure changes nothing. Empty is allowed (TI-015). Then `popOrGo` back to the view (TI-012, TI-017). Leaving without Save writes nothing (TI-016).
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [Replacing rows gives every line a new id and created time] → Nothing else refers to these rows, and the order is what matters; the Coping kit's per-row edits are separate.
- [Typing 10 lines and going back loses them] → Same as Detective today; an unsaved-changes prompt is out of scope.
