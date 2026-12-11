# people-around-me Specification

## Purpose

Lets the user keep a living map of the people in their life grouped by relationship, how easy it feels to talk with each person, and optional notes on what feels comfortable to say or ask for help with, independent of any thought.

## Requirements

### Requirement: People around me lists people grouped by relationship
The People around me screen SHALL be titled "People around me", with a back arrow and an info icon. It SHALL group saved people under headings in fixed order: Family, Friends, Work, Community, Others, hiding any empty group. Within each group, people SHALL appear newest first. Each card SHALL show the person's name, their comfort score as "n/5" (from 1/5 to 5/5, with no word label), and any notes in full without truncation.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-001 | Title and info | user opens People around me | the app bar shows People around me, a back arrow, and an info icon that opens the intro sheet |
| PA-002 | Fixed group order | people exist in Work, Family, and Others | headings appear in order Family, Work, Others and empty groups Friends and Community are hidden |
| PA-003 | Newest first in group | two friends are added at different times | the more recently added friend appears above the older one under Friends |
| PA-004 | Card content | a person has name Mom, group Family, comfort 5, and a note | the card shows Mom, 5/5 with no word label, and the full note |
| PA-005 | No notes | a person has no notes | the card shows the name and comfort score badge with no empty note area |

### Requirement: An empty list invites adding the first person
When no people are saved, the People around me screen SHALL show the message "No one added yet. Add people in your life and how easy it feels to talk with them." and the floating button to add a person.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-006 | Empty message | user opens People around me with no people saved | the empty message and floating Add person button are shown |
| PA-007 | Message gone | user adds the first person | the empty message disappears and that person's group heading and card appear |

### Requirement: User can add a person
Tapping Add person SHALL open a screen titled "Add person" with Name, Group choices (Family, Friends, Work, Community, Others), a 1–5 Comfort level slider (Low to High, starting unset, no word labels), optional Notes, and Save. Name, Group, and Comfort level SHALL be required; notes SHALL be optional and trimmed. Leaving without saving SHALL change nothing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-008 | Add button opens form | user taps Add person | a screen titled Add person opens with Name, Group chips, Comfort level 1–5 slider (Low to High, unset), optional Notes, and Save |
| PA-009 | Save new person | user enters Mom, selects Family, sets Comfort level to 5, types a note, and taps Save | People around me is shown with Mom under Family, badge 5/5, and the note |
| PA-010 | Notes optional | user enters Alex, selects Friends, sets Comfort level to 3, leaves Notes empty, and taps Save | Alex is saved with comfort 3 and empty notes |
| PA-011 | Name required | user selects Group and Comfort level, leaves Name empty or spaces only, and taps Save | Name is required is shown on the Name field and nothing is saved |
| PA-012 | Group required | user enters a Name and sets Comfort level without choosing a Group and taps Save | Pick a group is shown and nothing is saved |
| PA-013 | Comfort required | user enters a Name and selects Group without moving the Comfort level slider and taps Save | Pick a comfort level is shown and nothing is saved |
| PA-014 | Spaces trimmed | user saves a name and notes with leading and trailing spaces | the person is saved with both trimmed |
| PA-015 | Leave without saving | user fills fields and goes back without tapping Save | nothing is saved |

### Requirement: User can edit a person
Each person card SHALL have an ellipsis menu with Edit and Delete. Choosing Edit SHALL open the same form screen titled "Edit person" prefilled with that person's name, group, comfort level, and notes. Saving SHALL update the person in place, moving them to a new group if their group changed.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-016 | Card menu | user taps a card's ellipsis button | a menu with Edit and Delete opens |
| PA-017 | Edit prefilled | user chooses Edit | a screen titled Edit person opens with the saved name, group, comfort score, and notes filled in |
| PA-018 | Save edit updates in place | user changes comfort from 2 to 4 and updates notes, then saves | the card shows 4/5 and the updated notes |
| PA-019 | Changing group moves card | user changes a person's group from Work to Friends and saves | the person now appears under Friends and no longer under Work |
| PA-020 | Cancel edit | user changes fields on Edit person and goes back | the person remains unchanged |

### Requirement: User can delete a person
Choosing Delete in a card's menu SHALL show the app's delete confirmation titled "Delete person?", naming the person and stating it cannot be undone, with Cancel and Delete. Nothing SHALL be deleted before the user confirms.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-021 | Asks first | user chooses Delete for Mom | confirmation titled Delete person? names Mom, states it cannot be undone, and offers Cancel and Delete |
| PA-022 | Cancelled | user taps Cancel, taps outside, or goes back | Mom remains in the list |
| PA-023 | Confirmed | user taps Delete | Mom is permanently removed from the list |
| PA-024 | Last person removed | user deletes the only saved person | the empty message is shown |

### Requirement: People around me is standalone and survives backup
People around me entries SHALL NOT be tied to any thought, SHALL survive Backup export, Delete everything, and Backup import intact, and SHALL be removed by Delete everything.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-025 | Independent of thoughts | user deletes a thought | People around me entries are unchanged |
| PA-026 | Backup round trip | user exports a backup, deletes everything, and imports that backup | all People around me entries return with their exact name, group, comfort, and notes |

### Requirement: People around me is accessible
The Add person button, each card's menu button, the Save button, and the Comfort level slider and Group choices SHALL meet minimum touch targets (48 high) and expose spoken labels.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-027 | Touch targets | the list and form screens are shown | Add person, card menu, and Save are at least 48 high |
| PA-028 | Spoken labels | a screen reader reaches Add person, a card menu, or the Comfort level slider | it reads Add person, Person actions, and Comfort level |
