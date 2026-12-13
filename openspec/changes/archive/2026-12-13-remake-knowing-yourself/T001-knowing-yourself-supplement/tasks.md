# Tasks

## 1. Domain Model, Legacy Fallback, and Provider

- [x] 1.1 [feat] Add `KnowingYourselfCategory` (`good`, `neutral`, `bad`), `KnowingYourselfEntries`, and `cleanKnowingYourselfEntries` in `lib/features/supplements/logic/things_i_like.dart`, and place the legacy `details` fallback (`''` or unknown -> `good`) in `lib/features/supplements/legacy/knowing_yourself_legacy.dart` — verify `dart analyze` passes
- [x] 1.2 [feat] Update `thingsILikeProvider` in `lib/features/supplements/providers/supplement_providers.dart` to watch `SupplementKeys.thingsILike` (`newestFirst: false`) and group items into `KnowingYourselfEntries` — verify `dart analyze` passes
- [x] 1.3 [test] Add unit and backup round-trip tests in `test/features/supplements/logic/things_i_like_test.dart` and `test/features/settings/logic/backup_codec_test.dart` covering grouping, trimming, blank dropping, legacy uncategorized `things_i_like` defaulting to Good, and export/import round-trip (covers KY-006, KY-013, DB-032, DB-076)

## 2. Catalog Card, Intro Sheet, and Knowing Yourself Screens

- [x] 2.1 [feat] Update `thingsILikeSupplement` and `thingsILikeEditTitle` in `lib/features/supplements/widgets/supplement_catalog.dart` for Knowing yourself (`Icons.person_outline`, hint, about, holds) and `Edit knowing yourself` (`f1`, `f5`) — verify card and intro sheet render cleanly
- [x] 2.2 [feat] Update `ThingsILikeScreen` in `lib/features/supplements/screens/things_i_like_screen.dart` to show Knowing yourself empty state and read-only `Good`, `Neutral`, and `Bad` sections with plain outlined cards and muted `None written yet` (`f2`, `f3`) — verify no numbers or `n of 10` counter appear
- [x] 2.3 [feat] Update `ThingsILikeEditScreen` in `lib/features/supplements/screens/things_i_like_edit_screen.dart` to render three unlimited `LineListField` sections (`Good`, `Neutral`, `Bad`) and save atomically via `SupplementItemsDao.replaceEntries` (`f4`) — verify adding past 10 fields works and Save updates view
- [x] 2.4 [test] Update supplement, intro sheet, and delete-everything widget tests in `test/features/supplements/screens/` and `test/shared/` for Knowing yourself view, edit, accessibility labels/touch targets, Supplements card, intro sheet, and Delete everything (covers KY-001, KY-002, KY-003, KY-004, KY-005, KY-007, KY-008, KY-009, KY-010, KY-011, KY-012, KY-014, KY-015, KY-016, KY-017, SL-013, SL-014, SL-015, SL-016, SL-017, SL-018, IS-005, IS-008, IS-017, DV-011)

## Workflow follow-up

- Delete the throwaway `test/mockups/remake_knowing_yourself_mockup.dart` before archiving; keep `mockup.html` and `frames/*.png`.
- Run `flutter test` and `dart analyze` after final edits, then `/opsx-archive`.
