---
status: done
depends_on: [T002]
---

# Design

## Context

T001 drew the Delete everything tile, disabled. T002 added `BackupDao` (this ticket adds one method to it) and the `StorageActions` notifier with its busy flag. `shared/delete_action.dart` has `confirmDelete(context, title, message)`, an `AlertDialog` with Cancel and Delete that returns true only on Delete. See the `delete-everything` spec.

## Goals / Non-Goals

**Goals:**
- Delete everything asks with the shared delete confirmation, then removes every row in one step, with the messages in the mockup.

**Non-Goals:**
- No partial delete, no undo, no automatic export before deleting (Export sits on the same screen).

## Decisions

- **Confirmation**: reuse `confirmDelete` with the title "Delete everything?" and the short message "All thoughts, ratings and exercises will be deleted. This cannot be undone." Rationale: delete-actions says the same delete asks the same way, and the button already reads Delete (DV-001 to DV-004). No new dialog.
- **Delete**: `BackupDao.deleteAll()` deletes exercise records, ratings and thoughts in one `transaction` and returns nothing; any failure rolls back (DV-008). Alternative: relying on cascade from deleting `thoughts` only, rejected for clarity, since the explicit order is cheap and does not depend on the foreign-key pragma.
- **Controller**: `StorageActions.deleteEverything()` returns Everything deleted or Could not delete everything. The confirm step is a callback from the section, as for import.
- **Stay on Settings**: nothing navigates; Drift streams empty the Thoughts list (DV-005) and exercise records (DV-007) in place.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [An accidental tap wipes everything] → The modal and the error colour; no typing step, as agreed for a personal app.
- [Open detail screens refer to deleted thoughts] → They already close for a missing thought; Settings is the open screen.
