# daily-basics Specification

## Purpose

Lets the user record daily sleep, movement, and eating—each with an optional note—in one combined card and form on the Diary for any day up to today, so physical habits can be viewed alongside daily mood.

## Requirements

### Requirement: Daily basics card shows the selected day
Under the day panel and above the Exposures card, the Diary SHALL show a Daily basics card for the selected day. When nothing is logged, it SHALL show "Nothing logged for this day." and a "Log daily basics" button. When anything is logged, it SHALL show Sleep, Movement, and Eating as borderless tonal sub-tiles with no horizontal dividers, with pencil and trash icons at the top right, showing logged values and notes and showing unlogged items muted.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BA-001 | Card placement | user opens Diary | the Daily basics card appears below the day panel and above the Exposures card |
| BA-002 | Empty day | the selected day has no daily basics logged | the card shows Nothing logged for this day. and a Log daily basics button, with no pencil or trash icon |
| BA-003 | Full log shown | 8 December has sleep 7.5 h with note, movement Active with note, and eating Okay with note | the card shows 7.5 h, Active, Okay, each note under its item, and pencil and trash icons at the top right |
| BA-004 | Partial log mutes unlogged items | 8 December has only sleep 6.5 h logged | the card shows Sleep 6.5 h and shows Movement and Eating muted as not logged |
| BA-005 | Without a diary entry | 8 December has daily basics logged and no diary entry | the Daily basics card shows the logged basics while the day panel still says Nothing written for this day. |
| BA-006 | Another day selected | user selects 5 December on the calendar | the Daily basics card updates to show 5 December's daily basics |
| BA-007 | Note only without rating | 8 December has a movement note saved with no movement level | the card shows Movement muted as not logged alongside its note |
| BA-032 | Tonal sub-tiles without dividers | 8 December has daily basics logged | Sleep, Movement, and Eating each sit in a borderless tonal container with no horizontal Divider between them |

### Requirement: User can add or edit daily basics
Tapping "Log daily basics" or the pencil icon SHALL open a separate screen for that day showing the date, Sleep, Movement, and Eating sections, and a full-width Save button. All three sections and their notes SHALL be optional so the user can save partially. Leaving without saving SHALL change nothing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BA-008 | Add opens blank form | user taps Log daily basics | a screen titled Daily basics shows the date, Sleep unset, no Movement or Eating chosen, empty notes, and Save disabled |
| BA-009 | Edit opens saved values | user taps the pencil on a logged day | the Daily basics screen opens with the saved sleep, movement, eating, and notes filled in |
| BA-010 | Save partial log | user sets sleep to 7.5 h, leaves Movement and Eating empty, and taps Save | Diary is shown with that day selected and the card shows Sleep 7.5 h with Movement and Eating muted |
| BA-011 | Save full log with notes | user sets sleep 8 h, movement Active, eating Good, adds notes, and taps Save | Diary is shown with all three values and notes displayed in the Daily basics card |
| BA-012 | Save enabled with note only | user types a sleep note without moving the slider | Save is enabled and saving stores the note with sleep unset |
| BA-013 | Spaces only count as empty | user types only spaces in a note field and saves | the note is stored as empty |
| BA-014 | Past day | user selects 5 December and logs daily basics | the log is saved for 5 December and not for today |
| BA-015 | Leave without saving | user edits fields and leaves without tapping Save | nothing is saved and any existing log is unchanged |
| BA-016 | Clearing everything removes the log | user edits an existing log, clears all values and notes, and taps Save | the day's daily basics log is removed and the card returns to its empty state |

