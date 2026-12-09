# Tasks

## 1. Delete flow

- [x] 1.1 [feat] Add `BackupDao.deleteAll()` deleting exercise records, belief ratings and thoughts in one transaction and run `dart run build_runner build`; verify the generated files are updated and `flutter analyze` is clean
- [x] 1.2 [test] Add DAO tests with an in-memory database: all three tables are empty afterwards, it works on empty tables, and a failure partway leaves everything in place; verify the tests pass (covers DV-007, DV-008, DV-009)
- [x] 1.3 [feat] Add `deleteEverything()` to `StorageActions` and wire the Delete everything tile: `confirmDelete` titled Delete everything? with the message from the design, then the delete, then Everything deleted or Could not delete everything, matching the mockup frames "Confirmation modal for Delete everything" and "Messages after a delete"; verify the tests in 1.4 pass
- [x] 1.4 [test] Add widget tests under `test/features/settings/`: the modal appears and nothing is deleted yet, it says what is deleted, that it cannot be undone, Cancel, tapping outside and Back change nothing, Delete empties the Thoughts list and every exercise record and shows Everything deleted on Settings, deleting with nothing recorded works, a failing delete keeps everything and shows Could not delete everything; verify the tests pass (covers DV-001, DV-002, DV-003, DV-004, DV-005, DV-006, DV-007, DV-008, DV-009)
- [x] 1.5 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass and that the existing delete scenarios (DA-004, DA-005, DA-006, DA-007) still pass (covers DA-004, DA-005, DA-006, DA-007)

## Workflow follow-up

- Archive the change once all four tickets are done; foundation docs are updated at archive through `/domain-expert` and `/architect`.
