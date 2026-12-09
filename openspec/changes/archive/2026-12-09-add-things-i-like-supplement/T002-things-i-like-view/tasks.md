# Tasks

## 1. Data and catalog

- [x] 1.1 [feat] Add `SupplementKeys.thingsILike`, the `newestFirst` option on `watchItems` (default true), `thingsILikeProvider` and `logic/things_i_like.dart` with `thingsILikeMax`; verify `flutter analyze` is clean
- [x] 1.2 [test] Update `test/db/supplement_items_dao_test.dart`: `newestFirst: false` lists oldest first with ties by id and the default is still newest first; verify the tests pass (covers TI-003)
- [x] 1.3 [feat] Add the Things I like about myself entry to `supplement_catalog.dart` after the Coping kit, with the text in the design; verify `flutter analyze` is clean
- [x] 1.4 [test] Update `test/features/supplements/screens/supplements_flow_test.dart`: the Supplements list shows a second card with the heart outline icon, the name and the hint Up to 10 things you like about yourself after the Coping kit card, tapping it opens an intro that says it holds up to ten lines and has Open, Open shows the Things I like screen, and the intro is shown again when lines exist; verify the tests pass (covers SL-013, SL-014, SL-015, SL-016, SL-017)

## 2. View screen

- [x] 2.1 [feat] Create `screens/things_i_like_screen.dart` as in the design: title and back arrow, nothing while loading, the empty message, otherwise "n of 10" and the numbered rows with full text (number column 24 wide, 4 gap, 8 vertical padding), matching the mockup frames "Things I like with lines" and "Things I like, nothing written"; verify `flutter analyze` is clean
- [x] 2.2 [test] Add `test/features/supplements/screens/things_i_like_screen_test.dart`: the title and back arrow, ten numbered rows with the written ones filled and the rest showing only their numbers, lines in the order written, the counter, a long line shown in full with no ellipsis, tapping a row changes nothing, the empty message with no numbered rows when nothing is written, twelve stored lines all shown, and each row read as its number and text; verify the tests pass (covers TI-001, TI-002, TI-003, TI-004, TI-005, TI-006, TI-007, TI-022)
- [x] 2.3 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass

## Workflow follow-up

- Archive the change once all four tickets are done; GLOSSARY.md is updated at archive through `/domain-expert`, never by a task.
