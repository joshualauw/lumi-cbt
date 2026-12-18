# diary-reminder Specification

## Purpose

Lets the user turn on a daily exact-time Diary reminder notification in Settings, pick the clock time, and jump directly to Diary when tapping the notification.

## Requirements

### Requirement: Diary reminder is a single toggleable tile in Notification
The Notification section in Settings SHALL hold one plain list tile named "Diary reminder" with a bell icon on the left, a Switch on the right, and a description showing "Off" when disabled or the chosen clock time when enabled. It SHALL stay usable while an export, import, or delete is running.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DR-001 | Default off | user opens Settings on a fresh install | Diary reminder shows a bell icon, description Off, and the Switch is off |
| DR-002 | Shows chosen time when on | Diary reminder is enabled for 21:00 | the description shows the formatted time (21:00 or 9:00 PM per system format) and the Switch is on |
| DR-003 | Usable while busy | an import is running | Diary reminder stays enabled and usable |
| DR-004 | Touch target and semantics | the Notification section is shown | the Diary reminder tile is at least 48 high and read aloud as Diary reminder with its current state |

### Requirement: Turning Diary reminder on requests permissions and picks a time
Turning the Diary reminder Switch on SHALL check and request notification and exact-alarm permissions when needed, then open a clock time picker defaulting to the last chosen time (or 20:00 on first use). Confirming a time SHALL save it, turn the Switch on, and schedule an exact daily notification at that local clock time. Cancelling the time picker or denying a required permission SHALL leave the Switch off, and denying permission SHALL show a calm message.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DR-005 | Enable and pick time | permissions are granted, user turns Switch on and confirms 20:30 | Diary reminder turns on, shows 20:30 (or 8:30 PM), and schedules an exact daily reminder for 20:30 |
| DR-006 | Cancel time picker on enable | user turns Switch on and cancels the time picker | Diary reminder stays off and nothing is scheduled |
| DR-007 | Notification permission denied | notification permission is denied when turning Switch on | Diary reminder stays off, nothing is scheduled, and a calm message explains permission is needed |
| DR-008 | Exact-alarm permission denied | exact-alarm permission is denied when turning Switch on | Diary reminder stays off, nothing is scheduled, and a calm message explains exact alarm permission is needed |

### Requirement: User can change the time or turn Diary reminder off
Tapping the Diary reminder tile while enabled SHALL open the clock time picker and reschedule the exact daily notification to the newly confirmed time; cancelling keeps the previous time. Turning the Switch off SHALL cancel the scheduled notification and set the description to Off while keeping the last chosen time for next time.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DR-009 | Change time while on | Diary reminder is on for 20:30 and user taps the tile and picks 09:15 | the reminder is rescheduled to 09:15 and the description updates |
| DR-010 | Cancel time change | Diary reminder is on for 20:30 and user taps the tile and cancels | Diary reminder stays on at 20:30 |
| DR-011 | Turn off | Diary reminder is on for 20:30 and user turns the Switch off | the scheduled notification is cancelled and the description reads Off |
| DR-012 | Remembers last time | user turned Diary reminder off from 20:30 and turns it back on | the time picker opens at 20:30 |

### Requirement: Reminder preference is device-local
Diary reminder's enabled state and chosen time SHALL be stored in device-local preferences on the phone, excluded from Backup export and import, and untouched by Delete everything.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DR-013 | Kept across Delete everything | Diary reminder is on and user runs Delete everything | Diary reminder stays on with the same time |
| DR-014 | Excluded from Backup | user exports a Backup or imports one | the reminder setting is not in the Backup and import leaves it unchanged |

### Requirement: Tapping the notification opens Diary
Tapping the Diary reminder notification SHALL open the app on the Diary area, even if the app was already open on another area.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DR-015 | Tap while on another area | the app is open on Settings and user taps the notification | the app navigates to Diary |
