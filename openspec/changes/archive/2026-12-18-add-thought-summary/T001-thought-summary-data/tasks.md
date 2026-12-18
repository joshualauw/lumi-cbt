# Tasks

## 1. Selection State and Month Jump

- [x] 1.1 [feat] Add `SummaryType` with `selectedSummaryTypeProvider`, `selectedSummaryThoughtIdProvider` and `chosenSummaryThoughtProvider` (first thought in `applyThoughtListQuery` Priority order when none or a missing id is selected), and add `goTo(SummaryMonth)` to `SelectedSummaryMonthNotifier` in `lib/features/summary/providers/summary_providers.dart` — verify `flutter analyze` passes
- [x] 1.2 [test] Update `test/features/summary/providers/summary_providers_test.dart` for the default type, the default chosen thought, fallback after the chosen thought is deleted, the type and thought kept across reads, the month kept across type changes, and `goTo` never passing the current month — verify `flutter test test/features/summary/providers/` passes (covers SU-053, SU-054, TS-003, TS-004, TS-005, TS-006, TS-009)

## 2. Monthly Belief and Exposure Model

- [x] 2.1 [feat] Add `ExposureBucket` (`veryRough`, `rough`, `mixed`, `good`, `great` with `label`, `rangeHint`, `fromScore`) in `lib/features/summary/logic/exposure_bucket.dart` — verify `flutter analyze` passes
- [x] 2.2 [feat] Add `buildThoughtMonthSummary` and `ThoughtMonthSummary` in `lib/features/summary/logic/thought_summary.dart`: per-day last Belief rating by local day (legacy 0 as 1), per-day Exposure score, `BeliefBand` and `ExposureBucket` counts, averages, `hasBelief`, `hasExposure` and `latestActivity` over all rows — verify `flutter analyze` passes
- [x] 2.3 [test] Add `test/features/summary/logic/exposure_bucket_test.dart` and `test/features/summary/logic/thought_summary_test.dart` for bucket edges, last-of-day rating including 23:59 and 00:01, capture day, legacy zero, other months excluded, band and bucket counts, averages with 2 decimals, empty months and latest activity — verify `flutter test test/features/summary/logic/` passes (covers TS-018, TS-019, TS-020, TS-021, TS-022, TS-023, TS-024, TS-025, TS-026, TS-027, TS-030, TS-031, TS-032, TS-034, TS-035, TS-037, TS-038)
- [x] 2.4 [feat] Add `thoughtMonthSummaryProvider` (family on thought id and `SummaryMonth`) combining `ratingHistoryProvider` and `exposuresForThoughtProvider`, and `showThoughtInSummary(ref, thoughtId)` that sets the type, thought and current month — verify `flutter analyze` passes
- [x] 2.5 [test] Add provider tests for `thoughtMonthSummaryProvider` live updates on a rescore, a new Exposure and a deleted Exposure, and for `showThoughtInSummary` — verify `flutter test test/features/summary/providers/` passes (covers TS-043, TS-044, TS-045, TD-084)

## Workflow follow-up

- Run `flutter analyze` and the Summary and Thoughts test folders before starting T002.

