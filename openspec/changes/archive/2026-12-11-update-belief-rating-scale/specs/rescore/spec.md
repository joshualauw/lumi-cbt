# Spec Delta

## MODIFIED Requirements

### Requirement: Rescore dialog
Rescoring SHALL happen in a dialog that shows the title Rescore, the anxious thought, the question "How strongly do you believe it now?", a 1 to 10 slider that starts at the thought's latest rating (clamping a legacy 0 to 1), Cancel and Save. The current chosen score and its band label (Comfortable, Manageable, or Unapproachable) SHALL be shown in the band color above "Last rating: N", while the latest rating stays marked on the slider's track.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| RE-001 | Dialog content | user opens the rescore dialog for a thought | it shows Rescore, the anxious thought, the question, the 1 to 10 slider, the current score and band label above Last rating, Cancel and Save |
| RE-002 | Starts at the latest rating | user opens the dialog for a thought whose latest rating is 7 | the slider is at 7 and shows 7 · Manageable above Last rating: 7 |
| RE-003 | Old rating stays visible | user moves the slider away from 7 to 3 | the track still marks 7, the band readout shows 3 · Comfortable above Last rating: 7 |
