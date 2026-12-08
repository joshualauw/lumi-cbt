# Proposal

## Why

The user wants to mark how much attention each thought deserves, so the list shows at a glance which ones matter most. The book's Hierarchy ranking exercise is dropped in favor of a plain per-thought Priority (see GLOSSARY.md, term Priority).

## What Changes

- A thought gets a **Priority**: Low, Medium or High. It is required at capture, edited in place from the edit form, and has no history.
- The new-thought form (Thoughts area and the exercise picker share it) and the edit form show three boxes side by side, Low, Medium and High, under the sentence "How much attention does this thought deserve?". The chosen box gets a green border and highlighted text. Nothing is chosen at first.
- Each thought card shows a small flag below its ellipsis menu: soft red for High, soft yellow for Medium, soft blue for Low. The flag shape is the same for all three. A screen reader hears "Priority high", "Priority medium" or "Priority low" as part of the card.
- Thoughts saved before this change have no priority and show no flag. Their edit form asks for a choice before it saves.
- The thought detail does **not** show priority (kept out on purpose, the user has later plans for it).
- The list stays newest first by when it happened. There is no sorting or filtering by priority.
- Hierarchy ranking was never built, so nothing is removed from the app.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `thought-capture`: adds the Priority requirement (required at capture, also in the exercise picker's new-thought form) and changes the edit requirement so the edit form shows and changes priority.
- `thought-list`: the card shows the priority flag; the list order ignores priority.
- `thought-detail`: the detail does not show priority.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | priority-on-thoughts | — | Store a priority per thought (migration), the three-box picker in the capture and edit forms, and the required rule |
| T002 | priority-flag-on-card | T001 | The colored flag and its screen-reader label on the thought card; detail and list order stay unchanged |

## Impact

- Code: `lib/db` (thoughts table, DAO, migration v4 to v5, `drift_schemas` snapshot, generated files), `lib/features/thoughts` (validation, form body, new picker and flag widgets, card), `lib/theme` (muted flag colors).
- Tests: DAO, migration, validation, widget tests for the picker, the card and the detail.
- Existing data: saved thoughts keep working; their priority is empty until the user sets it.
- GLOSSARY.md: already updated (term Priority and the Thought capture row, Hierarchy ranking removed). The archive step needs no further glossary change.
- ARCHITECTURE.md: no change expected. The flag colors are provisional tokens in `lib/theme/`, which the UI section already allows.
- Out of scope: sorting or filtering by priority, showing priority on the detail, in the exercise picker's dropdown or anywhere else, dark theme, a default priority.
