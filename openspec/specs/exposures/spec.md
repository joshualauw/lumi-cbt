# exposures Specification

## Purpose

Lets the user record, for any day up to today, that they faced a thought, with a score for how it went and a note, so each real time can be compared with what the mind predicted.

## Requirements

### Requirement: A day shows its exposures
Under the day panel, the Diary SHALL show an Exposures card for the selected day. It SHALL list that day's exposures in the order they were added, each in a tappable borderless tonal sub-tile with no horizontal dividers, placing the "n/10" score badge on a top row beside the ellipsis menu above full-width situation, anxious thought, and full note text. Tapping an exposure sub-tile SHALL open that exposure's detail screen. With none it SHALL say "No exposures this day." The card SHALL show whether or not the day has a diary entry.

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
| EX-064 | Tap exposure opens exposure detail | user taps an exposure sub-tile on the Diary | that exposure's detail screen opens and navigating back returns to the Diary |

### Requirement: Add exposure uses a dedicated screen with a thought dropdown
Tapping Add exposure SHALL open an "Add exposure" screen for that day with a thought dropdown (newest first), a 0 to 10 whole-number score slider (0 = badly, 10 = great), "Note (optional)", and Save. Thoughts already faced that day SHALL appear disabled with a "Logged n/10" badge; with no thoughts, the screen SHALL say "You have no thoughts yet. Capture one in Thoughts first." Save SHALL require a thought and score and return to the Diary.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-048 | Screen opens | user taps Add exposure on 8 December | the Add exposure screen opens for 8 December with a thought dropdown, unset score slider, note field, and disabled Save button |
| EX-049 | Dropdown lists thoughts | user opens the thought dropdown | every thought is listed newest first with its situation and anxious thought |
| EX-050 | Already faced thought is read-only | a thought already has an exposure on that day with score 7 | its dropdown item shows Logged 7/10 and cannot be selected |
| EX-051 | No thoughts yet | no thought is saved and user taps Add exposure | the screen says You have no thoughts yet. Capture one in Thoughts first. and Save stays disabled |
| EX-052 | Whole numbers and zero | user picks a thought and sets the score slider to 0 or 9 | the slider moves in whole numbers 0 to 10, zero enables Save, and Save stores that score |
| EX-053 | Save returns to Diary | user picks a thought, chooses score 9, writes a note, and taps Save | the exposure is saved for that thought and day, the screen closes back to the Diary, and the new row appears in the Exposures card |
| EX-054 | Score only and whitespace note | user chooses a score, leaves the note empty or spaces only, and saves | the exposure is saved with an empty note |
| EX-055 | Back cancels | user navigates back without tapping Save | no exposure is saved |

### Requirement: Edit exposure keeps the thought fixed
Opening an exposure for editing SHALL open a dedicated "Edit exposure" screen showing the exposure's day, its parent thought as read-only text (situation and anxious thought), the saved score chosen on the 0 to 10 slider, the saved note in "Note (optional)", and a Save button. Changing the score or note and tapping Save SHALL update the exposure in place while keeping its original created time and close the screen.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-056 | Prefilled read-only thought | user opens Edit on an exposure with score 7 and note Handled it | Edit exposure shows the thought as read-only, score 7 selected, and Handled it in the note field |
| EX-057 | Save updates in place | user changes score to 8 and note to Better than expected and taps Save | the exposure updates in place, keeps its original created time, and returns to the previous screen |
| EX-058 | Back discards edit | user edits the note and navigates back without saving | the saved exposure is unchanged |

### Requirement: Exposure detail shows one exposure with edit and delete actions
Opening an exposure SHALL display an "Exposure" detail screen with Edit and Delete icon buttons in the app bar, the exposure's date, the parent thought card (situation, anxious thought, and saved date), the score as "n/10", and the full note when present. Tapping Edit SHALL open the Edit exposure screen for that exposure. Tapping Delete SHALL show the delete confirmation naming the exposure's day; confirming SHALL delete the exposure and close the screen.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-059 | Detail content | user opens Exposure detail for 8 December 2026 with score 8 and note Went well | the screen shows Edit and Delete in the app bar, Tuesday 8 December 2026, the parent thought card, 8/10, and Went well |
| EX-060 | Detail without note | user opens Exposure detail for an exposure with no note | no empty note block is shown |
| EX-061 | Edit from detail | user taps the Edit icon in Exposure detail's app bar | Edit exposure opens with the saved values, and saving reflects immediately on Exposure detail |
| EX-062 | Delete from detail | user taps the Delete icon in Exposure detail's app bar and confirms | the exposure is deleted and Exposure detail closes |
| EX-063 | Missing exposure closes detail | the exposure or its thought no longer exists while Exposure detail is open | Exposure detail closes cleanly |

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
Each exposure row in the Diary SHALL have a menu labelled "Exposure actions" with Edit and Delete. Edit SHALL open the Edit exposure screen with the saved score and note. Delete SHALL show the app's delete confirmation titled "Delete this exposure?", saying the exposure for that day will be deleted and that this cannot be undone. A confirmed delete SHALL remove it for good.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-028 | Menu | user taps a row's menu | Edit and Delete are offered |
| EX-029 | Edit shows saved values | user chooses Edit | Edit exposure opens with the saved score chosen and the saved note filled |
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
The score SHALL be shown only as "n/10" in an exposure row, on the exposure form and detail screens, on the comparison screen, and in the thought detail's Exposures section, and SHALL NOT be shown next to the belief rating. The exposure form and detail screens SHALL NOT show the thought's belief rating.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-039 | No belief rating on exposure screens | Add exposure, Edit exposure, or Exposure detail is shown | the thought's belief rating is not shown |
| EX-040 | Score format | an exposure has a score of 9 | it is shown as 9/10 |

### Requirement: Exposures are accessible
Add exposure, each row menu, the thought dropdown, and the Save button SHALL be at least 48 high (and icon actions at least 48 wide). A Diary exposure row SHALL be read aloud as the situation, the anxious thought, the score as "n out of 10" and the note. The slider SHALL be named "Score".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-041 | Touch targets | the Diary card and exposure form are shown | Add exposure, every row menu, the thought dropdown, and Save are at least 48 high |
| EX-042 | Spoken row | a screen reader reaches a Diary exposure row with score 9 | it reads the situation, the anxious thought, 9 out of 10 and the note |
| EX-043 | Spoken slider | a screen reader reaches the slider | it is named Score and reads the chosen value, or says it is not chosen yet |
| EX-045 | Menu label | a screen reader reaches a row's menu | it is named Exposure actions |
