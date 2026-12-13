# Spec Delta

## ADDED Requirements

### Requirement: Tapping an exposure card opens its exposure detail
Tapping an exposure card in the thought detail's Exposures section SHALL open that exposure's detail screen, and navigating back SHALL return to the thought detail screen.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-034 | Open exposure detail | user taps the exposure card for 8 December 2026 on thought detail | Exposure detail opens for that exposure |
| EH-035 | Back returns to thought | user presses back from Exposure detail opened via thought detail | thought detail is shown again |

## MODIFIED Requirements

### Requirement: The thought detail only shows exposures
The Exposures section SHALL NOT edit or delete exposures directly on its cards, and SHALL NOT show the belief rating. The belief rating card SHALL NOT show exposure scores.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-013 | No actions | the Exposures section is shown | no card has an Edit or Delete action |
| EH-014 | Scales kept apart | the thought detail is shown | the belief rating card shows no exposure score and the Exposures section shows no belief rating |

### Requirement: The Exposures section is accessible
Each exposure card SHALL be one button of at least 48 high, read aloud as its position as "Exposure n of total", its date, its score as "n out of 10", its note and that it opens exposure detail. The dots SHALL be hidden from screen readers, because the card already says where it is.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-015 | Touch target | the section is shown | each card is a single button at least 48 high |
| EH-023 | Dots not announced | a screen reader moves through the section | it reaches the cards and not the dots |
| EH-036 | Spoken card | a screen reader reaches the card for 8 December, the third of eight, with score 6 | it reads Exposure 3 of 8, Tuesday 8 December 2026, 6 out of 10, the note, and opens exposure detail |

## REMOVED Requirements

### Requirement: An exposure opens its day in the Diary
**Reason**: Tapping an exposure card from Thought detail now opens the dedicated Exposure detail screen instead of jumping to the Diary.
**Migration**: Replaced by `Tapping an exposure card opens its exposure detail` (`EH-034`, `EH-035`). Codes `EH-009` through `EH-012` and `EH-016` are retired and never reused.
