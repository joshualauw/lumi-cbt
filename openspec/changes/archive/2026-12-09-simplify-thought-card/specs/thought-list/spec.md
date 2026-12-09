# Spec Delta

## ADDED Requirements

### Requirement: Card shows no belief rating
A thought card SHALL NOT show a belief rating in any form: no number, no chain of ratings, no arrow, no Expand or Collapse button and no trend. The card SHALL be read by a screen reader without the rating. The rating stays on the thought's detail page.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-047 | No rating text | a thought is saved with a rating of 7 | its card shows no belief rating text and no number for it |
| TL-048 | Rescored thought | a thought was rated 8 and then 4 | its card shows no rating, no arrow and no Expand button |
| TL-049 | Many ratings | a thought has four ratings | its card shows no Expand or Collapse button |
| TL-050 | Spoken label | a thought is saved | the card is read with its situation, anxious thought and date and without any belief rating |
| TL-051 | Rating on the detail | user opens a rescored thought from its card | the detail shows the latest rating |

### Requirement: Card date sits under the anxious thought
Under the anxious thought, a thought card SHALL show the date and time it was saved on its own line, left-aligned with the text, in the smallest body text size and a muted color. The format SHALL be DD/MM/YYYY HH:mm.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-052 | Date under the thought | a thought is saved | its date and time is on a line below the anxious thought, with nothing between them |
| TL-053 | Left-aligned | a thought is saved | the date starts at the same left edge as the situation and the anxious thought |
| TL-054 | Small and muted | a thought is saved | the date is smaller than the anxious thought and in the muted text color |
| TL-055 | Last line | a thought is saved | no rating or other text is shown below the date |

## MODIFIED Requirements

### Requirement: Thoughts area lists saved thoughts
The Thoughts area SHALL list every saved thought, newest first by when it was saved. Each card SHALL show the situation and the anxious thought in full, and below them the date and time it was saved. The situation SHALL be shown above the anxious thought, quieter and smaller than it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-001 | Row content | a thought is saved | its row shows the situation, anxious thought and the date and time it was saved |
| TL-002 | Newest first | two thoughts were saved at different times | the one saved later is listed above the other |
| TL-012 | Situation above the thought | a thought is saved | its row shows the situation above the anxious thought, in a quieter style and a smaller size than the thought |
| TL-013 | Long text in full | the situation and the anxious thought are each longer than two lines | the row shows both completely, with nothing cut off |
| TL-046 | Date format | a thought is saved on 6 December 2026 at 14:30 | its row shows 06/12/2026 14:30 |

### Requirement: Thought card has an actions menu
Every thought card SHALL have a small ellipsis button, with a touch target of at least 48dp, that opens a menu with Edit, Rescore and Delete, in that order. Edit SHALL show a pencil icon and Delete the trash icon. Edit SHALL open the edit form for that thought. Rescore SHALL open the rescore dialog for that thought, and saving it SHALL keep the Thoughts list open. Delete SHALL ask for confirmation as every delete does.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-016 | Menu button | a thought is saved | its card shows an ellipsis button |
| TL-017 | Menu items | user taps the ellipsis button | a menu lists Edit with a pencil icon, Rescore, and Delete with the trash icon, in that order |
| TL-018 | Edit | user chooses Edit | the edit form for that thought opens with its saved text |
| TL-020 | Delete asks first | user chooses Delete | a confirmation is shown and the thought is still in the list |
| TL-021 | Touch target | a thought is saved | the ellipsis button is at least 48dp wide and tall |
| TL-025 | Rescore from the menu | user chooses Rescore, changes the value and saves | the Thoughts list stays open, the new rating is saved, and the card still shows no rating |

## REMOVED Requirements

### Requirement: Card shows how the belief rating changed
**Reason**: The list no longer shows a belief rating. The rating, its history and Rescore remain on the thought's detail page, and Rescore remains in the card menu.
**Migration**: None. Nothing stored changes; open a thought to see its latest rating and View history.
