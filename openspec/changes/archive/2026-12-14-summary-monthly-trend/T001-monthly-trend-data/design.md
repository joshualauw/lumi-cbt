---
status: done
depends_on: []
---

# Design

## Context

Simplifies Summary's period math, aggregation models, and Riverpod providers to a single month-scoped model (`SummaryMonth`) with native metric scores (`Mood`: `0–5`; `Sleep` / `Movement` / `Eating`: `1–3`) across all `28–31` days of the selected month.

## Goals / Non-Goals

**Goals:**
- Remove `SummaryWeek`, `selectedSummaryWeekProvider`, `MoodWeekTrend`, `weekMoodTrendProvider`, and all normalization formulas (`0.0 / 2.5 / 5.0`).
- Keep `SummaryMonth` in `lib/features/summary/logic/summary_period.dart` (`previous()`, `next()`, `isCurrentMonth(today)`, `startKey`, `endKey`, `daysInMonth`, `label`).
- Combine monthly trend series and monthly counts/averages into a single `MoodMonthSummary` (or `MoodMonthStats` + `MoodMonthTrend`) built in one pass from the month's `DiaryEntry` and `DailyBasicsLog` lists:
  - Daily lists of length `daysInMonth(year, month)` for each metric's native score (`int?` — `0..5` for Mood; `1..3` for SleepBucket, MovementLevel, EatingQuality).
  - Month-scoped counts and averages (`Mood`: `0–5`, Basics: `1–3`).
- Expose `monthMoodSummaryProvider(SummaryMonth)` in `lib/features/summary/providers/summary_providers.dart`.

**Non-Goals:**
- Any Drift DAO or schema changes (`watchRange` already serves the month bounds cleanly).
- Any UI or chart rendering (handled in T002).

## Decisions

1. **Native integer series in `MoodMonthSummary`**:
   - Store `List<int?>` of length `daysInMonth` for `moodScores` (`0..5`), `sleepScores` (`1..3`), `movementScores` (`1..3`), and `eatingScores` (`1..3`).
   - Zero normalization math: `Mood` uses `mood.value` (`0..5`); `Sleep` uses `SleepBucket.fromHours(h).score` (`1..3`); `Movement` uses `movement.index + 1` (`1..3`); `Eating` uses `eating.index + 1` (`1..3`).
   - Notes-only `DailyBasicsLog` rows leave all three Daily basics scores `null` for that day and do not flip `hasAnyData`.

2. **Single combined provider (`monthMoodSummaryProvider`)**:
   - Replaces separate `monthMoodStatsProvider` + `weekMoodTrendProvider` with one `Provider.family<AsyncValue<MoodMonthSummary>, SummaryMonth>`, eliminating duplicate stream subscriptions.
