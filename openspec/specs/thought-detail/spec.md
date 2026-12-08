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
