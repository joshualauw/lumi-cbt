# app-navigation Specification

## Purpose

Defines how the user moves between the app's two top-level areas, Thoughts and Exercises, and which area opens first, so every later feature has a fixed place to live.

## Requirements

### Requirement: Bottom bar switches between the two areas
The app SHALL show a bottom bar with two items, Thoughts and Exercises, and SHALL show the area for the item the user selects. The bar SHALL stay visible on both areas.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AN-001 | Bar lists both areas | the app is open | the bottom bar shows Thoughts and Exercises |
| AN-002 | Open Exercises | user taps Exercises | the Exercises area is shown and Exercises is marked selected |
| AN-003 | Return to Thoughts | user taps Thoughts while on Exercises | the Thoughts area is shown and Thoughts is marked selected |
| AN-004 | Bar stays visible | user is on either area | the bottom bar is still visible |

### Requirement: App opens on Thoughts
The app SHALL open on the Thoughts area every time it starts.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AN-005 | Fresh start | the app starts | the Thoughts area is shown and Thoughts is marked selected |
| AN-006 | Restart after leaving on Exercises | user closes the app while on Exercises and opens it again | the Thoughts area is shown |

### Requirement: Empty areas show a placeholder
Until an area has content, it SHALL show a placeholder that names the area and contains no user data.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AN-007 | Thoughts placeholder | user is on Thoughts | the screen shows the name Thoughts and nothing else |
| AN-008 | Exercises placeholder | user is on Exercises | the screen shows the name Exercises and nothing else |
