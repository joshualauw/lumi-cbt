# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Thought detail lists the exercises done on the thought`
- TO: `### Requirement: Thought detail lists every exercise`

## MODIFIED Requirements

### Requirement: Thought detail lists every exercise
Below the belief rating card, the thought detail SHALL show a section titled "Exercises" with a card for every exercise, in the order the app lists exercises, whether or not the thought has a saved record of it. The section, including its title, SHALL always be shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-040 | Section shown | user opens the detail of a thought that has a Detective saved | below the belief rating card an Exercises title is shown with a Detective card |
| TD-041 | Every exercise listed | a thought has a Detective saved and nothing else | a card is shown for each of the other exercises as well |
| TD-042 | App order | a thought has a Detective and a Control check saved | the Control check card is above the Detective card |
| TD-043 | Shown when empty | user opens the detail of a thought with no exercise saved | the Exercises title and a card for every exercise are shown |
| TD-044 | Title | the section is shown | its title reads Exercises and not Exercises History |

### Requirement: Each exercise card shows its doneness
Each card for an exercise with a saved record SHALL show the exercise's icon, its name and its doneness as "m/n done" on one header line, with the same icon the Exercises area uses. A record with nothing filled SHALL read "0/n done".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-045 | Header | the section shows a Detective card with a record | the card header shows the magnifying-glass icon, the name Detective and the doneness |
| TD-046 | Count | a Detective has a realistic thought and one clue that disproves it | the card reads 2/3 done |
| TD-047 | Empty record | a Detective is saved with nothing filled | the card reads 0/3 done |
| TD-048 | Complete | a Control check has In my control chosen and a reason written | the card reads 2/2 done |

### Requirement: Each card lists the parts that apply
Under its header, each card for an exercise with a saved record SHALL list every part of the exercise that applies, in order, one line each with its label. A filled part SHALL show a filled check icon in the primary green, and a missing part an outlined check icon in a soft green. A part that does not apply SHALL NOT be listed. The two states SHALL differ by icon shape as well as colour.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-049 | Part lines | the section shows a Detective card with a record | it lists Clues that make it feel true, Clues that disprove it and A realistic thought, in that order |
| TD-050 | Filled part | a part of the exercise is filled | its line shows a filled check icon in the primary green |
| TD-051 | Missing part | a part of the exercise is missing | its line shows an outlined check icon in a soft green |
| TD-052 | Not applicable | a Control check has In my control chosen | only Whether it is in your control and Why you think so are listed |
| TD-053 | Not colour alone | a card has a filled and a missing part | the two icons have different shapes |

### Requirement: Cards and part lines are announced
A screen reader SHALL read each part line as its label followed by "filled" or "missing", each card with a record as its exercise name with its doneness, for example "Detective, 2 of 3 done", and each card without a record as its exercise name followed by "not yet attempted". A card SHALL be one button of at least 48 high.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-054 | Spoken part | a screen reader reaches a missing part line | it reads the label followed by missing |
| TD-055 | Spoken card | a screen reader reaches a Detective card with 2 of 3 filled | it reads Detective, 2 of 3 done |
| TD-056 | Touch target | the section shows a card | the card is a single button at least 48 high |
| TD-065 | Spoken unattempted card | a screen reader reaches a Detective card with no record | it reads Detective, not yet attempted |

### Requirement: A card opens the exercise for the thought
Tapping a card SHALL open that exercise's form for the thought, showing the thought and its saved answers, or empty when there is no record. Back from the form, and deleting the record from it, SHALL return to the thought detail. The saved sheet's behavior is unchanged.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-057 | Open prefilled | user taps the Detective card | the Detective form opens for that thought with its saved clues and statement |
| TD-058 | Back to the detail | user goes back from the form | the thought detail is shown |
| TD-059 | Delete from the form | user deletes the record from the form and confirms | the thought detail is shown and that exercise's card reads Not yet attempted |
| TD-060 | Updated after saving | user saves more of the exercise in the form and chooses Go to thought on the saved sheet | the detail shows the card with the new doneness |
| TD-061 | Newly attempted exercise | user saves an exercise for a thought that had none and chooses Go to thought | that exercise's card shows its doneness and part lines instead of Not yet attempted |
| TD-066 | Open an unattempted exercise | user taps the card of an exercise with no record | that exercise's form opens for the thought with nothing filled |

## ADDED Requirements

### Requirement: An exercise with no record reads Not yet attempted
A card for an exercise with no saved record for the thought SHALL show the exercise's icon in a muted style, and its name on the header line, and the text "Not yet attempted" on its own line below the name. It SHALL NOT show "m/n done" or any part line. A record saved with nothing filled is not this state and keeps the doneness card.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-062 | Unattempted card | a thought has no Detective record | the Detective card shows its name, with Not yet attempted on a line below it |
| TD-063 | No count or parts | a card reads Not yet attempted | it shows no m/n done on the header line and no part line |
| TD-064 | Muted icon | the section shows an unattempted card and a card with a record | the unattempted card's icon is muted, unlike the card with a record |
| TD-067 | Empty record differs | a Detective is saved with nothing filled | its card reads 0/3 done with its part lines, not Not yet attempted |
