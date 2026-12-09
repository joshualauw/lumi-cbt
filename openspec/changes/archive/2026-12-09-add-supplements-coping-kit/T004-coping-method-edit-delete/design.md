---
status: done
depends_on: [T003]
---

# Design

## Context

`ThoughtRow` has an ellipsis `PopupMenuButton` (Edit, Rescore, Delete) positioned at the card's top right, with a private `_MenuLabel` (icon and text). `shared/edit_action.dart` has `editIcon` and `shared/delete_action.dart` has `deleteIcon` and `confirmDelete(context, title, message)`, which returns true only on Delete. After T003 the dialog already takes a heading and an initial value. See the specs `coping-kit` and `delete-actions`, and the mockup frames "card ellipsis menu", "Edit coping method dialog" and "Delete confirmation".

## Goals / Non-Goals

**Goals:**
- Edit and Delete from each card's menu, using the shared icons and confirmation.

**Non-Goals:**
- No undo, no multi-select and no reordering.

## Decisions

- **Menu**: `CopingMethodCard` becomes a `Stack` like `ThoughtRow`: the text padded 48 on the right, and a `PopupMenuButton` at the top right with tooltip "Coping method actions", `Icons.more_vert`, and the items Edit (`editIcon`) and Delete (`deleteIcon`). Rationale: the same pattern the user already knows from thought cards, and the 48 by 48 target (CK-019, CK-025, CK-031).
- **Shared menu label**: the private `_MenuLabel` in `thought_row.dart` moves to `lib/shared/menu_label.dart` and both cards use it, since two features now share it.
- **Edit**: opens `showCopingMethodDialog` with heading "Edit coping method" and the method's name and details; a result goes to `updateItem(id, name, details)`, which keeps the created time, so the card keeps its place (CK-021, CK-022). Cancel changes nothing (CK-024).
- **Delete**: `confirmDelete` with the title "Delete coping method?" and the message "“<name>” will be deleted. This cannot be undone.", then `deleteItem(id)`; the last delete shows the empty message through the stream (CK-026 to CK-029). The trash icon beside Delete is the shared one, as `delete-actions` requires.
- **Spoken card**: the menu button is outside the card's spoken node, so the card still reads the name then the details (CK-033).
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [Moving `_MenuLabel` touches the thought card] → Its existing menu tests run unchanged as the check.
- [A long name in the confirmation] → The dialog text wraps.
