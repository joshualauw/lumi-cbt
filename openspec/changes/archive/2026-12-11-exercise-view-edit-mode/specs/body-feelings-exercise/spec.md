# Spec Delta

## ADDED Requirements

### Requirement: View screen shows a saved Body feelings read only
The Body feelings view screen SHALL be titled "Body feelings" with a back arrow, info icon, pencil Edit icon named "Edit Body feelings", and trash Delete icon in that order. It SHALL show the thought read-only, followed by "Where do you feel it?" (one read-only card per chosen place in body-place order showing the place label and its full description when written, or muted "None chosen yet") and "How strong is it?" (strength label as a tonal pill, or muted "Not chosen yet").

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BF-042 | App bar actions | user opens a saved Body feelings | title Body feelings, back arrow, info icon, pencil icon, and trash icon are shown in that order |
| BF-043 | Places and strength | a Body feelings has Head with text, Chest with no text, and Medium strength | Head and Chest appear in body-place order as read-only cards with Head's text and Chest's label only, followed by the Medium pill |
| BF-044 | Muted empty places | a Body feelings has Medium strength and no places | Where do you feel it? shows muted None chosen yet and How strong is it? shows Medium |
| BF-045 | Muted empty strength | a Body feelings has Chest chosen and no strength | How strong is it? shows muted Not chosen yet |
| BF-046 | Empty record | a Body feelings was saved with nothing filled | Where do you feel it? shows None chosen yet and How strong is it? shows Not chosen yet |
| BF-047 | Edit opens form | user taps the pencil icon on the view screen | the Body feelings edit screen opens prefilled with the saved places, texts, and strength |
| BF-048 | Missing record closes view | the view screen is opened for a thought with no Body feelings | it closes and returns to the thought detail |

## MODIFIED Requirements

### Requirement: Each thought has one Body feelings, edited in place
A thought SHALL have at most one Body feelings. Saving for a thought that already has one SHALL update it and return to the Body feelings view screen. Saving a first Body feelings SHALL replace the edit screen with the Body feelings view screen so going back returns to the thought detail. Opening the edit screen again SHALL show its saved places, the text of each, and the strength. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Body feelings.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BF-023 | First save | user saves a Body feelings for a thought that has none | the thought now has a Body feelings |
| BF-024 | Reopen | user opens the edit screen for a thought that has a Body feelings | the form opens with its saved places, the text of each, and the strength |
| BF-025 | Save again | user changes the form and saves again | the thought still has one Body feelings, with the new values |
| BF-026 | Leave unsaved | user changes the form and leaves without saving | the saved Body feelings keeps its earlier values |
| BF-027 | Thought deleted | user deletes a thought that has a Body feelings | its Body feelings is deleted too |
| BF-049 | First save opens view | user saves a Body feelings from Not yet attempted | the Body feelings view screen opens with the saved answers, and going back returns to the thought detail |
| BF-050 | Edit save returns to view | user opens Edit from the Body feelings view screen, changes an answer, and saves | the Body feelings view screen is shown with the updated answer |

### Requirement: User can delete a thought's Body feelings
The Body feelings view screen SHALL offer Delete as a trash icon in the app bar; the Body feelings edit screen SHALL NOT offer Delete. Delete SHALL ask for confirmation before deleting anything, and deleting SHALL remove only that Body feelings, returning to the thought detail without touching the thought, its belief ratings or its other exercise records.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BF-029 | Delete offered on view | user opens the view screen for a thought that has a Body feelings | a Delete action is shown |
| BF-030 | Not offered on edit | user opens the Body feelings edit screen | no Delete action is shown |
| BF-031 | Asks first | user taps Delete | a confirmation asks before anything is deleted |
| BF-032 | Confirmed | user confirms | the Body feelings is deleted and the view screen closes to the thought detail |
| BF-033 | Cancelled | user cancels the confirmation | the Body feelings is kept and the view screen stays as it was |
| BF-034 | Rest untouched | a Body feelings is deleted | the thought, its belief ratings and its other exercise records are still there |
| BF-035 | Start over | user opens the edit screen again for that thought | the form is empty |
