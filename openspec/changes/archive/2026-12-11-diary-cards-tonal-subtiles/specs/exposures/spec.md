# Spec Delta

## MODIFIED Requirements

### Requirement: A day shows its exposures
Under the day panel, the Diary SHALL show an Exposures card for the selected day. It SHALL list that day's exposures in the order they were added, each in a tappable borderless tonal sub-tile with no horizontal dividers, placing the "n/10" score badge on a top row beside the ellipsis menu above full-width situation, anxious thought, and full note text. Tapping an exposure sub-tile SHALL open that thought's detail screen. With none it SHALL say "No exposures this day." The card SHALL show whether or not the day has a diary entry.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EX-001 | Card under the panel | user selects 8 December | an Exposures card is shown below the day panel |
| EX-002 | Row content | 8 December has an exposure to a thought, score 9, note I aced it | the row shows the thought's situation and anxious thought, 9/10 and I aced it |
| EX-003 | Several rows | two thoughts were faced on 8 December | both rows are shown, in the order they were added |
| EX-004 | No note | an exposure has no note | its row shows no empty note area |
| EX-005 | Empty day | the day has no exposures | the card says No exposures this day. and offers Add exposure |
| EX-006 | Without an entry | the day has an exposure and no diary entry | the card lists it and the day panel still says Nothing written for this day. |
| EX-007 | Long note | an exposure has a note of ten lines | every line is shown |
| EX-008 | Another day | user selects another day | the card shows that day's exposures |
| EX-046 | Tonal sub-tiles with top score badge | 8 December has two exposures logged | each exposure sits in a borderless tonal container with no horizontal Divider and shows its n/10 badge above the situation and anxious thought |
| EX-047 | Tap exposure opens thought | user taps an exposure sub-tile on the Diary | that thought's detail screen opens and navigating back returns to the Diary |
