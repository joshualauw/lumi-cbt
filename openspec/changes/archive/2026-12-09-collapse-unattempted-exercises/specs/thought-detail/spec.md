# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Thought detail lists every exercise`
- TO: `### Requirement: Thought detail lists the exercises done on the thought`

## MODIFIED Requirements

### Requirement: Thought detail lists the exercises done on the thought
Below the belief rating card, the thought detail SHALL show a section titled "Exercises" with a card for each exercise that has a saved record for the thought, in the order the app lists exercises. An exercise with no record SHALL NOT appear in it. When the thought has no record of any exercise, the section, including its title, SHALL NOT be shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-040 | Section shown | user opens the detail of a thought that has a Detective saved | below the belief rating card an Exercises title is shown with a Detective card |
| TD-041 | Only exercises with a record | a thought has a Detective saved and nothing else | no card is shown in the Exercises section for the other exercises |
| TD-042 | App order | a thought has a Detective and a Control check saved | the Control check card is above the Detective card |
| TD-043 | Hidden when empty | user opens the detail of a thought with no exercise saved | no Exercises title and no exercise card are shown |
| TD-044 | Title | the section is shown | its title reads Exercises and not Exercises History |

### Requirement: Cards and part lines are announced
A screen reader SHALL read each part line as its label followed by "filled" or "missing", and each card as its exercise name with its doneness, for example "Detective, 2 of 3 done". A card SHALL be one button of at least 48 high.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-054 | Spoken part | a screen reader reaches a missing part line | it reads the label followed by missing |
| TD-055 | Spoken card | a screen reader reaches a Detective card with 2 of 3 filled | it reads Detective, 2 of 3 done |
| TD-056 | Touch target | the section shows a card | the card is a single button at least 48 high |

### Requirement: A card opens the exercise for the thought
Tapping a card SHALL open that exercise's form for the thought, showing the thought and its saved answers. Back from the form, and deleting the record from it, SHALL return to the thought detail. The saved sheet's behavior is unchanged.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-057 | Open prefilled | user taps the Detective card | the Detective form opens for that thought with its saved clues and statement |
| TD-058 | Back to the detail | user goes back from the form | the thought detail is shown |
| TD-059 | Delete from the form | user deletes the record from the form and confirms | the thought detail is shown without that exercise's card, and the exercise is listed under Not yet attempted |
| TD-060 | Updated after saving | user saves more of the exercise in the form and chooses Go to thought on the saved sheet | the detail shows the card with the new doneness |
| TD-061 | New exercise appears | user saves an exercise for a thought that had none and chooses Go to thought | the Exercises section shows that exercise and Not yet attempted no longer lists it |

## ADDED Requirements

### Requirement: Thought detail has a collapsible Not yet attempted section
At the very bottom of the thought detail, below the Exercises section, a section titled "Not yet attempted (n)" SHALL list the exercises that have no saved record, n being their number. It SHALL be collapsed when the detail opens and SHALL open and close when its header is tapped. When every exercise has a record, it SHALL NOT be shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-068 | Collapsed at the bottom | a thought has a Detective saved and nothing else | below the Exercises section a header reads Not yet attempted (3), and no exercise name is listed under it |
| TD-069 | Only the section | user opens the detail of a thought with no exercise saved | no Exercises title is shown and the header reads Not yet attempted (4) |
| TD-070 | Hidden when all attempted | every exercise has a saved record | no Not yet attempted section is shown |
| TD-071 | Open | user taps the Not yet attempted header | the exercises without a record are listed under it in the order the app lists exercises |
| TD-072 | Close | user taps the header of the open section | the list is hidden again |
| TD-073 | Starts collapsed | user opens the section, goes back to Thoughts and opens the thought again | the section is collapsed |

### Requirement: Not yet attempted rows are lean
Each row in the opened Not yet attempted section SHALL show only the exercise's icon, in a muted style, and the exercise's name. It SHALL NOT show "m/n done", part lines or a "Not yet attempted" text.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-074 | Icon and name only | the section is open | each row shows a muted icon and the exercise name and nothing else |
| TD-075 | Muted icon | the detail shows a card with a record and an open Not yet attempted section | the row's icon is muted, unlike the card's icon |

### Requirement: Not yet attempted is announced
A screen reader SHALL read the header as "Not yet attempted", the number of exercises and "collapsed" or "expanded", for example "Not yet attempted, 2 exercises, collapsed", and each row as the exercise name followed by "not yet attempted". The header and each row SHALL be one button of at least 48 high.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-076 | Spoken header | a screen reader reaches the collapsed header with 2 exercises | it reads Not yet attempted, 2 exercises, collapsed |
| TD-077 | Spoken state | the section is open | the header reads expanded |
| TD-078 | Spoken row | a screen reader reaches the Detective row | it reads Detective, not yet attempted |
| TD-079 | Touch target | the section is open | the header and each row are a single button at least 48 high |

### Requirement: A Not yet attempted row opens the exercise
Tapping a row SHALL open that exercise's form for the thought with nothing filled. Back from the form SHALL return to the thought detail.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-080 | Open empty | user taps the Detective row | the Detective form opens for that thought with nothing filled |
| TD-081 | Back to the detail | user goes back from that form without saving | the thought detail is shown |

## REMOVED Requirements

### Requirement: An exercise with no record reads Not yet attempted
**Reason**: Exercises without a record no longer appear as cards in the Exercises section; they are rows in the collapsible Not yet attempted section.
**Migration**: See "Thought detail has a collapsible Not yet attempted section" and "Not yet attempted rows are lean". TD-062 to TD-067 are retired and not reused.
