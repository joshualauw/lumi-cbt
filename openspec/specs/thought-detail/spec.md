# thought-detail Specification

## Purpose

Shows one thought on its own page: the thought itself, how its belief rating changed over time, and the actions to edit, delete or rescore it.

## Requirements

### Requirement: Thought detail shows the thought and its ratings
The thought detail SHALL show the situation, the anxious thought and the date and time it was saved in a grey card, and below it a belief rating card. It SHALL NOT list every belief rating on the page; the history is opened from the card.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-001 | Thought card | user opens a thought's detail | a grey card shows its situation, anxious thought and the date and time it was saved |
| TD-005 | Back to the list | user goes back from the detail | the Thoughts list is shown |
| TD-006 | Missing thought | the detail is opened for a thought that does not exist | it closes and the Thoughts list is shown |
| TD-019 | No list of ratings | user opens the detail of a thought with several ratings | no "Belief ratings" title and no card for each rating are shown on the page |

### Requirement: Thought detail has edit and delete actions
The detail's app bar SHALL show a pencil Edit icon to the left of the trash Delete icon at the top right. Edit SHALL open the edit form for the thought, and saving or leaving the form SHALL return to the detail. Delete SHALL behave exactly as the card menu's Delete: the same confirmation first, and on confirm the thought is deleted and the Thoughts list is shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-007 | Icons | user opens a thought's detail | the pencil and then the trash icon are shown at the top right |
| TD-008 | Edit | user taps the pencil | the edit form opens with the thought's text |
| TD-009 | Back from edit | user saves or leaves the edit form opened from the detail | the detail is shown with the current text |
| TD-010 | Delete confirmed | user taps the trash icon and confirms | the thought is deleted and the Thoughts list is shown without it |
| TD-011 | Delete cancelled | user taps the trash icon and cancels | the detail stays as it was |
| TD-012 | Delete from edit | user deletes the thought from an edit form opened from the detail | the Thoughts list is shown without it |

### Requirement: Thought detail can rescore
The belief rating card's Rescore button SHALL open the rescore dialog for the thought, and saving SHALL stay on the detail with the card showing the new rating.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-034 | Rescore from the detail | user taps Rescore, changes the value and saves | the detail stays open and the card shows the new rating |

### Requirement: Thought detail does not show priority
The thought detail SHALL NOT show a thought's priority in any form: no flag, no label and no text.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-015 | Priority hidden | user opens the detail of a thought with priority High | no flag, label or text about priority is shown |

### Requirement: The belief rating card shows the latest rating
The belief rating card SHALL have a plain look, like the other cards. Its header SHALL show a gauge ring holding the thought's latest rating as a number, with no "/10", and beside it the title "Belief rating" alongside the band label ("Comfortable" for 1 to 4, "Manageable" for 5 to 7, "Unapproachable" for 8 to 10) in the same color as the gauge ring, with the line "How strongly you believe it now" below them. Below the header SHALL be a View history button and a Rescore button, side by side and of equal width, one above the other when the text is large. A screen reader SHALL read the card as "Belief rating N out of 10, <band>".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-016 | Card content | user opens the detail of a thought whose latest rating is 8 | the card shows a ring holding 8, the title "Belief rating" with "Unapproachable" beside it in the gauge color, the line "How strongly you believe it now" below them, and below the header a View history button and a Rescore button side by side |
| TD-017 | Latest rating | a thought was rated 7 and later 4 | the ring holds 4 and the label beside Belief rating reads Comfortable |
| TD-018 | Spoken label | a thought's latest rating is 8 | the card is read as "Belief rating 8 out of 10, Unapproachable" |
| TD-035 | No "/10" and no icon | user opens a thought's detail | the ring shows only the number, and no "/10" and no head icon are shown on the card |

### Requirement: The ring fills in proportion to the rating
The gauge ring SHALL show the latest rating as an arc over a light neutral track, starting at the top and running clockwise, filling the rating out of 10 of the ring.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-036 | Half | the latest rating is 5 | the arc fills half of the ring |
| TD-037 | Full | the latest rating is 10 | the arc fills the whole ring |
| TD-038 | Empty | the latest rating is 0 | no arc is drawn, only the track |

