# Spec Delta

## REMOVED Requirements

### Requirement: A saved sheet appears after an exercise is saved
**Reason**: The post-save bottom sheet adds an unnecessary step now that every exercise has a read-only view screen.
**Migration**: Saving any exercise navigates straight to that exercise's view screen.

### Requirement: The checkmark animates once and respects reduced motion
**Reason**: The saved sheet and its checkmark animation are removed.
**Migration**: None; saving lands immediately on the exercise view screen.

### Requirement: The sheet leads to the thought or to Diary
**Reason**: The saved sheet navigation step is removed.
**Migration**: Saving an exercise opens its view screen, and going back returns to the thought detail.
