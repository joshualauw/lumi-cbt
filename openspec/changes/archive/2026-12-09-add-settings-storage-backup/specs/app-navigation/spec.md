# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Bottom bar switches between the two areas`
- TO: `### Requirement: Bottom bar switches between the three areas`

## MODIFIED Requirements

### Requirement: Bottom bar switches between the three areas
The app SHALL show a bottom bar with three items, Thoughts, Exercises and Settings, and SHALL show the area for the item the user selects. The bar SHALL stay visible on all three areas.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AN-001 | Bar lists all areas | the app is open | the bottom bar shows Thoughts, Exercises and Settings |
| AN-002 | Open Exercises | user taps Exercises | the Exercises area is shown and Exercises is marked selected |
| AN-003 | Return to Thoughts | user taps Thoughts while on Exercises | the Thoughts area is shown and Thoughts is marked selected |
| AN-004 | Bar stays visible | user is on any area | the bottom bar is still visible |
| AN-007 | Open Settings | user taps Settings | the Settings area is shown and Settings is marked selected |
| AN-008 | Back to an area | user taps Thoughts while on Settings | the Thoughts area is shown and Thoughts is marked selected |
