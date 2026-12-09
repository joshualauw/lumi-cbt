# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Bottom bar switches between the four areas`
- TO: `### Requirement: Bottom bar switches between the five areas`

## MODIFIED Requirements

### Requirement: Bottom bar switches between the five areas
The app SHALL show a bottom bar with five items, Thoughts, Exercises, Diary, Supplements and Settings, in that order, and SHALL show the area for the item the user selects. The bar SHALL stay visible on all five areas.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AN-001 | Bar lists all areas | the app is open | the bottom bar shows Thoughts, Exercises, Diary, Supplements and Settings, in that order |
| AN-002 | Open Exercises | user taps Exercises | the Exercises area is shown and Exercises is marked selected |
| AN-003 | Return to Thoughts | user taps Thoughts while on Exercises | the Thoughts area is shown and Thoughts is marked selected |
| AN-004 | Bar stays visible | user is on any area | the bottom bar is still visible |
| AN-007 | Open Settings | user taps Settings | the Settings area is shown and Settings is marked selected |
| AN-008 | Back to an area | user taps Thoughts while on Settings | the Thoughts area is shown and Thoughts is marked selected |
| AN-009 | Open Supplements | user taps Supplements | the Supplements area is shown and Supplements is marked selected |
| AN-010 | Supplements before Settings | the app is open | the Supplements item is to the left of the Settings item |
| AN-011 | Open Diary | user taps Diary | the Diary area is shown and Diary is marked selected |
| AN-012 | Diary in the middle | the app is open | the Diary item is to the right of Exercises and to the left of Supplements |
| AN-013 | Five items fit | the bar is shown | all five labels are fully visible and each item is at least 48 high |
