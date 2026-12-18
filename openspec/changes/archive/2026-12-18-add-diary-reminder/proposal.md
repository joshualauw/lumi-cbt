# Proposal

## Why

Lumi has no reminder to log a daily Diary entry, so it is easy to forget on busy days. A simple daily notification at an exact clock time chosen by the user—toggled from Settings and opening directly to Diary—keeps the habit steady without adding clutter.

## What Changes

- Add a **Notification** section in Settings (after **Interface**, before **Storage**) with a single **Diary reminder** tile:
  - Bell icon (`Icons.notifications_outlined`), title **Diary reminder**, subtitle **Off** when disabled or the formatted clock time (e.g. **9:00 PM** / **21:00**) when enabled, and a **Switch** on the right.
  - Turning the switch **On** requests Android notification permission (`POST_NOTIFICATIONS` on Android 13+) and exact-alarm permission (`SCHEDULE_EXACT_ALARM` on Android 14+), then opens the Material clock picker (`showTimePicker`) defaulting to the last saved time (or 8:00 PM on first use). Cancelling the clock or denying permission leaves the switch **Off** (with a calm message on denied permission).
  - Tapping the tile while **On** opens the clock picker to change the reminder time and reschedules it.
  - Turning the switch **Off** cancels the scheduled notification while keeping the last chosen time stored for next time.
- Schedule an **exact** daily repeating local notification at the chosen local clock time, surviving device reboots (`RECEIVE_BOOT_COMPLETED`).
- Tapping the notification opens Lumi on **Diary** (even if the app was already open on another area).
- Store reminder state (enabled flag, hour, minute) in the device-local `app_settings` table—never included in Backup and untouched by Delete everything, like Theme.

## Capabilities

### New Capabilities

- `diary-reminder`: Daily exact-time Diary reminder notification, device-local preference persistence, Android permission handling, reboot persistence, and tap-to-Diary routing.

### Modified Capabilities

- `settings`: Settings gains a **Notification** section (between **Interface** and **Storage**) holding the **Diary reminder** tile, which stays usable while Storage actions are busy.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | diary-reminder-service | — | Notification packages, Android manifest/desugaring setup, `app_settings` persistence, `DiaryReminderScheduler` abstraction, Riverpod providers, and tap-to-Diary routing. |
| T002 | diary-reminder-ui | T001 | `NotificationSection` with `Diary reminder` tile, `Switch`, `showTimePicker` + permission flow in `SettingsScreen`, and widget tests. |

## Impact

- **GLOSSARY.md** (proposed, applied after archive):
  - `Settings` feature row: mention the `Notification` section (`Diary reminder`) alongside `Interface`, `Storage`, and `About`.
  - New or updated `Diary reminder` / `App settings` note if needed (device-local, excluded from `Backup` and untouched by `Delete everything`).
- **Out of scope**: Multiple reminders, custom repeat days/weekdays, custom notification message text, snooze actions, or iOS notification configuration.
- **Affected code**: `pubspec.yaml`, `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`, `lib/app/`, `lib/features/settings/` (logic, providers, widgets, screen), and mirrored tests under `test/features/settings/`. No Drift schema or Backup changes (`app_settings` already exists).
- **UI**: yes
