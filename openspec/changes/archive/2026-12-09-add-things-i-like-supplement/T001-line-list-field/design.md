---
status: done
depends_on: []
---

# Design

## Context

`ClueListField` (`lib/features/exercises/widgets/clue_list_field.dart`) holds a list of text rows (a controller and a key each), always keeps at least one row, reports every text through `onChanged` (including once after the first frame), and builds its labels from the word "clue": the field label `<title>, clue <n>`, the remove tooltip `Remove clue <n> from <title>` and the button `Add a clue`. Only the Detective form uses it. See proposal.md - Why, and the mockup frame "Edit things I like".

## Goals / Non-Goals

**Goals:**
- A shared line-list field with its wording and a maximum as parameters, with `ClueListField` unchanged for the user.

**Non-Goals:**
- No reordering, no drag handles and no per-row delete confirmation.

## Decisions

- **Shared widget**: `lib/shared/line_list_field.dart`, `LineListField(title, initial, onChanged, itemLabel, removeTooltip, addLabel, maxItems)`, moved out of `ClueListField` with its behaviour unchanged: rows with keys and controllers, one empty row when `initial` is empty, a report after the first frame and on every change, multi-line fields that grow. `itemLabel` and `removeTooltip` are `String Function(int number)`. Rationale: `shared/` is for what two features use, and the same move was made for the card and the intro page.
- **The maximum**: with `maxItems` set, the Add button is disabled (`onPressed: null`) when the rows reach it, enabled again when one is removed, and a small "n of <max>" caption sits at the right of the button row. The count is rows, blanks included, because blanks are only dropped on Save. With `maxItems` null nothing changes, which is how Detective keeps working.
- **`ClueListField` stays as a thin wrapper**: it passes `'<title>, clue <n>'`, `'Remove clue <n> from <title>'` and `'Add a clue'` and no maximum, so the Detective form and its tests are untouched.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [Moving the field could change Detective] → The existing Detective form tests (DE-005, DE-007, DE-008, DE-011) run unchanged as the check.
- [A disabled Add button with no explanation] → The "n of <max>" caption says why.
