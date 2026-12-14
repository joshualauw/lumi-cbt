# Spec Delta

## ADDED Requirements

### Requirement: Diary shows a live sleep timer at the top
At the top of the Diary screen above the calendar, the app SHALL show a Sleep timer card with Start sleep when no sleep session is active, and Sleeping since with Wake up and Cancel when a sleep session is active. Start sleep SHALL persist immediately across app restarts; Cancel SHALL clear the active session without logging sleep; Wake up SHALL end the session and save the measured duration onto today's Daily basics log.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BA-033 | Start sleep on Diary | user opens Diary with no active session and taps Start sleep | the start time is saved immediately and the card shows Sleeping since with Wake up and Cancel |
| BA-034 | Cancel clears active timer | a sleep session is active and user taps Cancel | the active session is cleared without saving any Daily basics sleep log and Start sleep is shown again |
| BA-035 | Wake up logs duration onto today | a sleep session started at 23:40 yesterday and user taps Wake up at 07:00 today | the active session ends and 7 h 20 m is saved onto today's Daily basics log with bedtime 23:40 and wake-up 07:00 |
| BA-037 | Timer persists across app close | user taps Start sleep on Diary and closes and reopens the app | Diary still shows the active sleep session with Wake up and Cancel |

## MODIFIED Requirements

### Requirement: Sleep uses manual bedtime and wake-up time pickers
The Sleep section in Daily basics SHALL allow setting or editing Bedtime and Wake up times manually on any day (today or past days) and SHALL calculate exact duration across midnight, plus an optional note field. When unset, Sleep SHALL show "Not set". Once set, a Clear action SHALL allow unsetting it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BA-017 | Starts unset | user opens Daily basics for an empty day | Sleep shows Not set and no Clear action |
| BA-036 | Manual bedtime and wake-up across midnight | user picks Bedtime 23:30 and Wake up 07:00 on any day | Sleep computes 7 h 30 m and shows Clear |
| BA-019 | Clear sleep | user has set Sleep and taps Clear | Sleep returns to Not set with bedtime and wake-up cleared |

### Requirement: Daily basics controls are accessible
Every interactive control on the Sleep timer card and Daily basics card and form (edit, delete, Start sleep, Wake up, Cancel, Bedtime, Wake up time, Clear, Movement choices, Eating choices, and Save) SHALL have a touch target of at least 48 high and 48 wide (or at least 40 wide in a three-choice row where needed) and visible or spoken labels.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BA-029 | Touch targets | the Diary Sleep timer and Daily basics form are shown | Start sleep, Wake up, Cancel, Bedtime, Wake up time, Clear, Save, and each Movement and Eating choice meet minimum touch target sizes |
| BA-030 | Spoken choice state | a screen reader reaches a Movement or Eating choice | it reads the choice name and whether it is selected |
| BA-031 | Visible field labels | the Daily basics form is shown | Sleep, Movement, and Eating sections and their optional note fields each have visible labels |

## REMOVED Requirements

### Requirement: Sleep is a half-hour slider from 1 to 12 hours
**Reason**: Replaced by the live Start sleep / Wake up / Cancel timer on Diary and manual Bedtime / Wake up time pickers in Daily basics.
**Migration**: Existing `sleepHours` values remain readable and editable; `SleepSlider` is replaced by `SleepTimerBar` on Diary and `SleepTracker` in Daily basics.
