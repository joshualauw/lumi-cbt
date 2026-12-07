# Spec Delta

## MODIFIED Requirements

### Requirement: Thoughts area lists saved thoughts
The Thoughts area SHALL list every saved thought, newest first. Each row SHALL show the situation and the anxious thought in full, with no cut-off, the thought's current belief rating, which is its most recent one, and the capture date and time. The situation SHALL be shown above the anxious thought, quieter and smaller than it. The rating SHALL be plain text with no icon, in the same text size as the anxious thought.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-001 | Row content | a thought is saved | its row shows the situation, anxious thought, rating and capture date and time |
| TL-002 | Newest first | two thoughts are saved at different times | the later one is listed above the earlier one |
| TL-004 | Latest rating | a thought has more than one belief rating | its row shows the most recent rating |
| TL-012 | Situation above the thought | a thought is saved | its row shows the situation above the anxious thought, in a quieter style and a smaller size than the thought |
| TL-013 | Long text in full | the situation and the anxious thought are each longer than two lines | the row shows both completely, with nothing cut off |
| TL-014 | Rating look | a thought is saved | its rating is shown without an icon, in the same text size as the anxious thought |

## REMOVED Requirements

### Requirement: User can open a thought
**Reason**: Thought cards no longer open a detail screen. Editing and deleting are reached from each card's menu, and the detail screen is removed.
**Migration**: Use the card menu (see "Thought card has an actions menu") to edit or delete a thought; TL-009 and TL-010 no longer apply.

## ADDED Requirements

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
