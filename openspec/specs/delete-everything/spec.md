# delete-everything Specification

## Purpose

Lets the user wipe everything they have recorded from the phone in one deliberate action, after being asked, so no trace of their entries is left behind.

## Requirements

### Requirement: Delete everything asks first
Delete everything SHALL show the app's delete confirmation modal titled "Delete everything?" that says every thought, belief rating, exercise, supplement, diary entry, exposure and daily basics log will be deleted and that this cannot be undone, with Cancel and Delete. Nothing SHALL be deleted before the user taps Delete.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DV-001 | Asks first | user taps Delete everything | the Delete everything modal is shown and nothing is deleted yet |
| DV-002 | Says what | the modal is shown | it says all thoughts, ratings, exercises, supplements, diary entries, exposures and daily basics will be deleted and it cannot be undone |
| DV-003 | Short modal | the modal is shown | it has a title, one short sentence pair and the buttons Cancel and Delete, and no other advice |
| DV-004 | Cancelled | user taps Cancel, taps outside or goes back | nothing is deleted and Settings is shown |

### Requirement: Delete everything empties the app
When the user taps Delete, the app SHALL remove every stored thought, belief rating, exercise record, supplement entry, diary entry, exposure, exposure comparison and daily basics log in one step, so that either all of it is removed or none of it is. It SHALL stay on Settings and show "Everything deleted". If it fails, nothing SHALL be removed and "Could not delete everything" SHALL be shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DV-005 | Emptied | user taps Delete | the Thoughts list shows its empty state |
| DV-006 | Stays on Settings | the delete finishes | Settings is still shown with Everything deleted |
| DV-007 | Exercises cleared | a thought had a Detective record before | no exercise has a record for any thought |
| DV-008 | All or nothing | the delete fails | all thoughts, ratings, exercises, supplements, diary entries, exposures, exposure comparisons and daily basics are still there and Could not delete everything is shown |
| DV-009 | Works when empty | nothing was recorded | Delete shows Everything deleted and nothing breaks |
| DV-010 | Coping methods cleared | the Coping kit held methods before | the Coping kit shows its empty message |
| DV-011 | Things I like about me cleared | lines were written in Things I like about me before | Things I like about me shows its empty message |
| DV-012 | Diary cleared | the Diary held entries before | every day up to today shows the placeholder instead of a mood and each day's panel shows Nothing written for this day. |
| DV-013 | Exposures cleared | exposures were recorded before | every day's Exposures card says No exposures this day. |
| DV-015 | Daily basics cleared | daily basics were recorded before | every day's Daily basics card says Nothing logged for this day. |
| DV-016 | Exposure comparisons cleared | an exposure had saved comparisons before | no exposure comparison remains stored |

### Requirement: Delete everything keeps the theme choice
Delete everything SHALL NOT change the theme choice. It is a preference of this phone, not the user's data.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DV-014 | Theme kept | the theme choice is Dark and the user taps Delete in the Delete everything dialog | Everything deleted is shown, the app is still dark and the Theme tile still reads Dark |
