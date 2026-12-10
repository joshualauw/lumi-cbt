# exposure-history Specification

## Purpose

Shows, on a thought, every day it was faced with its score and note, and lets the user jump from one of them to that day in the Diary, so the pattern can be read from the thought itself.

## Requirements

### Requirement: Thought detail lists the thought's exposures
The thought detail SHALL show an Exposures section with the number of exposures, after the belief rating card and before the Exercises. It SHALL show the exposures one at a time as cards, oldest at the far left to newest at the far right, opening on the newest, each with its date as weekday, day, month and year, its score as "n/10" and its note in full when there is one. With none it SHALL say "You have not faced this thought yet. Add an exposure from the Diary."

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-001 | Section position | user opens a thought | the Exposures section is below the belief rating card and above the Exercises |
| EH-002 | Title with count | the thought has three exposures | the title reads Exposures with 3 |
| EH-003 | Card content | an exposure on 8 December 2026 has score 6 and a note | its card shows Tuesday 8 December 2026, 6/10 and the note |
| EH-004 | Oldest left, newest right | exposures exist on 24 November, 1 December and 8 December | the section opens on 8 December, and swiping right shows 1 December and then 24 November |
| EH-005 | No note | an exposure has no note | its card shows no empty note area |
| EH-006 | None yet | the thought has no exposures | the section says You have not faced this thought yet. Add an exposure from the Diary. |
| EH-007 | Only this thought | another thought has exposures | none of them is shown here |
| EH-008 | Kept current | an exposure is added in the Diary | the section includes it the next time the thought is opened |

### Requirement: An exposure opens its day in the Diary
Tapping an exposure card SHALL open the Diary on that exposure's month with that day selected, so the day's entry and exposures are shown. The Diary item in the bottom bar SHALL be marked selected.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-009 | Jump | user taps the card for 8 December 2026 | the Diary opens on December 2026 with 8 selected and 8 December shown in the panel |
| EH-010 | Exposure visible | the Diary opens from that card | the Exposures card shows that exposure |
| EH-011 | Older month | user swipes to the card for 24 November 2026 and taps it | the Diary opens on November 2026 with 24 selected |
| EH-012 | Bar | the Diary opens from a card | Diary is marked selected in the bottom bar |

### Requirement: The thought detail only shows exposures
The Exposures section SHALL NOT edit or delete exposures, and SHALL NOT show the belief rating. The belief rating card SHALL NOT show exposure scores. Changes are made in the Diary.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-013 | No actions | the Exposures section is shown | no card has an Edit or Delete action |
| EH-014 | Scales kept apart | the thought detail is shown | the belief rating card shows no exposure score and the Exposures section shows no belief rating |

### Requirement: The exposures are paged with a steady height
The exposure cards SHALL be pages, one per page. Swiping right SHALL show the next older exposure and swiping left the next newer one, and neither SHALL go past the oldest or the newest. Every page SHALL be as tall as the tallest card of the thought, so the section keeps one height while the user swipes and the Exercises below stay where they are. Swiping SHALL NOT stop the page from scrolling up and down.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-017 | Steady height | the thought has eight exposures and one has a long note | the section is the same height on every page and the Exercises section starts at the same place whichever page is shown |
| EH-018 | One exposure | the thought has one exposure | the section shows that card alone, as tall as the card, with no dots and no empty space below it |
| EH-019 | Swipe right is older | user is on the newest page and swipes right | the next older exposure appears from the left, and swiping left brings the newer one back |
| EH-020 | The ends | user is on the oldest page and swipes right, or on the newest page and swipes left | the page does not move |
| EH-021 | Long note in full | an exposure has a note of several lines | its card shows the whole note and nothing is cut off |
| EH-022 | Page still scrolls | user drags up or down starting on a card | the thought detail scrolls and the section does not change page |

### Requirement: The Exposures section is accessible
Each exposure card SHALL be one button of at least 48 high, read aloud as its position as "Exposure n of total", its date, its score as "n out of 10", its note and that it opens in the Diary. The dots SHALL be hidden from screen readers, because the card already says where it is.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-015 | Touch target | the section is shown | each card is a single button at least 48 high |
| EH-016 | Spoken card | a screen reader reaches the card for 8 December, the third of eight, with score 6 | it reads Exposure 3 of 8, Tuesday 8 December 2026, 6 out of 10, the note, and opens in Diary |
| EH-023 | Dots not announced | a screen reader moves through the section | it reaches the cards and not the dots |

### Requirement: Windowed dots show where the user is
Below the cards, one dot SHALL stand for each exposure, from the oldest at the left to the newest at the right, with the current one larger and in the primary colour. At most 7 dots SHALL show, the window sliding so the current dot stays in the middle unless an end of the list is reached. With more exposures than dots, a dot at a window edge that has more exposures beyond it SHALL be drawn smaller. With one exposure there SHALL be no dots.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-024 | All dots | the thought has three exposures and the newest is shown | three dots show, the right one is the current, and none is small |
| EH-025 | Seven fit | the thought has seven exposures | seven dots show and none is small, whichever page is shown |
| EH-026 | Newest of eight | the thought has eight exposures and the newest is shown | seven dots show for the seven newest, the current is at the far right and the left dot is small |
| EH-027 | Middle of twelve | the thought has twelve exposures and the sixth from the oldest is shown | seven dots show with the current in the middle and both outer dots small |
| EH-028 | Oldest of twelve | the thought has twelve exposures and the oldest is shown | seven dots show for the seven oldest, the current is at the far left and the right dot is small |
| EH-029 | Window slides | user swipes from the middle of twelve to the next older exposure | the dots move by one so the current dot is still in the middle |
| EH-030 | One exposure | the thought has one exposure | no dots are shown |

### Requirement: Tapping a dot shows that exposure
Tapping a visible dot SHALL show the exposure it stands for, a small dot included, and the window SHALL then slide as it does when swiping. Each dot SHALL have a tap area at least 48 high and at least 40 wide, even though the dot itself is much smaller.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-031 | Jump to a dot | user taps the dot three places to the left of the current one | the card for that older exposure is shown |
| EH-032 | Small dot | user taps a small outer dot | its exposure is shown and the window slides so that dot is in the middle, or at the end |
| EH-033 | Tap area | the dots are shown | each has a tap area at least 48 high and 40 wide |
