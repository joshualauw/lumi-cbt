---
status: done
depends_on: [T002]
---

# Design

## Context

After T002 the picker and form exist but nothing links to them; the Exercises area is still a placeholder (`ExercisesScreen`, a centered word covered by the old AN-008 test). `ThoughtsScreen` brings its own `Scaffold` and `AppBar`, which the Exercises area must match. Thoughts' list rows use `Card.outlined` with `InkWell`, `Spacing` tokens and a `Semantics` wrapper; the new cards should look like their siblings. Behavior is in the `exercise-list` spec and the `app-navigation` delta.

## Goals / Non-Goals

**Goals:**
- Cards in the Exercises area, the Detective intro page, and the no-thoughts message.
- Remove the placeholder and its test.

**Non-Goals:**
- No usage counts, no other exercises, no search or grouping.

## Decisions

- **Catalog** `lib/features/exercises/widgets/exercise_catalog.dart`: a small immutable `ExerciseInfo` (key, name, one-line description, icon, intro text and parts, intro route) and a list holding Detective only. The card list and the intro page read from it, so the next exercise adds an entry and its routes, not a new layout. Detective uses `Icons.search`, the magnifying glass; if `material_ui` ships a different name for it, use the closest equivalent and keep it in the catalog.
- **Card** `ExerciseCard` copies `ThoughtRow`'s shell: `Card.outlined`, `InkWell`, `Spacing.lg` padding, a tonal circle holding the icon (`primaryContainer` and `onPrimaryContainer`), the name in `titleMedium` and the description in muted `bodyMedium`, a chevron on the right. Minimum height 48dp and a `Semantics` button label with the name and description.
- **Exercises screen** is a `Scaffold` with an `AppBar` titled "Exercises", the same shell `ThoughtsScreen` uses, holding a `ListView` of cards with `Spacing.lg` between them; tapping pushes `/exercises/detective`. Without the app bar the first card sat under the status bar, because the area is not wrapped by the bottom-bar shell for the top edge (EL-010).
- **Intro** `ExerciseIntroScreen` at `/exercises/detective`, full-screen: title, what Detective is and its three parts (borrowed wording kept short; the book's "pretend to be a detective" idea, not copied text), then Start (opens `/exercises/detective/pick`). It watches `thoughtsProvider`: with no thoughts it shows the message ("This works on a thought. Capture one first.") and a "Capture a thought" button that pushes `/thoughts/new`, and no Start. The capture screen saves and goes to Thoughts, as it does today, so the user opens the intro again afterwards (EL-009).
- **Placeholder removal:** `ExercisesScreen` is rewritten; the old placeholder test is replaced by tests for the new behavior. The main `app-navigation` spec loses its placeholder requirement at archive.
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [The intro's loading state flashes "no thoughts" before the stream emits] → show nothing (or a spinner) until `thoughtsProvider` has a value; tests settle with fixed fake time, never `pumpAndSettle`, while a spinner can show.
- [Catalog entries carrying UI types in `widgets/`] → acceptable for one small file; it is UI data, not logic.
- [Intro and routes are per exercise] → fine for one exercise; a later exercise adds one route and one catalog entry.
