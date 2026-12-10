# Tasks

## 1. Cards open the screen

- [x] 1.1 [refactor] In `supplement_catalog.dart` rename `introRoute` to `basePath` (the prefix of `openRoute` and `editRoute`, so every URL stays the same), make `SupplementsScreen` push `supplement.openRoute`, and delete `SupplementIntroScreen` and its route in `lib/app/router.dart`; verify `flutter analyze` is clean and tapping a card opens the screen
- [x] 1.2 [test] Update `supplements_flow_test.dart`: tapping the Coping kit card and the Things I like about me card opens each screen directly, the card order, hint and look are unchanged, and the old intro and Open checks are gone; verify the tests pass (covers SL-001, SL-005, SL-013, SL-014, SL-015)

## 2. The info icon on the supplement screens

- [x] 2.1 [feat] Add `SupplementInfoButton(supplement)` in `lib/features/supplements/widgets/` (an `InfoIconButton` named "About" and the supplement's name that calls `showIntroSheet` with the catalog's name, icon, about, "You will keep" and its `holds`), put it in `actions` on the Coping kit screen and, ahead of the pencil, on the Things I like about me screen, and delete `lib/shared/intro_page.dart` with its test; build to the mockup and verify the title wraps to two lines beside the two icons
- [x] 2.2 [test] Icon and sheet tests: the icon is on the Coping kit and on Things I like about me, left of the pencil and also with nothing written, named About and the supplement's name; its sheet shows You will keep and what it holds and, for Things I like about me, says it holds up to ten lines; no icon on the Things I like about me edit screen or the Coping kit dialogs; the title is two lines at the normal size and nothing is cut off; verify the tests pass (covers IS-004, IS-005, IS-006, IS-008, IS-016, IS-017, IS-018)
