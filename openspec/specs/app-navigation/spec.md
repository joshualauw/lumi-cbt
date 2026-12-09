# app-navigation Specification

## Purpose

Defines how the user moves between the app's three top-level areas, Thoughts, Exercises and Settings, and which area opens first, so every later feature has a fixed place to live.

## Requirements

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

### Requirement: App opens on Thoughts
The app SHALL open on the Thoughts area every time it starts.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AN-005 | Fresh start | the app starts | the Thoughts area is shown and Thoughts is marked selected |
| AN-006 | Restart after leaving on Exercises | user closes the app while on Exercises and opens it again | the Thoughts area is shown |
