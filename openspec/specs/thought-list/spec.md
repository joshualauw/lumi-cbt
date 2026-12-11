# thought-list Specification

## Purpose

Shows the user their saved thoughts in the Thoughts area, newest first, and lets them start a new capture and edit, rescore or delete any thought from its card menu.

## Requirements

### Requirement: Thoughts area lists saved thoughts
The Thoughts area SHALL list every saved thought, defaulting to Priority Highest (ties broken newest first by when saved). Each card SHALL show the situation and the anxious thought in full, and below them the date and time it was saved. The situation SHALL be shown above the anxious thought, quieter and smaller than it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-001 | Row content | a thought is saved | its row shows the situation, anxious thought and the date and time it was saved |
| TL-002 | Tie-breaker newest first | two thoughts with the same priority were saved at different times | the one saved later is listed above the other |
| TL-012 | Situation above the thought | a thought is saved | its row shows the situation above the anxious thought, in a quieter style and a smaller size than the thought |
| TL-013 | Long text in full | the situation and the anxious thought are each longer than two lines | the row shows both completely, with nothing cut off |
| TL-046 | Date format | a thought is saved on 6 December 2026 at 14:30 | its row shows 06/12/2026 14:30 |
| TL-078 | Default Priority Highest | a High thought was saved earlier than a Low thought | on opening Thoughts, the High thought is listed above the Low one |

### Requirement: Thoughts area has a pill search bar at the top
Instead of a "Thoughts" title app bar, the top of the Thoughts area SHALL show a rounded pill search bar with a leading search icon (no hamburger menu), a "Search" text input, a clear button when text is entered, and a trailing swap-arrows sort button (no ellipsis menu). Search SHALL filter thoughts live by case-insensitive substring match against both the anxious thought and the situation, showing "No thoughts match your search." when saved thoughts exist but none match.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-061 | Pill bar replaces app bar | user opens Thoughts | a pill search bar with a search icon, Search hint, and sort button sits at the top with no Thoughts title bar, no hamburger icon, and no ellipsis icon |
| TL-062 | Matches anxious thought | user types part of an anxious thought in Search | only matching thoughts stay listed |
| TL-063 | Matches situation | user types part of a situation in Search | thoughts whose situation contains that wording stay listed |
| TL-064 | Case-insensitive search | user types uppercase or mixed-case wording | matching thoughts are found regardless of letter case |
| TL-065 | Clear button | user has typed a query and taps the clear button | the query clears and every saved thought returns |
| TL-066 | No matches state | thoughts exist and user types wording matching none of them | No thoughts match your search. is shown instead of the first-capture message |
| TL-067 | Search bar touch targets | the search bar is shown | the sort button and clear button when visible are at least 48 high |

