---
status: done
depends_on: []
---

# Design

## Context

This ticket lays the navigation, data-query, theme-color, pure-Dart aggregation, and Riverpod provider foundations for the **Summary** area (see `proposal.md` and `specs/`). Currently `AppShell` and `router.dart` host four branches (`/diary`, `/thoughts`, `/supplements`, `/settings`), and `DiaryEntriesDao` / `DailyBasicsDao` only expose single-day or month-level streams.

## Goals / Non-Goals

**Goals:**
- Add `/summary` as the fourth shell branch (`Diary`, `Thoughts`, `Supplements`, `Summary`, `Settings`), rendering an initial `SummaryScreen` shell until T002 completes the UI.
- Add `watchRange(String startDay, String endDay)` on `DiaryEntriesDao` and `DailyBasicsDao` using lexical `YYYY-MM-DD` bounds (matching existing `watchMonth` pattern).
- Define 4 calm, muted, theme-governed chart series colors in `lib/theme/summary_colors.dart` meeting >= 3:1 contrast on light and dark surfaces, registered in `test/theme/fixed_colors_contrast_test.dart`.
- Implement pure-Dart month/week window math (`summary_period.dart`) and Mood + Daily basics aggregation (`mood_summary.dart`) under `lib/features/summary/logic/`.
- Expose Riverpod providers under `lib/features/summary/providers/summary_providers.dart` combining month and week selection state with live Drift streams.

**Non-Goals:**
- Rendering the trend chart, day detail panel, or horizontal bar cards (handled in T002).
- Yearly aggregation (deferred past v1).
- Any Drift schema migration or backup format change.

## Decisions

1. **Shell branch order & icon**:
   - Insert `Summary` at index 3 in `AppShell` and `router.dart` (`Diary`, `Thoughts`, `Supplements`, `Summary`, `Settings`), using `Icons.insights_outlined` / `Icons.insights`.
   - Keep `initialLocation: '/diary'` unchanged.

2. **Lexical date-range queries on existing DAOs**:
   - Add `Stream<List<DiaryEntry>> watchRange(String startDay, String endDay)` to `DiaryEntriesDao` and `Stream<List<DailyBasicsLog>> watchRange(String startDay, String endDay)` to `DailyBasicsDao`, filtering `day.isBetweenValues(startDay, endDay)` ordered ascending by `day`.
   - Used for both month windows (`YYYY-MM-01`..`YYYY-MM-31`) and Monday–Sunday week windows (which often span two months or years).

3. **Month & within-month Monday–Sunday week math (`SummaryMonth` & `SummaryWeek`)**:
   - Follow `lib/features/diary/logic/month_grid.dart` (Monday first).
   - `SummaryMonth(int year, int month)`:
     - `previous()` / `next()` step by one calendar month.
     - `isCurrentMonth(DateTime today)` compares `(year, month)` to disable `Next month`.
     - `label` formats as `December 2026` (using `monthName` from `diary_day.dart`).
     - `weeks({DateTime? maxDay})`: returns all Monday–Sunday `SummaryWeek`s overlapping this month (4–6 weeks). When `maxDay` is provided (for the current month), weeks starting after `SummaryWeek.containing(maxDay).start` are excluded so `Next week` caps at the current week.
     - Default week when selecting a month: `SummaryWeek.containing(today)` if `isCurrentMonth(today)`, otherwise `weeks().first`.
   - `SummaryWeek(DateTime monday)`:
     - `start = monday`, `end = monday + 6 days`, `days` = 7 `DateTime` values.
     - Compact date-range label: same month (`8 – 14 Dec 2026`), cross-month (`30 Nov – 6 Dec 2026`), cross-year (`28 Dec 2026 – 3 Jan 2027`).

4. **Pure-Dart aggregation model (`MoodMonthStats` & `MoodWeekTrend`)**:
   - **Sleep bucketing (`SleepBucket`)**:
     - `good` (score 3, label `'Good'`, rangeHint `'7–9 h'`): `7.0 <= h <= 9.0`
     - `okay` (score 2, label `'Okay'`, rangeHint `'6–6.5, 9.5–10 h'`): `(6.0 <= h <= 6.5) || (9.5 <= h <= 10.0)`
     - `poor` (score 1, label `'Poor'`, rangeHint `'<6, >10 h'`): `h < 6.0 || h > 10.0`
   - **Weekly trend `0–5` Y-axis mapping (`MoodWeekTrend`)**:
     - Mood: `mood.value.toDouble()` (`0.0`, `1.0`, `2.0`, `3.0`, `4.0`, `5.0`).
     - Sleep: `(bucket.score - 1) * 2.5` (`0.0`, `2.5`, `5.0`).
     - Movement: `movement.index * 2.5` (`0.0`, `2.5`, `5.0`).
     - Eating: `eating.index * 2.5` (`0.0`, `2.5`, `5.0`).
     - `hasAnyData` is `true` iff at least one day in the 7-day window has a non-null metric value (notes-only `DailyBasicsLog` rows do not count).
   - **Monthly stats (`MoodMonthStats`)**:
     - Counts per category across all entries in the selected `SummaryMonth`.
     - Averages (`double?`, null when 0 logged days for that metric; dividing only by logged days):
       - Mood: `0–5` (`mood.value`, matching the trend Y-axis).
       - Sleep: `1–3` (`bucket.score`).
       - Movement: `1–3` (`movement.index + 1`).
       - Eating: `1–3` (`eating.index + 1`).
     - `hasAnyData` is `true` iff at least one entry in the month has a Mood, Sleep, Movement, or Eating value.

5. **Fixed chart series colors (`lib/theme/summary_colors.dart`)**:
   - Four muted, distinct colors meeting >= 3:1 contrast against light and dark `surface` and `surfaceContainerLow`:
     - `summaryMoodColor = Color(0xFF568C58)` (muted matte green)
     - `summarySleepColor = Color(0xFF5478B0)` (muted slate blue)
     - `summaryMovementColor = Color(0xFFB86A3C)` (muted warm terracotta)
     - `summaryEatingColor = Color(0xFF8E5EA2)` (muted plum)
   - Added to `test/theme/fixed_colors_contrast_test.dart`.
   - *Technical note for `ARCHITECTURE.md`*: No charting package added; charts use Flutter `CustomPainter` + Material 3 widgets and theme-governed fixed colors in `lib/theme/`.

6. **Riverpod providers**:
   - `summaryTodayProvider` (overridable `DateTime Function()` defaulting to `DateTime.now`).
   - `selectedSummaryMonthProvider` (`NotifierProvider` holding `SummaryMonth`, defaulting to current month).
   - `selectedSummaryWeekProvider` (`NotifierProvider` holding `SummaryWeek`, watching/resetting whenever `selectedSummaryMonthProvider` changes: current week for current month, first week for past months).
   - `monthMoodStatsProvider(SummaryMonth)` and `weekMoodTrendProvider(SummaryWeek)` combining DAO `watchRange` streams into `AsyncValue<MoodMonthStats>` and `AsyncValue<MoodWeekTrend>`.

## Risks / Trade-offs

- **5 bottom-bar items on narrow Android screens** -> Material 3 `NavigationBar` supports up to 5 destinations; verify in widget tests (`AN-017`) that all five labels fit without clipping and meet the 48dp height requirement.
- **Cross-month overlap in first/last week** -> Because the trend card queries `watchRange(week.startKey, week.endKey)` directly, a boundary week (e.g. `30 Nov – 6 Dec 2026`) renders its full Monday–Sunday continuity cleanly while monthly stats stay strictly within `December 2026`.
