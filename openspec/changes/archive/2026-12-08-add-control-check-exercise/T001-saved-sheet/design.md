---
status: done
depends_on: []
---

# Design

## Context

See proposal.md. The saved sheet is a private `_SavedSheet` in `lib/features/exercises/screens/detective_form_screen.dart`, shown with `showModalBottomSheet` after a Detective save. The same screen then runs the follow-up: Rescore now returns true, the sheet closes, the rescore dialog opens, and the router goes to Thoughts (or the thought detail after a saved rescore). Control check (T003) needs all of it, so the sheet and its follow-up logic must be shared. Behavior stays as specced in `exercise-saved-sheet`.

## Goals / Non-Goals

**Goals:**
- One shared saved sheet and one shared "show it and follow up" function for every exercise.
- The new look and the one-time checkmark animation, with no new library.

**Non-Goals:**
- Next or previous exercise buttons.
- Changing what any button does.

## Decisions

- **Shared function, not just a widget**: `lib/features/exercises/widgets/saved_sheet.dart` holds a `SavedSheet` widget and `showExerciseSavedSheet(context, thought:, message:)`. The function owns the whole follow-up (show the sheet, rescore dialog, go to Thoughts, push the detail), so each exercise screen calls one line after saving. Alternative: copy the 20 lines into each screen; rejected, it is exactly the duplication the user wants to avoid.
- **Message per exercise**: the sheet takes a `message` string, and each exercise's form screen owns its own text as a constant (Detective keeps its current words about the clues). It is not on the catalog entry, because the catalog imports the form screens and a form screen importing the catalog back would be a cycle. Alternative: one generic message; rejected, Detective's mentions the clues and Control check's should mention control.
- **Look**: the sheet keeps the theme's normal surface and text colors. Only the checkmark circle is green (`primary`, with an `onPrimary` check) and it is small, 48dp. Content is centered and buttons are full width as now. All colors come from the theme's `ColorScheme`, nothing hard-coded.
- **Animation, built in only**: a `SavedCheckmark` widget with one `AnimationController` of about 500 ms. The circle scales in with `Curves.easeOutBack` and fades; the check is drawn by a small `CustomPainter` that extracts a growing part of the check `Path` (`PathMetric.extractPath`) over the second half. It runs once on first build and holds its end state. Alternatives: Lottie, `flutter_animate`, Rive; rejected, a new dependency for one short effect and the architecture prefers fewer dependencies. No ARCHITECTURE.md change.
- **Reduced motion**: if `MediaQuery.disableAnimationsOf(context)` is true, the controller starts at its end value. The buttons are never gated on the animation, so they work while it plays.
- **Scenario codes**: Detective's sheet tests change their references from the retired DE-0xx codes to ES-0xx (mapping in the `detective-exercise` delta).

## Risks / Trade-offs

- [The animation never settles and a widget test hangs] → the controller runs once to a fixed end; tests pump a fixed duration instead of `pumpAndSettle` while it runs, as ARCHITECTURE.md Testing requires.
- [`showModalBottomSheet` is closed before the dialog opens, then the screen is gone] → keep the existing order (sheet closed, then dialog, then `router.go`) inside the shared function and cover it with the moved tests.
- [The sheet text no longer fits one line at large text scale] → content scrolls inside the sheet; check with a large text scale in a widget test.
