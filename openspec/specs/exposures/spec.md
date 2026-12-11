# exposures Specification

## Purpose

Lets the user record, for any day up to today, that they faced a thought, with a score for how it went and a note, so each real time can be compared with what the mind predicted.

## Requirements

### Requirement: A day shows its exposures
Under the day panel, the Diary SHALL show an Exposures card for the selected day. It SHALL list that day's exposures in the order they were added, each in a tappable borderless tonal sub-tile with no horizontal dividers, placing the "n/10" score badge on a top row beside the ellipsis menu above full-width situation, anxious thought, and full note text. Tapping an exposure sub-tile SHALL open that thought's detail screen. With none it SHALL say "No exposures this day." The card SHALL show whether or not the day has a diary entry.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-001 | Card under the panel | user selects 8 December | an Exposures card is shown below the day panel |
| EX-002 | Row content | 8 December has an exposure to a thought, score 9, note I aced it | the row shows the thought's situation and anxious thought, 9/10 and I aced it |
| EX-003 | Several rows | two thoughts were faced on 8 December | both rows are shown, in the order they were added |
| EX-004 | No note | an exposure has no note | its row shows no empty note area |
| EX-005 | Empty day | the day has no exposures | the card says No exposures this day. and offers Add exposure |
| EX-006 | Without an entry | the day has an exposure and no diary entry | the card lists it and the day panel still says Nothing written for this day. |
| EX-007 | Long note | an exposure has a note of ten lines | every line is shown |
| EX-008 | Another day | user selects another day | the card shows that day's exposures |
| EX-046 | Tonal sub-tiles with top score badge | 8 December has two exposures logged | each exposure sits in a borderless tonal container with no horizontal Divider and shows its n/10 badge above the situation and anxious thought |
| EX-047 | Tap exposure opens thought | user taps an exposure sub-tile on the Diary | that thought's detail screen opens and navigating back returns to the Diary |

### Requirement: Add exposure asks which thought was faced
Add exposure SHALL open a sheet titled "Which thought did you face?" listing every thought, newest first, each with its situation and anxious thought. A thought that already has an exposure on that day SHALL show its score and open that exposure to edit instead of adding another. With no thoughts the sheet SHALL say "You have no thoughts yet. Capture one in Thoughts first."

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-009 | Sheet opens | user taps Add exposure | a sheet titled Which thought did you face? lists the thoughts, newest first |
| EX-010 | Thought rows | the sheet is shown | each thought shows its situation and its anxious thought |
| EX-011 | Already faced | a thought has an exposure on that day with score 7 | its row shows Logged 7/10 and tapping it opens that exposure to edit |
| EX-012 | No thoughts | no thought is saved | the sheet says You have no thoughts yet. Capture one in Thoughts first. and lists nothing |
| EX-013 | Closed | user closes the sheet | no exposure is added |
| EX-014 | Pick a thought | user taps a thought not yet faced that day | the How did it go? dialog opens for it |

### Requirement: How did it go asks for a score and a note
After a thought is chosen, a dialog titled "How did it go?" SHALL show the thought, a slider from 0 to 10 in whole numbers labelled 0 = badly and 10 = great, and an optional note field labelled "Note (optional)". The slider SHALL start with no score chosen, and Save SHALL stay disabled until one is. Cancel SHALL change nothing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-015 | Dialog content | the dialog opens | it shows the anxious thought, the slider with 0 = badly and 10 = great, and the note field |
| EX-016 | Starts unset | the dialog opens for a new exposure | no score is chosen, Move the slider to choose a score is shown and Save is disabled |
| EX-017 | Choosing | user moves the slider to 9 | 9 is shown and Save is enabled |
| EX-018 | Whole numbers | user moves the slider | it moves in whole numbers only, from 0 to 10 |
| EX-019 | Save | user chooses 9, types a note and taps Save | the exposure is saved for that thought and day and its row appears in the card |
| EX-020 | Score only | user chooses a score, leaves the note empty and saves | the exposure is saved with no note |
| EX-021 | Spaces only | user types only spaces as the note and saves | the note counts as empty |
| EX-022 | Cancelled | user taps Cancel, taps outside or goes back | nothing is saved |
| EX-023 | Zero is a score | user chooses 0 | Save is enabled and the exposure is saved with 0/10 |

