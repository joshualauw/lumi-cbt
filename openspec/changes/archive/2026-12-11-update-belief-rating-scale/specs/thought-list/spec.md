# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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

## REMOVED Requirements

### Requirement: Card shows no belief rating
**Reason**: Replaced by showing the latest belief rating as a full-size (60dp) gauge ring in its own left column on each thought card so severity is scannable from the Thoughts list.
**Migration**: Use the `Card shows the latest belief rating as a gauge` requirement in `thought-list`.
