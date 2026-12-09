# diary-entry Specification

## Purpose

Lets the user record how a day felt, as one mood and a few optional lines about what happened, for any day up to today, and change or remove it later.

## Requirements

### Requirement: Mood is a six-step scale shown as emoji
A mood SHALL be one of six steps, from 0 (lowest) to 5, shown wherever it appears as a simple emoji from a sad face to a happy face with a name: 0 Awful, 1 Bad, 2 Meh, 3 Okay, 4 Good, 5 Great. The number SHALL never be shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DN-001 | Six steps | the mood picker is shown | it has six emoji in order from the saddest to the happiest |
| DN-002 | Names | the six moods are shown | they are named Awful, Bad, Meh, Okay, Good and Great, in that order |
| DN-003 | No numbers | a mood is shown in the picker or the day panel | no number is shown for it |

### Requirement: The day panel shows the selected day
Under the calendar, the panel SHALL show the selected day's date as weekday, day, month and year. For a day with an entry it SHALL show the mood emoji and name and the text in full, with a pencil and a trash icon at its top right. For a day without an entry it SHALL show "Nothing written for this day." and an Add entry button.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DN-004 | Entry shown | 8 December has mood Good and some text | the panel shows Tuesday 8 December 2026, the Good emoji with its name, and the text |
| DN-005 | Date format | 9 December 2026 is selected | the panel's date reads Wednesday 9 December 2026 |
| DN-006 | Full text | the entry has twenty lines | every line is shown in full and the page scrolls |
| DN-007 | Mood only | the entry has no text | the panel shows the mood and no empty text area |
| DN-008 | Empty day | the selected day has no entry | the panel shows Nothing written for this day. and an Add entry button, with no pencil or trash icon |
| DN-009 | Icons | the selected day has an entry | a pencil and a trash icon are shown at the top right of the panel |

### Requirement: User can add or edit an entry
Add entry and the pencil SHALL open a separate screen for that day. It SHALL show the date, the six-emoji mood picker with the chosen mood's name under it, a multi-line text field labelled "What happened", and a full-width Save. Mood SHALL be required and text optional. A day on or before today can be filled in at any time. Leaving without saving SHALL change nothing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DN-010 | Add opens a blank form | user taps Add entry | a screen titled Add entry shows the date, no mood chosen and an empty text field |
| DN-011 | Edit opens the entry | user taps the pencil | a screen titled Edit entry shows the saved mood chosen and the saved text |
| DN-012 | Save a new entry | user chooses Good, types some text and saves | Diary is shown with that day selected, its panel shows the entry and its cell shows the Good emoji |
| DN-013 | Mood only | user chooses a mood, leaves the text empty and saves | the entry is saved with no text |
| DN-014 | Mood required | user saves without choosing a mood | Pick a mood is shown under the picker and nothing is saved |
| DN-015 | Spaces only | user types only spaces, chooses a mood and saves | the text counts as empty and the entry is saved with no text |
| DN-016 | Past day | user selects 5 December, which has no entry, and adds one | it is saved for 5 December and not for today |
| DN-017 | One mood at a time | user chooses Good and then Bad | only Bad is chosen and its name is shown |
| DN-018 | Leave without saving | user leaves the screen without saving | nothing is saved and an existing entry is unchanged |
| DN-019 | Full-width Save | user opens the screen | Save spans the full width of the content |
| DN-020 | Long text | user types many lines | the field grows and every line can be read and edited |

### Requirement: A day holds one entry
A day SHALL hold at most one entry, kept by the phone's local date. Saving for a day that already has an entry SHALL change that entry in place and keep its original created time, and SHALL NOT add a second.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DN-021 | Second save changes | user saves 8 December twice, with different moods | there is one entry for 8 December and it has the latest mood |
| DN-022 | Same day number, other month | entries exist for 8 November and 8 December | both are kept |
| DN-023 | Local date | an entry is saved at 00:10 on 10 December local time | it belongs to 10 December |
| DN-024 | Created time kept | user edits an entry | its created time is the same as before |

### Requirement: User can delete an entry
The trash icon SHALL show the app's delete confirmation titled "Delete this entry?", saying the entry for that date will be deleted and that this cannot be undone, with Cancel and Delete. A confirmed delete SHALL remove the entry permanently and leave that day empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DN-025 | Asks first | user taps the trash icon | the confirmation is shown and nothing is deleted yet |
| DN-026 | Names the day | the confirmation is shown for 8 December 2026 | it says the entry for 8 December 2026 will be deleted and that it cannot be undone |
| DN-027 | Confirmed | user taps Delete | the panel shows Nothing written for this day. and the cell shows its number and the placeholder |
| DN-028 | Cancelled | user taps Cancel, taps outside or goes back | the entry is kept |
| DN-029 | Nothing left behind | an entry is deleted | none of its text remains stored and the day can be written again |

### Requirement: The entry form is accessible
Each mood button SHALL be at least 48 wide and 48 high and be read aloud as its name and whether it is chosen. The chosen mood SHALL also show its name in text, so it is not told apart by the emoji or its highlight alone. The text field SHALL have a visible label.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DN-030 | Touch target | the mood picker is shown | each mood button is at least 48 wide and 48 high |
| DN-031 | Spoken mood | a screen reader reaches the Good button | it reads Good and says whether it is chosen |
| DN-032 | Name in text | user chooses Good | the word Good is shown under the picker |
| DN-033 | Field label | the form is shown | the text field has the visible label What happened |
