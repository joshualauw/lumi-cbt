# Tasks

T001 is a revert of a styling experiment; it adds no spec behavior, so its tests carry no scenario codes. Nothing is committed unless the user asks.

## 1. Remove the text scale

- [x] 1.1 [refactor] In `lib/theme/app_theme.dart` remove `lumiTextScale`, the `typography:` override and the `flutter/foundation` import so `buildAppTheme()` is a plain Material 3 `ThemeData` with the seed color and the bottom bar theme again; verify a search of `lib/` and `test/` finds no `lumiTextScale` and `flutter analyze` passes
- [x] 1.2 [test] In `test/theme/app_theme_test.dart` remove the text-scale test and keep the Material 3, bottom bar and spacing tests; verify `flutter test test/theme` passes