### Requirement: User can sort thoughts from a two-level dropdown
Tapping the sort button SHALL open a right-aligned dropdown listing "Created date", "Belief rating", and "Priority" with trailing carets, highlighting the active category's caret. Tapping a category SHALL expand in place to a back header and two radio options: Newest/Oldest for Created date, Highest/Lowest for Belief rating, and Highest/Lowest for Priority. Picking an option SHALL apply that sort for the current session and close the dropdown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-068 | Level 1 categories | user taps the sort button | a right-aligned dropdown lists Created date, Belief rating, and Priority with trailing carets and the active category's caret highlighted |
| TL-069 | Expand category | user taps Created date in the dropdown | the menu switches in place to a back header Created date and radio options Newest and Oldest |
| TL-070 | Back to categories | user taps the back header in level 2 | the dropdown returns to the three categories |
| TL-071 | Sort by Created date | user chooses Created date Newest or Oldest | thoughts reorder by when they were saved, newest first or oldest first |
| TL-072 | Sort by Belief rating | user chooses Belief rating Highest or Lowest | thoughts reorder by their latest belief rating, breaking ties newest first |
| TL-073 | Sort by Priority | user chooses Priority Highest or Lowest | thoughts reorder High-Medium-Low or Low-Medium-High, with legacy unprioritized thoughts last and ties newest first |
| TL-074 | Session-only sort | user changes the sort, visits a thought detail or another tab, and returns | the chosen sort stays active for the session and resets to Priority Highest on app restart |
| TL-075 | Search and sort together | user searches while sorted by Belief rating Highest | only matching thoughts appear, ordered by highest belief rating |
| TL-076 | Live re-sort on rescore | list is sorted by Belief rating Highest and user rescores a thought higher | the rescored thought moves up immediately |
| TL-077 | Active radio shown | user opens Priority in the dropdown with Priority Highest active | Highest is selected and Lowest is unselected |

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
Every thought card SHALL have a small ellipsis button, with a touch target of at least 48dp, that opens a menu with Edit, Rescore and Delete, in that order. Edit SHALL show a pencil icon and Delete the trash icon. Edit SHALL open the edit form for that thought. Rescore SHALL open the rescore dialog for that thought, and saving it SHALL keep the Thoughts list open and update the card's belief gauge to the new rating. Delete SHALL ask for confirmation as every delete does.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-016 | Menu button | a thought is saved | its card shows an ellipsis button |
| TL-017 | Menu items | user taps the ellipsis button | a menu lists Edit with a pencil icon, Rescore, and Delete with the trash icon, in that order |
| TL-018 | Edit | user chooses Edit | the edit form for that thought opens with its saved text |
| TL-020 | Delete asks first | user chooses Delete | a confirmation is shown and the thought is still in the list |
| TL-021 | Touch target | a thought is saved | the ellipsis button is at least 48dp wide and tall |
| TL-025 | Rescore from the menu | user chooses Rescore, changes the value and saves | the Thoughts list stays open, the new rating is saved, and the card's gauge updates to the new rating and band color |

### Requirement: Tapping a card opens its detail
Tapping a thought's card, anywhere but its ellipsis button, SHALL open that thought's detail page.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-024 | Open the detail | user taps a thought's card | that thought's detail page opens |
| TL-026 | Menu does not open the detail | user taps the card's ellipsis button | the menu opens and the detail does not |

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

### Requirement: Card shows the latest belief rating as a gauge
Each thought card SHALL show the thought's latest belief rating as a full-size (60dp) gauge ring in its own column on the left side, colored by the belief band (1–4 muted green, 5–7 muted yellow, 8–10 muted red; legacy 0 as green) with only the number and no "/10", chain, arrow, or Expand/Collapse controls. A screen reader SHALL include "Belief rating N out of 10, <band>" in the card's spoken label.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-056 | Gauge on the left | a thought is saved with a rating of 9 | its card shows a 60dp muted red gauge ring holding 9 in its own column to the left of the text |
| TL-057 | Latest rating shown | a thought was rated 8 and then 3 | its card shows a muted green gauge ring holding 3, with no chain, arrow, or Expand button |
| TL-058 | Spoken label includes rating | a thought's latest rating is 6 | the card's spoken label includes "Belief rating 6 out of 10, Manageable" |
| TL-059 | No "/10" text | a thought is listed | the card's gauge shows only the number with no "/10" |
| TL-060 | Tapping gauge opens detail | user taps the gauge on a thought card | that thought's detail page opens |

### Requirement: Card date sits under the anxious thought
Under the anxious thought, a thought card SHALL show the date and time it was saved on its own line, left-aligned with the text, in the smallest body text size and a muted color. The format SHALL be DD/MM/YYYY HH:mm.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-052 | Date under the thought | a thought is saved | its date and time is on a line below the anxious thought, with nothing between them |
| TL-053 | Left-aligned | a thought is saved | the date starts at the same left edge as the situation and the anxious thought |
| TL-054 | Small and muted | a thought is saved | the date is smaller than the anxious thought and in the muted text color |
| TL-055 | Last line | a thought is saved | no rating or other text is shown below the date |
