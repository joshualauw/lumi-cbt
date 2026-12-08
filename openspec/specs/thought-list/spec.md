# thought-list Specification

## Purpose

Shows the user their saved thoughts in the Thoughts area, newest first, and lets them start a new capture and edit, rescore or delete any thought from its card menu.

## Requirements

### Requirement: Thoughts area lists saved thoughts
The Thoughts area SHALL list every saved thought, newest first by when it happened. Each row SHALL show the situation and the anxious thought in full, its belief rating (see "Card shows how the belief rating changed") and the date and time it happened. The row SHALL NOT show when the thought was saved. The situation SHALL be shown above the anxious thought, quieter and smaller than it. The rating SHALL be plain text with no icon and no "/10", in the same text size as the anxious thought.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-001 | Row content | a thought is saved | its row shows the situation, anxious thought, belief rating and the date and time it happened |
| TL-002 | Newest first | two thoughts happened at different times | the one that happened later is listed above the other |
| TL-004 | Latest rating | a thought has more than one belief rating | its row ends its rating with the most recent rating |
| TL-012 | Situation above the thought | a thought is saved | its row shows the situation above the anxious thought, in a quieter style and a smaller size than the thought |
| TL-013 | Long text in full | the situation and the anxious thought are each longer than two lines | the row shows both completely, with nothing cut off |
| TL-014 | Rating look | a thought is saved | its rating is shown without an icon and without "/10", in the same text size as the anxious thought |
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

### Requirement: Thought card has an actions menu
Every thought card SHALL have a small ellipsis button, with a touch target of at least 48dp, that opens a menu with Edit, Rescore and Delete, in that order. Edit SHALL show a pencil icon and Delete the trash icon. Edit SHALL open the edit form for that thought. Rescore SHALL open the rescore dialog for that thought, and saving it SHALL keep the Thoughts list open with the card showing the new rating. Delete SHALL ask for confirmation as every delete does.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-016 | Menu button | a thought is saved | its card shows an ellipsis button |
| TL-017 | Menu items | user taps the ellipsis button | a menu lists Edit with a pencil icon, Rescore, and Delete with the trash icon, in that order |
| TL-018 | Edit | user chooses Edit | the edit form for that thought opens with its saved text |
| TL-020 | Delete asks first | user chooses Delete | a confirmation is shown and the thought is still in the list |
| TL-021 | Touch target | a thought is saved | the ellipsis button is at least 48dp wide and tall |
| TL-025 | Rescore from the menu | user chooses Rescore, changes the value and saves | the Thoughts list stays open and the card shows the new rating |

### Requirement: Tapping a card opens its detail
Tapping a thought's card, anywhere but its ellipsis button, SHALL open that thought's detail page.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-024 | Open the detail | user taps a thought's card | that thought's detail page opens |
| TL-026 | Menu does not open the detail | user taps the card's ellipsis button | the menu opens and the detail does not |

### Requirement: Card shows how the belief rating changed
A card SHALL show a thought's only rating as that value alone, and two or more ratings as the first rating, an arrow and the latest rating. With three or more ratings a small Expand button SHALL show every rating, oldest first, and become Collapse, which returns to the first and latest. The button SHALL NOT open the detail, and every card SHALL be collapsed when the Thoughts list is opened.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-027 | One rating | a thought has one rating, 8 | the card shows "8" with no arrow and no button |
| TL-028 | First and latest | a thought was rated 8, 6, 10 and then 4 | the card shows "8 → 4" |
| TL-029 | Two ratings | a thought was rated 8 and then 4 | the card shows "8 → 4" and no Expand button |
| TL-030 | Expand | user taps Expand on a card rated 8, 6, 10 and 4 | the card shows "8 → 6 → 10 → 4" and the button reads Collapse |
| TL-031 | Collapse | user taps Collapse | the card shows "8 → 4" and the button reads Expand |
| TL-032 | Button stays on the list | user taps Expand or Collapse | the detail does not open |
| TL-033 | Starts collapsed | user expands a card, leaves the Thoughts list and returns | every card is collapsed |
| TL-034 | Long chain | an expanded chain is wider than the card | it wraps onto the next line, with nothing cut off |

### Requirement: Card shows the thought's priority as a flag
A thought card SHALL show a small flag icon directly below its ellipsis button, in a soft, muted color: red for High, yellow for Medium and blue for Low. All three SHALL use the same flag shape and differ only in color. A thought with no priority SHALL show no flag. The flag SHALL be decorative, not a button, and a screen reader SHALL read the card with "Priority high", "Priority medium" or "Priority low".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-035 | High flag | a thought has priority High | its card shows a soft red flag |
| TL-036 | Medium flag | a thought has priority Medium | its card shows a soft yellow flag |
| TL-037 | Low flag | a thought has priority Low | its card shows a soft blue flag |
| TL-038 | No priority, no flag | a thought has no priority | its card shows no flag |
| TL-039 | Below the menu button | a thought has a priority | the flag is shown below the ellipsis button and the button is still at least 48dp wide and tall |
| TL-040 | Same shape | thoughts have priority High, Medium and Low | their flags have the same shape and differ only in color |
| TL-041 | Spoken label | a thought has priority High | the card's spoken label includes "Priority high" |
| TL-042 | Flag is not a button | user taps a card's flag | that thought's detail page opens, as for any tap on the card but its ellipsis button |

### Requirement: List order ignores priority
The Thoughts area SHALL keep listing thoughts newest first by when they happened, whatever their priority. It SHALL NOT offer sorting or filtering by priority.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-043 | Order unchanged | a thought with priority Low happened later than one with priority High | the Low thought is listed above the High one |
| TL-044 | No priority controls | user opens the Thoughts area | no sort or filter by priority is offered |
