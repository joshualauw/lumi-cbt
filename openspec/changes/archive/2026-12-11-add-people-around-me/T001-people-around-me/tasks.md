# Tasks

## 1. Domain Model, Catalog, and Providers

- [x] 1.1 [feat] Add `SupplementKeys.peopleAroundMe` (`lib/features/supplements/logic/supplement_keys.dart`), pure-Dart `PersonGroup` (`family`, `friends`, `work`, `community`, `others`), 1–5 `comfort` validation (`minComfortLevel = 1`, `maxComfortLevel = 5`), and `PersonDetails` JSON codec (`lib/features/supplements/logic/people_around_me.dart`), and `peopleAroundMeProvider` (`lib/features/supplements/providers/supplement_providers.dart`); verify `flutter analyze` passes
- [x] 1.2 [test] Add unit tests in `test/features/supplements/logic/people_around_me_test.dart` covering JSON encode/decode (1–5 comfort), fallback defaults for malformed/out-of-range JSON, and backup round-trip persistence; verify `flutter test` passes (covers PA-025, PA-026)

## 2. Supplements List, Grouped List Screen, and Form Screen

- [x] 2.1 [feat] Register `peopleAroundMeSupplement` after `thingsILikeSupplement` in `lib/features/supplements/widgets/supplement_catalog.dart` (icon `Icons.groups_outlined`, hint `"People in your life and how easy it feels to talk with them"`, intro sheet copy) and add `/supplements/people-around-me/open/add` and `/supplements/people-around-me/open/:id/edit` routes in `lib/app/router.dart`; verify `flutter analyze` passes
- [x] 2.2 [feat] Create `ComfortSlider` (`lib/features/supplements/widgets/comfort_slider.dart`), `PersonCard` (`lib/features/supplements/widgets/person_card.dart`), `PeopleAroundMeScreen` (`lib/features/supplements/screens/people_around_me_screen.dart`), and `PersonFormScreen` (`lib/features/supplements/screens/person_form_screen.dart`) implementing empty state, fixed-order group sections (`Family`, `Friends`, `Work`, `Community`, `Others`), `n/5` comfort pills (no word labels), 1–5 Comfort level slider (`Low` to `High`, starting unset), add/edit validation, and delete confirmation; verify `flutter analyze` passes
- [x] 2.3 [test] Update `test/features/supplements/screens/supplements_flow_test.dart` for the third card and add `test/features/supplements/screens/people_around_me_screen_test.dart` covering grouped display, empty state, 1–5 slider add/edit/delete flows, validation, and accessibility; verify `flutter test` passes (covers SL-016, SL-017, SL-018, PA-001, PA-002, PA-003, PA-004, PA-005, PA-006, PA-007, PA-008, PA-009, PA-010, PA-011, PA-012, PA-013, PA-014, PA-015, PA-016, PA-017, PA-018, PA-019, PA-020, PA-021, PA-022, PA-023, PA-024, PA-027, PA-028)

## 3. Verification

- [x] 3.1 [test] Run `flutter analyze` and full `flutter test` (including `test/theme/` guard tests) and verify zero issues and all tests pass (covers SL-016, PA-027)
