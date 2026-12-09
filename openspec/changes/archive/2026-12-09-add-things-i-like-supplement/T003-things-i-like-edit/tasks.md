# Tasks

## 1. Saving

- [x] 1.1 [feat] Add `replaceItems(supplement, titles, now)` to `supplement_items_dao.dart` (delete the supplement's rows and insert the titles in order, in one transaction) and `cleanThingsILike` to `logic/things_i_like.dart`; verify `flutter analyze` is clean
- [x] 1.2 [test] Add DAO and logic tests: replace keeps the written order and other supplements' rows, an empty list clears the supplement, a failure partway changes nothing, and cleaning trims, drops blanks and keeps the order without capping; verify the tests pass (covers TI-013, TI-014, TI-015, TI-017)

## 2. Edit screen

- [x] 2.1 [feat] Add `editBuilder` and `editRoute` to `SupplementInfo` and register the edit route in `router.dart` only for entries that have one; verify `flutter analyze` is clean
- [x] 2.2 [feat] Create `screens/things_i_like_edit_screen.dart` as in the design with the shared field, the labels, the maximum of ten and Save, matching the mockup frames "Edit things I like" and "Edit at ten"; verify `flutter analyze` is clean
- [x] 2.3 [feat] Add the pencil to the view's app bar and the Start writing button to its empty state, both opening the edit screen; verify the tests in 2.4 pass
- [x] 2.4 [test] Add widget tests under `test/features/supplements/screens/`: the pencil is named Edit things I like and opens the edit screen with the saved lines filled in and numbered labels, Start writing opens it with one empty field, Add and the X work, saving shows the new lines in the order of the fields, blank lines are dropped and the rest trimmed, an empty list shows the empty message, going back without saving changes nothing, with ten fields Add is disabled and cannot add an eleventh, removing one enables it again, with nine it is enabled, ten fields save as ten lines and show 10 of 10, with twelve restored lines all twelve fields show and Add stays disabled, and the Add, Save and X buttons are at least 48 high; verify the tests pass (covers TI-001, TI-008, TI-009, TI-010, TI-011, TI-012, TI-013, TI-014, TI-015, TI-016, TI-017, TI-018, TI-019, TI-020, TI-021, TI-022, TI-023, TI-024, TI-025, TI-026)
- [x] 2.5 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass

## Workflow follow-up

- Archive the change once all four tickets are done; GLOSSARY.md is updated at archive through `/domain-expert`, never by a task.
