---
status: done
depends_on: [T001, T002]
---

# Design

## Context

A Detective can be saved and edited, but once saved it only goes away when its thought is deleted. `ExerciseRecordsDao` (T001) saves, reads and watches records but cannot delete one, and `DetectiveFormScreen` (T002) has no Delete. The thought detail already shows the pattern to copy: a confirmation `AlertDialog`, then leaving the screen. Behavior is in the `detective-exercise` spec (DE-021 to DE-028); motivation is in `proposal.md`.

## Goals / Non-Goals

**Goals:**
- Delete one thought's Detective from its form, after a confirmation.
- Leave the thought, its belief ratings and other exercise records alone.

**Non-Goals:**
- No undo, no bin and no history; delete is final, as the confirmation says.
- No delete from the picker or the Thoughts area, and no bulk delete.

## Decisions

- **Data.** `ExerciseRecordsDao.deleteRecord(thoughtId, exercise)` deletes the row for that pair only. Nothing else references an exercise record, so no other table is touched. Alternative: save an empty record; rejected because the picker's "done" mark and the empty form (DE-027, DE-028) rely on the record not existing.
- **Delete action.** An `IconButton` with `Icons.delete_outline` and the tooltip "Delete Detective" in the form's app bar, shown only when a record exists. `DetectiveFormScreen` already watches `detectiveRecordProvider`; it passes `hasSavedRecord` (record is not null) into the form. The form's text fields are still built once from the saved values, so the record stream emptying during the close does not reset anything.
- **Confirmation.** `AlertDialog` like the thought detail's: title "Delete this Detective?", content "Its clues and realistic thought are deleted. The thought stays. This cannot be undone.", buttons Cancel and Delete. Cancel closes only the dialog; the form keeps whatever the user had typed.
- **After deleting.** Call the DAO, then `popOrGo(context, '/exercises/detective/pick')`. The form is pushed from the picker, so this normally just goes back to it, where the mark has gone because `detectiveDoneIdsProvider` is a stream. Unsaved edits are discarded with the form. The fallback keeps a form opened by path from stranding the user.
- **Deleted from elsewhere while open** is not handled specially: Save would simply create the record again.
- **Accessibility:** the icon button keeps the 48dp target and its tooltip is its accessible name.
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [Accidental delete] → confirmation naming what is lost, and Cancel as the safe default.
- [Delete icon next to Back in a narrow app bar] → it sits in `actions`, on the far side from Back.
- [Widget tests with a dialog and Drift streams] → follow the existing `ThoughtsTestApp` pattern: real in-memory database through `tester.runAsync`, fixed fake time, unmount then pump before closing.