### Requirement: Diary shows a live sleep timer at the top
At the top of the Diary screen above the calendar, the app SHALL show a Sleep timer card with Start sleep when no sleep session is active, and Sleeping since with Wake up and Cancel when a sleep session is active. Start sleep SHALL persist immediately across app restarts; Cancel SHALL clear the active session without logging sleep; Wake up SHALL end the session and save the measured duration onto today's Daily basics log.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BA-033 | Start sleep on Diary | user opens Diary with no active session and taps Start sleep | the start time is saved immediately and the card shows Sleeping since with Wake up and Cancel |
| BA-034 | Cancel clears active timer | a sleep session is active and user taps Cancel | the active session is cleared without saving any Daily basics sleep log and Start sleep is shown again |
| BA-035 | Wake up logs duration onto today | a sleep session started at 23:40 yesterday and user taps Wake up at 07:00 today | the active session ends and 7 h 20 m is saved onto today's Daily basics log with bedtime 23:40 and wake-up 07:00 |
| BA-037 | Timer persists across app close | user taps Start sleep on Diary and closes and reopens the app | Diary still shows the active sleep session with Wake up and Cancel |

### Requirement: Sleep uses manual bedtime and wake-up time pickers
The Sleep section in Daily basics SHALL allow setting or editing Bedtime and Wake up times manually on any day (today or past days) and SHALL calculate exact duration across midnight, plus an optional note field. When unset, Sleep SHALL show "Not set". Once set, a Clear action SHALL allow unsetting it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BA-017 | Starts unset | user opens Daily basics for an empty day | Sleep shows Not set and no Clear action |
| BA-036 | Manual bedtime and wake-up across midnight | user picks Bedtime 23:30 and Wake up 07:00 on any day | Sleep computes 7 h 30 m and shows Clear |
| BA-019 | Clear sleep | user has set Sleep and taps Clear | Sleep returns to Not set with bedtime and wake-up cleared |

### Requirement: Movement and Eating use three-way choices with optional notes
The Movement section SHALL offer three choices—None, Light, and Active—and an optional note field. The Eating section SHALL offer three choices—Bad, Okay, and Good—and an optional note field. Tapping an already-chosen box SHALL clear that choice.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BA-020 | Movement choices | the Daily basics screen is shown | Movement offers None, Light, and Active in that order |
| BA-021 | Eating choices | the Daily basics screen is shown | Eating offers Bad, Okay, and Good in that order |
| BA-022 | Tap again to clear | user selects Active in Movement and taps Active again | no Movement choice is selected |

### Requirement: A day holds at most one daily basics log
A day SHALL hold at most one daily basics log, keyed by the phone's local date (`YYYY-MM-DD`). Saving for a day that already has a log SHALL update it in place and keep its original created time.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BA-023 | Second save updates in place | user saves daily basics for 8 December twice with different values | one log exists for 8 December with the latest values |
| BA-024 | Created time kept | user edits an existing daily basics log | its original created time is unchanged |

### Requirement: User can delete a daily basics log
The trash icon on the Daily basics card SHALL show the app's delete confirmation titled "Delete daily basics?", naming the date and stating that it cannot be undone, with Cancel and Delete. Confirming SHALL remove the day's log permanently.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BA-025 | Asks first | user taps the trash icon on the Daily basics card | the confirmation dialog is shown and nothing is deleted yet |
| BA-026 | Names the day | the confirmation is shown for 8 December 2026 | it says the daily basics for 8 December 2026 will be deleted and that this cannot be undone |
| BA-027 | Confirmed | user taps Delete | the Daily basics card shows Nothing logged for this day. and no values or notes remain stored |
| BA-028 | Cancelled | user taps Cancel, taps outside, or goes back | the daily basics log is kept |

### Requirement: Daily basics controls are accessible
Every interactive control on the Sleep timer card and Daily basics card and form (edit, delete, Start sleep, Wake up, Cancel, Bedtime, Wake up time, Clear, Movement choices, Eating choices, and Save) SHALL have a touch target of at least 48 high and 48 wide (or at least 40 wide in a three-choice row where needed) and visible or spoken labels.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BA-029 | Touch targets | the Diary Sleep timer and Daily basics form are shown | Start sleep, Wake up, Cancel, Bedtime, Wake up time, Clear, Save, and each Movement and Eating choice meet minimum touch target sizes |
| BA-030 | Spoken choice state | a screen reader reaches a Movement or Eating choice | it reads the choice name and whether it is selected |
| BA-031 | Visible field labels | the Daily basics form is shown | Sleep, Movement, and Eating sections and their optional note fields each have visible labels |