### Requirement: A thought has one exposure per day
A thought SHALL have at most one exposure on a day. Saving for a thought and day that already has one SHALL change it in place and keep its original created time. A day SHALL be able to hold exposures of several thoughts, and a thought exposures on several days.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-024 | Changed in place | user picks a thought already faced that day, sets 5 and saves | that day has one exposure for the thought and it has 5/10 |
| EX-025 | Several thoughts | user adds exposures for two thoughts on 8 December | both are kept on that day |
| EX-026 | Several days | user adds exposures for one thought on 5 and 8 December | both are kept, one on each day |
| EX-027 | Created time kept | user changes an exposure | its created time is the same as before |

### Requirement: An exposure can be edited and deleted
Each exposure row SHALL have a menu labelled "Exposure actions" with Edit and Delete. Edit SHALL open the How did it go? dialog with the saved score and note. Delete SHALL show the app's delete confirmation titled "Delete this exposure?", saying the exposure for that day will be deleted and that this cannot be undone. A confirmed delete SHALL remove it for good.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-028 | Menu | user taps a row's menu | Edit and Delete are offered |
| EX-029 | Edit shows saved values | user chooses Edit | the dialog opens with the saved score chosen and the saved note filled |
| EX-030 | Edit saves | user changes the note and saves | the row shows the new note and the same score |
| EX-031 | Delete asks first | user chooses Delete | the confirmation is shown and nothing is deleted yet |
| EX-032 | Names the day | the confirmation is shown for 8 December 2026 | it says the exposure for 8 December 2026 will be deleted and that it cannot be undone |
| EX-033 | Confirmed | user taps Delete | the row is gone, other rows stay, and with none left the card says No exposures this day. |
| EX-034 | Cancelled | user taps Cancel, taps outside or goes back | the exposure is kept |
| EX-035 | Nothing left behind | an exposure is deleted | none of its note remains stored and the thought can be faced again that day |

### Requirement: Exposures follow their thought
Deleting a thought SHALL delete its exposures with it. Editing a thought's text or rescoring it SHALL leave its exposures unchanged. An exposure row SHALL show the thought's current text.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-036 | Thought deleted | a thought with three exposures is deleted | none of its exposures remains and no day shows them |
| EX-037 | Text edited | user edits a thought's anxious thought | the Diary rows for that thought show the new text |
| EX-038 | Rescored | user rescores a thought that has exposures | its exposures are unchanged |

### Requirement: The score is not shown as a belief rating
The score SHALL be shown only as "n/10" in an exposure row, in the dialog and in the thought detail's Exposures section, and SHALL NOT be shown next to the belief rating. The How did it go? dialog SHALL NOT show the thought's belief rating.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-039 | No belief rating in the dialog | the dialog is shown | the thought's belief rating is not shown |
| EX-040 | Score format | an exposure has a score of 9 | it is shown as 9/10 |

### Requirement: Exposures are accessible
Add exposure, each sheet row and each row menu SHALL be at least 48 high and 48 wide. A row SHALL be read aloud as the situation, the anxious thought, the score as "n out of 10" and the note. The slider SHALL be named "Score" and the sheet rows SHALL be buttons.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-041 | Touch targets | the card and the sheet are shown | Add exposure, every sheet row and every row menu are at least 48 by 48 |
| EX-042 | Spoken row | a screen reader reaches a row with score 9 | it reads the situation, the anxious thought, 9 out of 10 and the note |
| EX-043 | Spoken slider | a screen reader reaches the slider | it is named Score and reads the chosen value, or says it is not chosen yet |
| EX-044 | Sheet rows are buttons | a screen reader reaches a thought in the sheet | it is announced as a button |
| EX-045 | Menu label | a screen reader reaches a row's menu | it is named Exposure actions |
