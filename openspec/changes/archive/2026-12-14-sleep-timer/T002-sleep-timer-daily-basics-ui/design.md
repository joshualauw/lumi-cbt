---
status: done
depends_on:
  - T001
---

# Design

## Context

Moves the live sleep timer (**Start sleep** / **Wake up** + **Cancel**) onto the top of `DiaryScreen` (`SleepTimerBar`) so it is 1-tap reachable and clearly scoped to *right now*, while keeping `DailyBasicsScreen`'s `SleepTracker` focused on manual **Bedtime** / **Wake up** time pickers and **Clear**.

## Goals / Non-Goals

**Goals:**
- Build `SleepTimerBar` (`lib/features/diary/widgets/sleep_timer_bar.dart`) placed at the top of `DiaryScreen`'s `ListView` (above `MonthCalendar`):
  - Idle (`activeStartMs == null`): compact tonal card showing `Sleep timer` and a `48dp+` **Start sleep** button.
  - Active (`activeStartMs != null`): compact tonal card showing `Sleeping since HH:mm` with `48dp+` **Wake up** (`FilledButton`) and **Cancel** (`OutlinedButton`) buttons.
- Wire **Start sleep**, **Cancel**, and **Wake up** directly in `SleepTimerBar`:
  - **Start sleep**: saves `sleep_timer_started_at = now` to `AppSettingsDao`.
  - **Cancel**: deletes `sleep_timer_started_at` without touching any `DailyBasics` row.
  - **Wake up**: deletes `sleep_timer_started_at`, computes `(sleepStart, sleepEnd, sleepHours)` onto `today` (`diaryClockProvider`), and saves onto today's `DailyBasics` row while preserving any existing Movement, Eating, and notes already on today's row!
- Simplify `SleepTracker` (`lib/features/diary/widgets/sleep_tracker.dart`) and `DailyBasicsScreen` to manual **Bedtime** and **Wake up** time pickers + **Clear** (removing `isToday`, `activeStartMs`, `Start sleep`, `Wake up`, and `Redo` from the form).

**Non-Goals:**
- Changing `MonthCalendar`, `DayPanel`, `DailyBasicsCard`, or `ExposuresCard` layout below `SleepTimerBar`.

## Decisions

1. **Preserving existing Movement/Eating/notes on Wake up**:
   - Before calling `DailyBasicsDao.saveForDay` for `today`, `Wake up` reads today's existing `DailyBasicsLog` (if any) via `dayDailyBasicsProvider(todayKey).value` (or `watchDay(todayKey).first`) so Movement, Eating, and notes on today's row are preserved.
2. **Scrolling in Diary tests**:
   - Placing `SleepTimerBar` at the top of `DiaryScreen`'s `ListView` keeps it reachable without scrolling; existing `DiaryTestApp` tests that drag `ListView` down still reach `DailyBasicsCard` and `ExposuresCard` cleanly.