### Requirement: The gauge ring is softly colored by the rating
The ring's arc SHALL be colored by the latest rating: muted green for 1 to 4 (Comfortable), muted yellow for 5 to 7 (Manageable), and muted red for 8 to 10 (Unapproachable). Legacy 0 ratings SHALL also use muted green (Comfortable). The colors SHALL be soft and muted, never bright, and clearly visible against the card. The number SHALL stay dark and easy to read, and the band name beside Belief rating SHALL share the ring's color.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-020 | Muted green | the latest rating is 1 or 4 | the arc and band label are muted green and the label reads Comfortable |
| TD-021 | Muted yellow | the latest rating is 5 or 7 | the arc and band label are muted yellow and the label reads Manageable |
| TD-022 | Muted red | the latest rating is 8 or 10 | the arc and band label are muted red and the label reads Unapproachable |
| TD-023 | Plain card, readable number | the card is shown at any rating | the card stays plain and the number inside the ring is dark text that is easy to read |
| TD-024 | Color follows a rescore | a thought rated 8 is rescored to 3 | the arc and band label turn muted green and read Comfortable |

### Requirement: View history is a tonal button
The View history button SHALL be a tonal button with a light green fill, no border, a history icon and its label, and SHALL be at least 48dp tall. The Rescore button beside it SHALL be the filled primary button, also at least 48dp tall.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-025 | Button look | user opens a thought's detail | View history is a tonal button with a light green fill, no border and a history icon, Rescore is filled, and both are at least 48dp tall |

### Requirement: View history opens a timeline of the ratings
View history SHALL open a modal bottom sheet titled "Belief rating history" with a vertical timeline of every belief rating of the thought, the latest on top and the oldest at the bottom. Each row SHALL be a plain circle holding the rating, with the date and time it was given beside it, and consecutive circles SHALL be joined by an upward arrow from the older to the newer. The circles SHALL NOT be colored by the rating. The sheet SHALL close by tapping outside it, swiping it down or going back.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-026 | Opens a sheet | user taps View history | a sheet titled "Belief rating history" opens over the detail |
| TD-027 | Latest on top | a thought was rated 7 and later 4 | the timeline shows 4 above 7 |
| TD-028 | Row content | a rating of 4 was given at 08/12/2026 18:40 | its row shows a circle holding 4 and 08/12/2026 18:40 beside it |
| TD-029 | Arrows | a thought has three ratings | an upward arrow joins each pair of consecutive circles, two in all |
| TD-030 | One rating | a thought has only its capture rating | the timeline shows that one circle and no arrow |
| TD-031 | Closes | user taps outside the sheet, swipes it down or goes back | the sheet closes and the detail is shown |
| TD-032 | After a rescore | a thought is rescored and the history is opened again | the new rating is on top |
| TD-039 | Circles not colored | a thought was rated 2 and later 9 | both circles have the same plain look, with no color tied to the rating |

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
A screen reader SHALL read each part line as its label followed by "filled" or "missing", and each card as its exercise name with its doneness, for example "Detective, 2 of 3 done". A card SHALL be one button of at least 48 high.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-054 | Spoken part | a screen reader reaches a missing part line | it reads the label followed by missing |
| TD-055 | Spoken card | a screen reader reaches a Detective card with 2 of 3 filled | it reads Detective, 2 of 3 done |
| TD-056 | Touch target | the section shows a card | the card is a single button at least 48 high |

### Requirement: A card opens the exercise for the thought
Tapping a card SHALL open that exercise's view screen for the thought, showing the thought and its saved answers read-only. Back from the view screen, and deleting the record from it, SHALL return to the thought detail. Saving an exercise from its edit screen SHALL open its view screen, and going back from there SHALL return to the thought detail.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-057 | Open view | user taps the Detective card | the Detective view screen opens for that thought with its saved clues and statement read-only |
| TD-058 | Back to the detail | user goes back from the view screen | the thought detail is shown |
| TD-059 | Delete from view | user deletes the record from the view screen and confirms | the thought detail is shown without that exercise's card, and the exercise is listed under Not yet attempted |
| TD-060 | Updated after saving | user edits and saves more of the exercise, then goes back from the view screen | the detail shows the card with the new doneness |
| TD-061 | New exercise appears | user opens an exercise from Not yet attempted, saves it, and goes back from the view screen | the Exercises section shows that exercise and Not yet attempted no longer lists it |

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
