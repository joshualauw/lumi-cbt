# Spec Delta

## MODIFIED Requirements

### Requirement: Thought detail lists the exercises done on the thought
Below the belief rating card, the thought detail SHALL show a section titled "Exercises" with a card for each exercise that has a saved record for the thought, in the order Control check, Body feelings, Detective, Predict the outcome and Brace yourself. An exercise with no record SHALL NOT appear in it. When the thought has no record of any exercise, the section, including its title, SHALL NOT be shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-040 | Section shown | user opens the detail of a thought that has a Detective saved | below the belief rating card an Exercises title is shown with a Detective card |
| TD-041 | Only exercises with a record | a thought has a Detective saved and nothing else | no card is shown in the Exercises section for the other exercises |
| TD-042 | App order | a thought has a Detective and a Control check saved | the Control check card is above the Detective card |
| TD-043 | Hidden when empty | user opens the detail of a thought with no exercise saved | no Exercises title and no exercise card are shown |
| TD-044 | Title | the section is shown | its title reads Exercises and not Exercises History |
| TD-082 | Canonical order | a thought has all five exercises saved | the cards appear in the order Control check, Body feelings, Detective, Predict the outcome, Brace yourself |

### Requirement: Each exercise card shows its doneness
Each card for an exercise with a saved record SHALL show the exercise's icon, its name and its doneness as "m/n done" on one header line, using a sliders icon for Control check, a standing-figure icon for Body feelings, a magnifying-glass icon for Detective, an eye icon for Predict the outcome and a shield icon for Brace yourself. A record with nothing filled SHALL read "0/n done".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-045 | Header | the section shows a Detective card with a record | the card header shows the magnifying-glass icon, the name Detective and the doneness |
| TD-046 | Count | a Detective has a realistic thought and one clue that disproves it | the card reads 2/3 done |
| TD-047 | Empty record | a Detective is saved with nothing filled | the card reads 0/3 done |
| TD-048 | Complete | a Control check has In my control chosen and a reason written | the card reads 2/2 done |
| TD-083 | Exercise icons | a thought has Control check, Body feelings, Detective, Predict the outcome and Brace yourself saved | they show sliders, standing-figure, magnifying-glass, eye and shield icons respectively |

### Requirement: Thought detail has a collapsible Not yet attempted section
At the very bottom of the thought detail, below the Exercises section, a section titled "Not yet attempted (n)" SHALL list the exercises that have no saved record, n being their number. It SHALL be collapsed when the detail opens and SHALL open and close when its header is tapped. When every exercise has a record, it SHALL NOT be shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-068 | Collapsed at the bottom | a thought has a Detective saved and nothing else | below the Exercises section a header reads Not yet attempted (4), and no exercise name is listed under it |
| TD-069 | Only the section | user opens the detail of a thought with no exercise saved | no Exercises title is shown and the header reads Not yet attempted (5) |
| TD-070 | Hidden when all attempted | every exercise has a saved record | no Not yet attempted section is shown |
| TD-071 | Open | user taps the Not yet attempted header | the exercises without a record are listed under it in the order Control check, Body feelings, Detective, Predict the outcome, Brace yourself |
| TD-072 | Close | user taps the header of the open section | the list is hidden again |
| TD-073 | Starts collapsed | user opens the section, goes back to Thoughts and opens the thought again | the section is collapsed |
