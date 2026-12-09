# Tasks

## 1. Shared field

- [x] 1.1 [refactor] Create `lib/shared/line_list_field.dart` from `ClueListField` with `itemLabel`, `removeTooltip`, `addLabel` and `maxItems` as in the design, and make `ClueListField` a thin wrapper with the clue wording; verify `flutter analyze` is clean and the existing Detective form tests still pass
- [x] 1.2 [test] Add `test/shared/line_list_field_test.dart`: one empty row at first, the initial lines filled in, Add adds a row, the X removes it, every change and the first frame are reported, with a maximum the Add button is disabled at that many rows and enabled again after a removal, the "n of max" caption shows, and labels and tooltips come from the parameters; verify the tests pass (covers TI-010, TI-011, TI-018, TI-019, TI-020, TI-023, TI-024)
- [x] 1.3 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass

## Workflow follow-up

- Archive the change once all four tickets are done; GLOSSARY.md is updated at archive through `/domain-expert`, never by a task.
