---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md` for motivation and scope, and `ARCHITECTURE.md` for project structure and conventions.

Today every exercise (`Control check`, `Body feelings`, `Detective`, `Brace yourself`) has a single route `/exercises/<slug>/thought/:thoughtId` rendering a `*_FormScreen` backed by `ExerciseFormLoader`. Both `ThoughtExerciseCard` (attempted) and `NotYetAttemptedRow` (unattempted) navigate to that form, the form's app bar holds `[ExerciseInfoButton, if (hasSavedRecord) DeleteIconButton]`, and saving calls `showExerciseSavedSheet(...)` (`saved_sheet.dart` + `saved_checkmark.dart`).

Meanwhile, thoughts (`ThoughtDetailScreen` -> `EditThoughtScreen`) and form-based supplements (`ThingsILikeScreen`, `AssertivenessRegulatorScreen`) already separate a clean read-only view screen from an edit screen, using `EditIconButton` (`lib/shared/edit_action.dart`), `DeleteIconButton` (`lib/shared/delete_action.dart`), `Card.outlined`, and `onSurfaceVariant` muted empty copy.

## Goals / Non-Goals

**Goals:**
- Provide a clean, read-only View screen for all four exercises sharing one consistent scaffold and section-card visual language.
- Place `[Info, Edit, Delete]` in the View screen app bar (in that exact order) and `[Info]` only in the Edit screen app bar.
- Route attempted exercises from `ThoughtDetailScreen` to View mode and unattempted exercises directly to Edit mode.
- Remove `SavedSheet` and `SavedCheckmark` completely, routing every save straight to the exercise's View screen with a clean back stack.
- Keep `lib/features/exercises/screens/` (8 files: 4 view + 4 edit) and `lib/features/exercises/widgets/` (<= 7 files) compact and aligned with `ARCHITECTURE.md`.

**Non-Goals:**
- Changing database tables, DAOs, Drift generated files, answer codecs, doneness calculation, or Backup JSON format.
- Changing any exercise's form questions, fields, hints, validation, or intro sheet content.
- Changing `ThoughtDetailScreen`'s Exercises / `Not yet attempted` card layout or doneness presentation.

## Decisions

1. **Route layout mirroring Thoughts (`/thoughts/:id` and `/thoughts/:id/edit`)**
   - Update `ExerciseInfo` (`lib/features/exercises/widgets/exercise_catalog.dart`) to register both screens per exercise:
     - `viewPath => '$basePath/thought/:thoughtId'` and `viewRoute(int thoughtId) => '$basePath/thought/$thoughtId'` -> `viewBuilder(thoughtId)`
     - `editPath => '$basePath/thought/:thoughtId/edit'` and `editRoute(int thoughtId) => '$basePath/thought/$thoughtId/edit'` -> `formBuilder(thoughtId)`
   - Register both `GoRoute`s per catalog entry in `lib/app/router.dart`.
   - `ThoughtExerciseCard` (`thought_exercises_section.dart`) pushes `exercise.viewRoute(thoughtId)`.
   - `NotYetAttemptedRow` (`not_yet_attempted_row.dart`) pushes `exercise.editRoute(thoughtId)`.
   - *Alternative considered*: Using a single screen with an in-place `_isEditing` toggle. Rejected because separate View and Edit routes match `Thoughts`, `ThingsILike`, and `AssertivenessRegulator`, give native Android Back behavior ("discard edits and return to View"), and keep `ExerciseFormLoader`'s single-load editing state cleanly isolated from live Drift stream updates on View.

2. **Save navigation without `SavedSheet`**
   - Delete `lib/features/exercises/widgets/saved_sheet.dart` and `lib/features/exercises/widgets/saved_checkmark.dart`.
   - In each `*_FormScreenState`, capture `late final bool _hadRecord = widget.hasSavedRecord;` once in `initState()` (before any save can cause `ExerciseFormLoader` to rebuild with `record != null`).
   - After `saveRecord(...)` completes and `mounted` is checked:
     - If `_hadRecord && context.canPop()`: call `context.pop()` to return directly to the View screen underneath (whose Drift stream updates immediately).
     - Otherwise (opened from `Not yet attempted`, or deep-linked directly to `/edit` with no View underneath): call `context.pushReplacement(exercise.viewRoute(widget.thought.id))`, replacing the Edit screen on the stack with the View screen so Back from View lands directly on `ThoughtDetailScreen`.
   - *Alternative considered*: Always calling `context.pushReplacement(viewRoute)` even when opened from View. Rejected because that would leave two View screens on the stack (`ThoughtDetail -> View -> View`).

3. **Shared View loader, scaffold, and read-only section widgets**
   - Add `lib/features/exercises/widgets/exercise_view_scaffold.dart` containing `ExerciseViewScaffold<T>`:
     - Listens to `thoughtProvider(thoughtId)`: when `next.hasValue && next.value == null`, calls `popOrGo(context, '/thoughts')`.
     - Listens to `recordProvider(thoughtId)`: when `next.hasValue && next.value == null` and `ref.read(thoughtProvider(thoughtId)).value != null`, calls `popOrGo(context, '/thoughts/$thoughtId')`. Also checks on initial data: if `record.value == null` after both providers resolve, schedules a post-frame `popOrGo(context, '/thoughts/$thoughtId')` (guarded by a flag so it runs at most once) and returns an empty `Scaffold()`.
     - Renders `AppBar` with `title: Text(exercise.name)` and `actions`:
       1. `ExerciseInfoButton(exercise)` (`About <name>`)
       2. `EditIconButton(tooltip: 'Edit ${exercise.name}', onPressed: () => context.push(exercise.editRoute(thoughtId)))`
       3. `DeleteIconButton(tooltip: 'Delete ${exercise.name}', onPressed: () => confirmAndDeleteExerciseRecord(...))`
     - Renders `SafeArea` -> `ListView(padding: EdgeInsets.all(Spacing.lg))` starting with `ThoughtQuoteCard(thought: thought)` followed by `SizedBox(height: Spacing.xl)` and the exercise-specific section children.
   - Simplify `confirmAndDeleteExerciseRecord` in `exercise_form_loader.dart` (or move to `exercise_view_scaffold.dart`): after confirmation, delete the record; let `ExerciseViewScaffold`'s reactive listener close the view back to `ThoughtDetailScreen` (avoiding double-pop, matching `confirmAndDeleteThought` + `ThoughtDetailScreen`).
   - Add `lib/features/exercises/widgets/exercise_view_sections.dart` with small, theme-token-only widgets:
     - `ExerciseChoiceSection`: `titleMedium` heading + either a left-aligned tonal pill (`secondaryContainer` / `onSecondaryContainer`, `BorderRadius.circular(999)`, `labelLarge` weight 600, matching `DailyBasicsCard`) or muted `'Not chosen yet'` (`bodyMedium`, `onSurfaceVariant`).
     - `ExerciseTextSection`: `titleMedium` heading + either `Card.outlined(margin: EdgeInsets.zero)` with `Padding(Spacing.lg)` and `bodyLarge` full text (matching `AssertivenessRegulatorScreen`), or muted `'Not written yet'`.
     - `ExerciseListSection`: `titleMedium` heading + stacked `Card.outlined` items separated by `Spacing.sm` (full `bodyLarge` text), or muted `'None written yet'`.
     - `ExerciseMutedEmpty`: shared helper for `onSurfaceVariant` `bodyMedium` empty text so `BodyFeelingsScreen` reuses the exact same styling for `'None chosen yet'`.

4. **Per-exercise View screen mapping**
   - `ControlCheckScreen` (`lib/features/exercises/screens/control_check_screen.dart`):
     - `ExerciseChoiceSection('Is this in your control?', controlLabel)`
     - `ExerciseTextSection('Why?', answers.reason)`
     - If `answers.control == ControlLevel.partly || answers.control == ControlLevel.outside`: `ExerciseTextSection("What could help me let go of the part I can't control?", answers.letGo)`
   - `BodyFeelingsScreen` (`lib/features/exercises/screens/body_feelings_screen.dart`):
     - Heading `'Where do you feel it?'`: if `answers.places.isEmpty`, `ExerciseMutedEmpty('None chosen yet')`; otherwise stacked `Card.outlined` items in `BodyPlace.values` order (matching saved list order), each showing `place.label` (`titleSmall`, `colors.primary`) and—only when `entry.text.isNotEmpty`—`SizedBox(height: Spacing.xs)` + `Text(entry.text, style: theme.textTheme.bodyLarge)`.
     - `ExerciseChoiceSection('How strong is it?', answers.strength?.label)`
   - `DetectiveScreen` (`lib/features/exercises/screens/detective_screen.dart`):
     - `ExerciseListSection('Clues that make it feel true', answers.trueClues)`
     - `ExerciseListSection('Clues that disprove it', answers.disproveClues)`
     - `ExerciseTextSection('A realistic thought', answers.statement)`
   - `BraceYourselfScreen` (`lib/features/exercises/screens/brace_yourself_screen.dart`):
     - Four `ExerciseTextSection` blocks with the exact four questions from `BraceYourselfFormScreen` in order.

5. **Edit screen cleanup**
   - Keep `ExerciseInfoButton(exercise)` as the sole app bar action on all four `*_FormScreen`s so users opening from `Not yet attempted` can still read the exercise intro before filling it out.
   - Remove `DeleteIconButton` and `_delete()` from all four `*_FormScreen`s (Delete now lives exclusively on the View screens).
   - Keep each Edit screen's title as the exercise name (`Control check`, `Body feelings`, `Detective`, `Brace yourself`) so starting a new exercise from `Not yet attempted` reads naturally without a premature "Edit" prefix.

6. **No `ARCHITECTURE.md` deviation**
   - Uses only existing libraries (`material_ui`, `go_router`, `flutter_riverpod`, Drift), existing `lib/theme/` tokens (no hard-coded colors), and stays within the feature folder structure (`screens/` = 8 files, `widgets/` = 7 files).

## Risks / Trade-offs

- **Double-pop on delete** → If both `confirmAndDeleteExerciseRecord` and `ExerciseViewScaffold`'s `recordProvider` listener called `popOrGo`, deleting from View could pop past `ThoughtDetailScreen`. Mitigation: `confirmAndDeleteExerciseRecord` only awaits `deleteRecord(...)`, and `ExerciseViewScaffold` owns closing via a single guarded `popOrGo` check (same pattern as `confirmAndDeleteThought` + `ThoughtDetailScreen`).
- **`hasSavedRecord` flipping mid-save** → Saving a new record triggers Drift's stream before `_save()` returns. Mitigation: capture `_hadRecord` once in `initState()` so `_save()` reliably chooses `context.pop()` vs `context.pushReplacement(...)`.
- **Existing tests expecting `SavedSheet` or Delete on form routes** → Update all four `*_form_test.dart`, all four `*_delete_test.dart`, `exercise_info_sheet_test.dart`, `thought_exercises_section_test.dart`, `thought_detail_test.dart`, `dark_pass_test.dart`, and `detective_journey_test.dart`, delete `saved_sheet_test.dart` and `saved_checkmark_test.dart`, and add view-screen tests covering every new scenario code.
