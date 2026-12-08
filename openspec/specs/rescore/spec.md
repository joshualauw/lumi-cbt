# rescore Specification

## Purpose

Lets the user set a new belief rating on a thought, seeing the rating it had, and keeps every rating as history so the change over time can be looked back on.

## Requirements

### Requirement: Rescore dialog
Rescoring SHALL happen in a dialog that shows the title Rescore, the anxious thought, the question "How strongly do you believe it now?", a 0 to 10 slider that starts at the thought's latest rating, Cancel and Save. The latest rating SHALL stay marked on the slider's track and written as "Last rating: N" while the user moves the slider.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| RE-001 | Dialog content | user opens the rescore dialog for a thought | it shows Rescore, the anxious thought, the question, the slider, Cancel and Save |
| RE-002 | Starts at the latest rating | user opens the dialog for a thought whose latest rating is 7 | the slider is at 7 |
| RE-003 | Old rating stays visible | user moves the slider away from 7 | the track still marks 7 and the text reads "Last rating: 7" |

### Requirement: Save only a changed rating
Save SHALL be disabled while the slider shows the latest rating, and enabled once it shows a different value. Saving SHALL add the chosen value as the thought's newest belief rating and close the dialog. Cancel SHALL close the dialog and save nothing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| RE-004 | Same value | the slider is at the latest rating | Save is disabled |
| RE-005 | Changed value | user moves the slider to a different value | Save is enabled |
| RE-006 | Back to the same value | user moves the slider away and back to the latest rating | Save is disabled again |
| RE-007 | Save | user saves a changed value | the dialog closes and the thought's current rating is the new value |
| RE-008 | Cancel | user changes the value and cancels | the dialog closes and no rating is added |

### Requirement: Every rating is kept
Each saved rating SHALL be kept with the moment it was given. A rescore SHALL never change or remove an earlier rating.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| RE-009 | History kept | a thought rated 7 at capture is rescored to 4 | it has two ratings, 7 and then 4, each with the moment it was given |
| RE-010 | Given time, not happened time | a thought that happened last week is rescored today | the new rating's time is today |
