# app-navigation Specification

## Purpose

Defines how the user moves between the app's five top-level areas, Thoughts, Exercises, Diary, Supplements and Settings, and which area opens first, so every later feature has a fixed place to live.

## Requirements

### Requirement: Bottom bar switches between the five areas
The app SHALL show a bottom bar with five items, Diary, Thoughts, Supplements, Summary and Settings, in that order, and SHALL show the area for the item the user selects. The bar SHALL stay visible on all five areas.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AN-001 | Bar lists all areas | the app is open | the bottom bar shows Diary, Thoughts, Supplements, Summary and Settings, in that order |
| AN-004 | Bar stays visible | user is on any area | the bottom bar is still visible |
| AN-007 | Open Settings | user taps Settings | the Settings area is shown and Settings is marked selected |
| AN-008 | Back to an area | user taps Thoughts while on Settings | the Thoughts area is shown and Thoughts is marked selected |
| AN-009 | Open Supplements | user taps Supplements | the Supplements area is shown and Supplements is marked selected |
| AN-010 | Supplements before Summary | the app is open | the Supplements item is to the left of the Summary item |
| AN-011 | Open Diary | user taps Diary | the Diary area is shown and Diary is marked selected |
| AN-016 | Diary first | the app is open | the Diary item is the leftmost item, to the left of Thoughts |
| AN-017 | Five items fit | the bar is shown | all five labels are fully visible and each item is at least 48 high |
| AN-018 | No Exercises item | the app is open | no Exercises item is shown in the bottom bar |
| AN-020 | Open Summary | user taps Summary | the Summary area is shown and Summary is marked selected |
| AN-021 | Summary between Supplements and Settings | the app is open | the Summary item is to the right of Supplements and to the left of Settings |

### Requirement: App opens on Diary
The app SHALL open on the Diary area every time it starts. The bottom bar's items and their order SHALL not change.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AN-005 | Fresh start | the app starts | the Diary area is shown and Diary is marked selected |
| AN-014 | Other areas one tap away | the app starts and user taps Thoughts | the Thoughts area is shown and Thoughts is marked selected |
| AN-015 | Bar order unchanged | the app starts | the bottom bar still lists Diary, Thoughts, Supplements, Summary and Settings, in that order |
| AN-019 | Restart after leaving on Thoughts | user closes the app while on Thoughts and opens it again | the Diary area is shown |
| AN-022 | Restart after leaving on Summary | user closes the app while on Summary and opens it again | the Diary area is shown |
