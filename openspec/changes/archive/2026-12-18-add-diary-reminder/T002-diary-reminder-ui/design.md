---
status: done
depends_on:
  - T001
---

# Design

## Context

`SettingsScreen` currently renders `InterfaceSection`, `StorageSection`, and `AboutSection` using `SettingsTile` (`lib/features/settings/widgets/settings_tile.dart`). T001 provides `DiaryReminderSetting`, `diaryReminderProvider`, `diaryReminderSchedulerProvider`, and the controller actions. Specs: `specs/diary-reminder/spec.md`, `specs/settings/spec.md`. Look: `mockup.html`.

## Goals / Non-Goals

**Goals:**
- `NotificationSection` placed between `InterfaceSection` and `StorageSection` in `SettingsScreen`.
- `Diary reminder` tile with bell icon, `Off` or formatted clock time (`MaterialLocalizations.of(context).formatTimeOfDay`), and `Switch`.
- Flow for turning on (permissions -> `showTimePicker` -> save + schedule), changing time while on, turning off, and showing calm snackbars when permissions are denied.

**Non-Goals:**
- Any change to `InterfaceSection`, `StorageSection`, or `AboutSection` tiles.

## Decisions

1. **Extend `SettingsTile` with optional `Widget? trailing`**: keeps the exact `minHeight: 72`, `Spacing.md` vertical padding, `titleMedium` / `bodyMedium` typography, and `Spacing.lg` icon gap of the other Settings tiles. When `trailing` is a `Switch`, `Semantics` excludes duplicate child semantics and exposes `toggled: ...` on the row or keeps the `Switch` interactive while tapping the row when enabled opens `showTimePicker`.
   - Specifically: tapping the `Switch` toggles On/Off; tapping the tile body when On opens `showTimePicker` (and when Off, acts like toggling On so the row is forgiving).
2. **Time formatting**: use `MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay(hour: setting.hour, minute: setting.minute), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))` so it follows the phone's 12h/24h setting automatically (DR-002).
3. **Permission denied messages**:
   - `notificationDenied`: `'Turn on notifications in system settings to use Diary reminder.'`
   - `exactAlarmDenied`: `'Allow exact alarms in system settings to set an exact reminder time.'`
   Shown via `ScaffoldMessenger.of(context).showSnackBar(...)`, matching `SettingsScreen`'s existing snackbar pattern.
4. **Busy independence**: `NotificationSection` does not watch `storageActionsProvider`, so it stays enabled while Export/Import/Delete are running (DR-003).

No cross-cutting deviations for `ARCHITECTURE.md`.
