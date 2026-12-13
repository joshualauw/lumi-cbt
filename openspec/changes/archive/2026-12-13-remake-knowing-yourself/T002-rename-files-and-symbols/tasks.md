# Tasks

## 1. Rename Files, Symbols, and Route Slug

- [x] 1.1 [refactor] Rename `things_i_like.dart`, `things_i_like_screen.dart`, and `things_i_like_edit_screen.dart` to `knowing_yourself*`, rename `ThingsILike*` / `thingsILike*` symbols and `SupplementKeys.thingsILike` -> `SupplementKeys.knowingYourself = 'things_i_like'`, and update `slug: 'knowing-yourself'` in `supplement_catalog.dart` — verify `dart analyze` passes
- [x] 1.2 [refactor] Rename `things_i_like_test.dart`, `things_i_like_screen_test.dart`, and `things_i_like_edit_test.dart` to `knowing_yourself*` and update imports, symbols, and `/supplements/knowing-yourself/...` routes across `test/` (behavior-preserving refactor; coverage verified in `T001` tests) — verify `flutter test` passes
