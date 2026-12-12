# Tasks

## 1. Diary Intro Sheet

- [x] 1.1 [feat] Add `InfoIconButton` (`About Diary`) to `DiaryScreen` app bar actions opening `showIntroSheet` with `Icons.menu_book_outlined`, `"Diary"`, about text, `"What's here"` section, and lines (frames `f1`, `f2`) — verify via `flutter test`
- [x] 1.2 [test] Add widget tests for Diary info icon (`48dp` target, tooltip `About Diary`) and intro sheet content/dismissal (covers IS-032, IS-035)

## 2. Thoughts Intro Sheet

- [x] 2.1 [feat] Add `InfoIconButton` (`About Thoughts`) to the right of the sort `IconButton` in `ThoughtSearchBar` opening `showIntroSheet` with `Icons.lightbulb_outline`, `"Thoughts"`, about text, `"What's here"` section, and lines (frames `f3`, `f4`) — verify via `flutter test`
- [x] 2.2 [test] Add widget tests verifying `About Thoughts` sits to the right of `Sort thoughts`, keeps `48dp` target, opens the Thoughts intro sheet, and preserves search/sort state (covers IS-033, IS-036)

## 3. Supplements Intro Sheet

- [x] 3.1 [feat] Add `InfoIconButton` (`About Supplements`) to `SupplementsScreen` app bar actions opening `showIntroSheet` with `Icons.spa_outlined`, `"Supplements"`, about text, and `"What's here"` with a single generic sentence (frames `f5`, `f6`) — verify via `flutter test`
- [x] 3.2 [test] Add widget tests for Supplements info icon (`48dp` target, tooltip `About Supplements`) and intro sheet content (including the single generic sentence under `"What's here"`) and dismissal (covers IS-034, IS-037)

## Workflow follow-up

- Delete throwaway `test/mockups/add-area-intro-sheets_mockup.dart` once UI tasks are implemented (keep `mockup.html` and `frames/*.png`).
- Run `flutter analyze` and full `flutter test` suite before `/opsx-archive`.
