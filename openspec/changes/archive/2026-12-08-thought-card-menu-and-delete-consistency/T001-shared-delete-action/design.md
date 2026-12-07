---
status: done
depends_on: []
---

# Design

## Context

Two features already delete things, each with its own code. The Detective form (`detective_form_screen.dart`) has an app-bar trash `IconButton` and an inline `AlertDialog`; the thought detail screen has a red outlined button and a near-identical dialog. A third screen (the edit page) is about to need the same. `lib/shared/` holds one file today (`navigation.dart`). Behavior is in the `delete-actions` spec; motivation is in `proposal.md`.

## Goals / Non-Goals

**Goals:**
- One trash icon button, one trash icon constant and one confirmation, so the rule lives in one place.
- The Detective form uses them instead of its own copies, with no change in behavior (DE-021 to DE-028 keep passing).

**Non-Goals:**
- No thought changes here; the thought screens switch to the helper in T002.
- No new delete, no undo, no delete color or theming beyond what exists.

## Decisions

- **One file** `lib/shared/delete_action.dart`, as `ARCHITECTURE.md` puts helpers used by two or more features under `shared/`. It holds:
  - `const IconData deleteIcon = Icons.delete_outline;`, used by the app-bar button and by any menu item, so the icon cannot drift.
  - `DeleteIconButton({required String tooltip, required VoidCallback? onPressed})`, an `IconButton` with `deleteIcon`. It is built for `AppBar.actions`, which places it at the top right. The tooltip is its accessible name and is passed by each screen (for example "Delete Detective").
  - `Future<bool> confirmDelete(BuildContext context, {required String title, required String message})`, an `AlertDialog` with Cancel and Delete that returns true only on Delete. A dismissed dialog counts as Cancel.
- **The confirmation is the thought detail's, kept as is:** plain `TextButton`s, Cancel first, Delete second. It already matches what the Detective form does, so nothing visible changes. Alternative: a red Delete button; rejected as a style change the user did not ask for.
- **Callers keep their own wording** (title and message name what is deleted); the helper owns the shape: title, message, Cancel, Delete. This keeps DA-007, "same delete, same confirmation", true because each delete passes the same strings from both entry points.
- **Detective form change:** replace its inline `showDialog` with `confirmDelete` and its `IconButton` with `DeleteIconButton`, keeping the "Delete Detective" tooltip and the `_saving` guard. The deletion itself and `popOrGo(context, '/exercises/detective/pick')` stay.
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [A shared helper tempts later screens to bypass it] → the `delete-actions` spec is the rule; reviewers and tests check for the trash icon and the confirmation, not for the helper.
- [Refactoring the Detective form could break its delete tests] → they run unchanged as the check; DE-021 to DE-025, DE-027 and DE-028 must still pass.
- [The dialog uses `Navigator.pop` with the dialog's own context] → keep that exact pattern; popping the screen's context would close the screen instead.
