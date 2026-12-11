# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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

## REMOVED Requirements

### Requirement: List order ignores priority
**Reason**: Thoughts now default to Priority Highest and can be sorted by Priority, Belief rating, or Created date from the search bar's sort menu.
**Migration**: Open the sort dropdown in the Thoughts search bar and choose Created date -> Newest for chronological order.
