# Spec Delta

## ADDED Requirements

### Requirement: Thought detail lists the exercises done on the thought
Below the belief rating card, the thought detail SHALL show a section titled "Exercises" with a card for each exercise that has a saved record for the thought, in the order the app lists exercises. An exercise with no record SHALL NOT appear. When the thought has no record of any exercise, the section, including its title, SHALL NOT be shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-040 | Section shown | user opens the detail of a thought that has a Detective saved | below the belief rating card an Exercises title is shown with a Detective card |
| TD-041 | Only exercises with a record | a thought has a Detective saved and nothing else | no card is shown for the other exercises |
| TD-042 | App order | a thought has a Detective and a Control check saved | the Control check card is above the Detective card |
| TD-043 | Hidden when empty | user opens the detail of a thought with no exercise saved | no Exercises title and no exercise card are shown |
| TD-044 | Title | the section is shown | its title reads Exercises and not Exercises History |

### Requirement: Each exercise card shows its doneness
Each card SHALL show the exercise's icon, its name and its doneness as "m/n done" on one header line, with the same icon the Exercises area uses. A record with nothing filled SHALL read "0/n done".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-045 | Header | the section shows a Detective card | the card header shows the magnifying-glass icon, the name Detective and the doneness |
| TD-046 | Count | a Detective has a realistic thought and one clue that disproves it | the card reads 2/3 done |
| TD-047 | Empty record | a Detective is saved with nothing filled | the card reads 0/3 done |
| TD-048 | Complete | a Control check has In my control chosen and a reason written | the card reads 2/2 done |

### Requirement: Each card lists the parts that apply
Under its header, each card SHALL list every part of the exercise that applies, in order, one line each with its label. A filled part SHALL show a filled check icon in the primary green, and a missing part an outlined check icon in a soft green. A part that does not apply SHALL NOT be listed. The two states SHALL differ by icon shape as well as colour.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-049 | Part lines | the section shows a Detective card | it lists Clues that make it feel true, Clues that disprove it and A realistic thought, in that order |
| TD-050 | Filled part | a part of the exercise is filled | its line shows a filled check icon in the primary green |
| TD-051 | Missing part | a part of the exercise is missing | its line shows an outlined check icon in a soft green |
| TD-052 | Not applicable | a Control check has In my control chosen | only Whether it is in your control and Why you think so are listed |
| TD-053 | Not colour alone | a card has a filled and a missing part | the two icons have different shapes |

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
| TD-059 | Delete from the form | user deletes the record from the form and confirms | the thought detail is shown without that exercise's card |
| TD-060 | Updated after saving | user saves more of the exercise in the form and chooses Go to thought on the saved sheet | the detail shows the card with the new doneness |
| TD-061 | New exercise appears | user saves an exercise for a thought that had none and chooses Go to thought | the Exercises section shows that exercise |
