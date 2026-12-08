# thought-detail Specification

## Purpose

Shows one thought on its own page: the thought itself, how its belief rating changed over time, and the actions to edit, delete or rescore it.

## Requirements

### Requirement: Thought detail shows the thought and its ratings
The thought detail SHALL show the situation, the anxious thought and the date and time it happened in a grey card, and below it a "Belief ratings" section listing every belief rating of the thought, newest first. Each rating SHALL be its own card showing the value without "/10" and when it was given.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-001 | Thought card | user opens a thought's detail | a grey card shows its situation, anxious thought and the date and time it happened |
| TD-002 | Ratings newest first | a thought was rated 7 and later 4 | the Belief ratings list shows 4 above 7 |
| TD-003 | Rating card | a rating of 4 was given at 08/12/2026 18:40 | its card shows 4, without "/10", and 08/12/2026 18:40 |
| TD-004 | First rating included | a thought has only its capture rating | the list shows that one rating |
| TD-005 | Back to the list | user goes back from the detail | the Thoughts list is shown |
| TD-006 | Missing thought | the detail is opened for a thought that does not exist | it closes and the Thoughts list is shown |

### Requirement: Thought detail has edit and delete actions
The detail's app bar SHALL show a pencil Edit icon to the left of the trash Delete icon at the top right. Edit SHALL open the edit form for the thought, and saving or leaving the form SHALL return to the detail. Delete SHALL behave exactly as the card menu's Delete: the same confirmation first, and on confirm the thought is deleted and the Thoughts list is shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-007 | Icons | user opens a thought's detail | the pencil and then the trash icon are shown at the top right |
| TD-008 | Edit | user taps the pencil | the edit form opens with the thought's text |
| TD-009 | Back from edit | user saves or leaves the edit form opened from the detail | the detail is shown with the current text |
| TD-010 | Delete confirmed | user taps the trash icon and confirms | the thought is deleted and the Thoughts list is shown without it |
| TD-011 | Delete cancelled | user taps the trash icon and cancels | the detail stays as it was |
| TD-012 | Delete from edit | user deletes the thought from an edit form opened from the detail | the Thoughts list is shown without it |

### Requirement: Thought detail can rescore
The "Belief ratings" title SHALL have a Rescore button on its row. It SHALL open the rescore dialog for the thought, and saving SHALL stay on the detail with the new rating at the top of the list.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-013 | Rescore button | user opens a thought's detail | a Rescore button is on the same row as the Belief ratings title |
| TD-014 | Rescore from the detail | user taps Rescore, changes the value and saves | the detail stays open and the new rating is first in the list |

### Requirement: Thought detail does not show priority
The thought detail SHALL NOT show a thought's priority in any form: no flag, no label and no text.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-015 | Priority hidden | user opens the detail of a thought with priority High | no flag, label or text about priority is shown |
