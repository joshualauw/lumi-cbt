# Tasks

## 1. Daily Basics Card Tonal Sub-Tiles

- [x] 1.1 [feat] Update `DailyBasicsCard` in `lib/features/diary/widgets/daily_basics_card.dart` matching mockup frame `f1`: remove both `Divider` widgets and wrap each `_BasicRow` (Sleep, Movement, Eating) in a borderless tonal container (`colorScheme.surfaceContainerLow`, 12px radius, `Spacing.md` padding) separated by `Spacing.sm`; verify with `flutter analyze`
- [x] 1.2 [test] Add a widget test in `test/features/diary/screens/daily_basics_card_test.dart` (or existing Daily basics card test file) confirming logged rows render inside tonal containers with no `Divider` between them; verify `flutter test test/features/diary/` passes (covers BA-032)

## 2. Exposures Card Tonal Sub-Tiles

- [x] 2.1 [feat] Update `ExposuresCard` in `lib/features/exposures/widgets/exposures_card.dart` matching mockup frame `f2`: remove `Divider` between rows and wrap each `_ExposureRow` in a borderless tonal container (`colorScheme.surfaceContainerLow`, 12px radius, `EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.xs, Spacing.md)`) separated by `Spacing.sm`, preserving all semantics and the 48x48 menu touch target; verify with `flutter analyze`
- [x] 2.2 [test] Add a widget test in `test/features/exposures/screens/diary_exposures_test.dart` confirming multiple exposure rows render inside tonal containers with no `Divider` between them; verify `flutter test test/features/exposures/` passes (covers EX-046)
- [x] 2.3 [feat] Update `_ExposureRow` in `lib/features/exposures/widgets/exposures_card.dart` matching updated mockup frame `f2`: place `ScorePill` (`n/10`) on a top row beside the 48x48 ellipsis menu above full-width situation, anxious thought, and note text, and wrap the tonal sub-tile in `Material` + `InkWell` calling `context.push('/thoughts/${exposure.thoughtId}')`; verify with `flutter analyze`
- [x] 2.4 [test] Update `test/features/exposures/screens/diary_exposures_test.dart` to verify the `n/10` badge sits above the situation/anxious thought and that tapping an exposure sub-tile opens its `ThoughtDetailScreen` and Back returns to Diary; verify `flutter test test/features/exposures/` passes (covers EX-046, EX-047)

## Workflow follow-up

- Delete the throwaway mockup script `test/mockups/diary_cards_tonal_subtiles_mockup.dart` before archiving (keep `mockup.html` and `frames/*.png`).
- Archive the change with `/opsx-archive` (no `GLOSSARY.md` or `ARCHITECTURE.md` update needed).
