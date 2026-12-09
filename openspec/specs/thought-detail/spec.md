# thought-detail Specification

## Purpose

Shows one thought on its own page: the thought itself, how its belief rating changed over time, and the actions to edit, delete or rescore it.

## Requirements

### Requirement: Thought detail shows the thought and its ratings
The thought detail SHALL show the situation, the anxious thought and the date and time it happened in a grey card, and below it a belief rating card. It SHALL NOT list every belief rating on the page; the history is opened from the card.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-001 | Thought card | user opens a thought's detail | a grey card shows its situation, anxious thought and the date and time it happened |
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
The belief rating card SHALL have a plain look, like the other cards. Its header SHALL show a gauge ring holding the thought's latest rating as a number, with no "/10", and beside it the title "Belief rating" and the line "How strongly you believe it now". Below the header SHALL be a View history button and a Rescore button, side by side and of equal width, one above the other when the text is large. A screen reader SHALL read the card as "Belief rating N out of 10".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-016 | Card content | user opens the detail of a thought whose latest rating is 8 | the card shows a ring holding 8, the title "Belief rating", the line "How strongly you believe it now", and below them a View history button and a Rescore button side by side |
| TD-017 | Latest rating | a thought was rated 7 and later 4 | the ring holds 4 |
| TD-018 | Spoken label | a thought's latest rating is 8 | the card is read as "Belief rating 8 out of 10" |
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
The ring's arc SHALL be colored by the latest rating: dusty blue-teal for 0 to 3, sage green for 4 to 6 and dusty rose for 7 to 10. The colors SHALL be soft and muted, never bright, and clearly visible against the card. The rest of the card SHALL stay plain, and the number SHALL stay dark and easy to read. The number is always shown, so color is never the only signal.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-020 | Dusty blue-teal | the latest rating is 0 or 3 | the arc is dusty blue-teal |
| TD-021 | Sage green | the latest rating is 4 or 6 | the arc is sage green |
| TD-022 | Dusty rose | the latest rating is 7 or 10 | the arc is dusty rose |
| TD-023 | Plain card, readable number | the card is shown at any rating | only the arc is colored, and the number inside the ring is dark text that is easy to read |
| TD-024 | Color follows a rescore | a thought rated 8 is rescored to 2 | the arc turns dusty blue-teal |

### Requirement: View history is an outlined button
The View history button SHALL have a white background, a thin border, a history icon and its label, and SHALL be at least 48dp tall. The Rescore button beside it SHALL be the filled primary button, also at least 48dp tall.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-025 | Button look | user opens a thought's detail | View history has a white background, a thin border and a history icon, Rescore is filled, and both are at least 48dp tall |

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

### Requirement: An exercise with no record reads Not yet attempted
A card for an exercise with no saved record for the thought SHALL show the exercise's icon in a muted style, and its name on the header line, and the text "Not yet attempted" on its own line below the name. It SHALL NOT show "m/n done" or any part line. A record saved with nothing filled is not this state and keeps the doneness card.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-062 | Unattempted card | a thought has no Detective record | the Detective card shows its name, with Not yet attempted on a line below it |
| TD-063 | No count or parts | a card reads Not yet attempted | it shows no m/n done on the header line and no part line |
| TD-064 | Muted icon | the section shows an unattempted card and a card with a record | the unattempted card's icon is muted, unlike the card with a record |
| TD-067 | Empty record differs | a Detective is saved with nothing filled | its card reads 0/3 done with its part lines, not Not yet attempted |
