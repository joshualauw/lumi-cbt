# Spec Delta

## REMOVED Requirements

### Requirement: Sheet after saving sends the user back to Thoughts
**Reason**: The sheet is the same for every exercise, so its rules now belong to the shared `exercise-saved-sheet` capability. Detective keeps showing it after a valid save.
**Migration**: Use `exercise-saved-sheet`: DE-017 is now ES-001, DE-018 is ES-003, DE-020 is ES-007, DE-029 is ES-005, DE-030 is ES-008, DE-031 is ES-009, DE-032 is ES-010, DE-033 is ES-011 and DE-034 is ES-012. The old codes are retired and never reused.
