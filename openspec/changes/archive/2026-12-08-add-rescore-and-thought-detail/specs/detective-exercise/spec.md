# Spec Delta

## MODIFIED Requirements

### Requirement: Sheet after saving sends the user back to Thoughts
After a successful save, Detective SHALL show a bottom sheet with a prominent Rescore now button and a Not now text button. The sheet SHALL stay until the user dismisses it. Not now, and dismissing the sheet by any means, SHALL open the Thoughts area. Rescore now SHALL close the sheet and then open the rescore dialog for the thought; cancelling the dialog SHALL open the Thoughts area, and saving it SHALL open that thought's detail page, from which Back opens the Thoughts area.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-017 | Sheet appears | user saves a valid Detective | the bottom sheet is shown |
| DE-018 | Sheet stays | the sheet is shown and the user does nothing | the sheet stays on screen |
| DE-020 | Dismissed | user dismisses the sheet by tapping outside it, swiping it down or going back | the Thoughts area opens |
| DE-029 | Sheet buttons | the sheet is shown | it has a prominent Rescore now button and a Not now text button |
| DE-030 | Not now | user taps Not now | the Thoughts area opens |
| DE-031 | Rescore now | user taps Rescore now | the sheet closes and the rescore dialog opens for the thought, never on top of the sheet |
| DE-032 | Dialog cancelled | user cancels the rescore dialog opened from the sheet | the Thoughts area opens |
| DE-033 | Dialog saved | user saves a changed rating in the dialog opened from the sheet | the thought's detail page opens with the new rating first |
| DE-034 | Back from that detail | user goes back from the detail opened after saving | the Thoughts area opens |
