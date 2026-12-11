# Spec Delta

## MODIFIED Requirements

### Requirement: The belief rating card shows the latest rating
The belief rating card SHALL have a plain look, like the other cards. Its header SHALL show a gauge ring holding the thought's latest rating as a number, with no "/10", and beside it the title "Belief rating" alongside the band label ("Comfortable" for 1 to 4, "Manageable" for 5 to 7, "Unapproachable" for 8 to 10) in the same color as the gauge ring, with the line "How strongly you believe it now" below them. Below the header SHALL be a View history button and a Rescore button, side by side and of equal width, one above the other when the text is large. A screen reader SHALL read the card as "Belief rating N out of 10, <band>".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-016 | Card content | user opens the detail of a thought whose latest rating is 8 | the card shows a ring holding 8, the title "Belief rating" with "Unapproachable" beside it in the gauge color, the line "How strongly you believe it now" below them, and below the header a View history button and a Rescore button side by side |
| TD-017 | Latest rating | a thought was rated 7 and later 4 | the ring holds 4 and the label beside Belief rating reads Comfortable |
| TD-018 | Spoken label | a thought's latest rating is 8 | the card is read as "Belief rating 8 out of 10, Unapproachable" |
| TD-035 | No "/10" and no icon | user opens a thought's detail | the ring shows only the number, and no "/10" and no head icon are shown on the card |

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
