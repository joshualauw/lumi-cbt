# thought-list Specification

## Purpose

Shows the user their saved thoughts in the Thoughts area, newest first, and lets them start a new capture and edit, rescore or delete any thought from its card menu.

## Requirements

### Requirement: Thoughts area lists saved thoughts
The Thoughts area SHALL list every saved thought, newest first by when it happened. Each row SHALL show the situation and the anxious thought in full, with no cut-off, the thought's current belief rating, which is its most recent one, and the date and time it happened. The row SHALL NOT show when the thought was saved. The situation SHALL be shown above the anxious thought, quieter and smaller than it. The rating SHALL be plain text with no icon, in the same text size as the anxious thought.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-001 | Row content | a thought is saved | its row shows the situation, anxious thought, rating and the date and time it happened |
| TL-002 | Newest first | two thoughts happened at different times | the one that happened later is listed above the other |
| TL-004 | Latest rating | a thought has more than one belief rating | its row shows the most recent rating |
| TL-012 | Situation above the thought | a thought is saved | its row shows the situation above the anxious thought, in a quieter style and a smaller size than the thought |
| TL-013 | Long text in full | the situation and the anxious thought are each longer than two lines | the row shows both completely, with nothing cut off |
| TL-014 | Rating look | a thought is saved | its rating is shown without an icon, in the same text size as the anxious thought |
| TL-022 | Backdated thought | a thought is saved today with a date and time earlier than another saved thought's | it is listed below that thought, and its row shows the earlier date and time |
| TL-023 | Save time not shown | a thought is saved with a date and time earlier than now | its row shows that date and time and not the time it was saved |

### Requirement: Empty Thoughts area invites a first capture
When no thoughts are saved, the Thoughts area SHALL show a short message and a button to capture a thought.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-005 | Nothing saved yet | user opens Thoughts with no saved thoughts | the message and the New thought button are shown |
| TL-006 | First thought saved | user saves their first thought | the list replaces the message |

### Requirement: New thought button is always available
The Thoughts area SHALL show a New thought button whether or not any thoughts are saved. Tapping it SHALL open the capture form.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-007 | Button with thoughts | user taps New thought on a list with thoughts | the capture form opens |
| TL-008 | Button when empty | user taps New thought on an empty list | the capture form opens |

### Requirement: Thought card is not a button
Tapping a thought's card SHALL give only the touch ripple. It SHALL NOT open any screen or menu.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-015 | Tap does nothing | user taps a thought's card | nothing opens and the list stays as it is |

### Requirement: Thought card has an actions menu
Every thought card SHALL have a small ellipsis button, with a touch target of at least 48dp, that opens a menu with Edit, Rescore and Delete, in that order. Edit SHALL show a pencil icon and Delete the trash icon. Edit SHALL open the edit form for that thought. Rescore SHALL close the menu and do nothing else for now. Delete SHALL ask for confirmation as every delete does.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-016 | Menu button | a thought is saved | its card shows an ellipsis button |
| TL-017 | Menu items | user taps the ellipsis button | a menu lists Edit with a pencil icon, Rescore, and Delete with the trash icon, in that order |
| TL-018 | Edit | user chooses Edit | the edit form for that thought opens with its saved text |
| TL-019 | Rescore does nothing yet | user chooses Rescore | the menu closes and nothing else changes |
| TL-020 | Delete asks first | user chooses Delete | a confirmation is shown and the thought is still in the list |
| TL-021 | Touch target | a thought is saved | the ellipsis button is at least 48dp wide and tall |
