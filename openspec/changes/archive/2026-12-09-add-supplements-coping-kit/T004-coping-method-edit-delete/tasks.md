# Tasks

## 1. Menu, edit and delete

- [x] 1.1 [refactor] Move `_MenuLabel` from `thought_row.dart` to `lib/shared/menu_label.dart` and use it there; verify `flutter analyze` is clean and the existing thought card menu tests still pass
- [x] 1.2 [feat] Add the ellipsis menu to `coping_method_card.dart` with Edit and Delete as in the design, matching the mockup frame "card ellipsis menu"; verify `flutter analyze` is clean
- [x] 1.3 [feat] Wire Edit to the dialog with heading "Edit coping method" and `updateItem`, and Delete to `confirmDelete` and `deleteItem`; verify the tests in 1.4 pass
- [x] 1.4 [test] Add widget tests under `test/features/supplements/`: the menu opens with Edit and Delete and the trash icon beside Delete, Edit opens the dialog titled Edit coping method with the name and details filled in, saving a changed detail updates the card, an edited older method keeps its place, clearing the name shows the message and changes nothing, cancelling an edit changes nothing, Delete asks first naming the method and nothing is deleted before the user confirms, cancelling keeps it, confirming removes it, deleting the only method shows the empty message, deleting a thought leaves the kit alone, and the menu button is at least 48 by 48 and named Coping method actions; verify the tests pass (covers CK-019, CK-020, CK-021, CK-022, CK-023, CK-024, CK-025, CK-026, CK-027, CK-028, CK-029, CK-030, CK-031, CK-032)
- [x] 1.5 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass and run `flutter build apk --debug`; verify it builds

## Workflow follow-up

- Archive the change once all four tickets are done; GLOSSARY.md and ARCHITECTURE.md are updated at archive through `/domain-expert` and `/architect`, never by a task.
