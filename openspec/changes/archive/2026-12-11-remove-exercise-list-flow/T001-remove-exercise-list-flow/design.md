---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md` for motivation and scope, and `ARCHITECTURE.md` for project structure and conventions.

Today the app has five `StatefulShellBranch` destinations (`Thoughts`, `Exercises`, `Diary`, `Supplements`, `Settings`) with `initialLocation: '/diary'`. Every exercise form is registered at `/exercises/<slug>/thought/:thoughtId` and is reachable from both `ThoughtDetailScreen` (`ThoughtExercisesSection`) and `ExercisesScreen` -> `ExercisePickScreen`. Several pieces of plumbing exist solely for the exercise-first path:

- `lib/features/exercises/screens/exercises_screen.dart` and `exercise_pick_screen.dart`
- `lib/features/exercises/widgets/exercise_card.dart` and `lib/features/exercises/logic/picker_order.dart`
- `exerciseDonenessProvider` (`lib/features/exercises/providers/exercise_providers.dart`) and `ExerciseRecordsDao.watchAnswersByThought` (`lib/db/daos/exercise_records_dao.dart`)
- `ExerciseInfo.pickRoute`, `ExerciseInfo.description`, and `exerciseByKey` (`lib/features/exercises/widgets/exercise_catalog.dart`)
- Fallback routes to `/exercises` and `pickRoute` in `lib/features/exercises/widgets/exercise_form_loader.dart` and `lib/features/exercises/widgets/saved_sheet.dart`

## Goals / Non-Goals

**Goals:**
- Leave a single, clean entry path to every exercise: `ThoughtDetailScreen` -> exercise form -> `SavedSheet`.
- Update the bottom navigation bar and shell branches to four ordered areas (`Diary`, `Thoughts`, `Supplements`, `Settings`).
- Route `SavedSheet` secondary action (`Not now`) and every dismissal to `/diary`.
- Remove every file, route, provider, DAO query, catalog field, and test that existed only for the Exercises list or thought picker.
- Keep `lib/shared/` compliant with `ARCHITECTURE.md` (widgets shared by 2+ features).

**Non-Goals:**
- Changing database schema, Drift generated files (`exercise_records_dao.g.dart` only generates table accessors, not query methods), or backup JSON format.
- Changing any exercise form UI, answers codec, doneness logic, intro sheet layout, or `ThoughtExercisesSection` layout.
- Renaming the internal `/exercises/<slug>/thought/:thoughtId` form route paths.
- Merging `ThoughtFormBody` back into `ThoughtForm` (the split still keeps `ThoughtForm` clean between create and edit modes).

## Decisions

1. **Four-tab shell branch order (`Diary`, `Thoughts`, `Supplements`, `Settings`)**
   - Update both `AppShell` (`NavigationBar.destinations`) and `buildRouter` (`StatefulShellRoute.indexedStack.branches`) to put `/diary` at index 0, `/thoughts` at index 1, `/supplements` at index 2, and `/settings` at index 3, keeping `initialLocation: '/diary'`.
   - *Alternative considered*: Keeping `Thoughts` at index 0 (`Thoughts`, `Diary`, `Supplements`, `Settings`). Rejected because Diary is the start screen and there is no longer a 5-tab center position to justify placing it second.

2. **SavedSheet routing: `Go to thought` vs everything else -> `/diary`**
   - In `SavedSheet`, change the secondary `TextButton` label from `'Explore other exercises'` to `'Not now'`.
   - In `showExerciseSavedSheet`, change the `toThought != true` branch from `router.go('/exercises')` to `router.go('/diary')`. Because `showModalBottomSheet<bool>` returns `false` for `Not now` and `null` for tap-outside, swipe-down, and Back, one branch handles all non-`Go to thought` exits consistently.
   - `Go to thought` keeps `router.go('/thoughts')` + `await WidgetsBinding.instance.endOfFrame` + `router.push('/thoughts/${thought.id}')` so pressing Back from `ThoughtDetailScreen` always returns to `ThoughtsScreen`.

3. **Exercise form fallback routes**
   - In `ExerciseFormLoader`, when `thoughtProvider(thoughtId)` emits `null`, change `popOrGo(context, '/exercises')` to `popOrGo(context, '/thoughts')` (matching `ThoughtDetailScreen` and `EditThoughtScreen`).
   - In `confirmAndDeleteExerciseRecord`, remove the `required String pickRoute` parameter (and remove the `pickRoute:` argument from all four form screens) and change `popOrGo(context, pickRoute)` to `popOrGo(context, '/thoughts/$thoughtId')`. When opened from `ThoughtDetailScreen`, `context.canPop()` pops directly back; when deep-linked in tests with no back stack, it lands on that thought's detail screen.

4. **Keep internal form route paths `/exercises/<slug>/thought/:thoughtId`**
   - Remove only the `/exercises` shell branch and `exercise.pickRoute` routes from `router.dart`. Keeping `basePath => '/exercises/$slug'` and `formPath => '$basePath/thought/:thoughtId'` avoids unnecessary churn across `router.dart`, `exercise_catalog.dart`, and existing form/dark-pass/thought-detail tests while never exposing a user-facing URL.

5. **Relocate `CatalogCard` to `lib/features/supplements/widgets/catalog_card.dart`**
   - `ARCHITECTURE.md` reserves `lib/shared/` for widgets shared by 2+ features. Once `ExerciseCard` is deleted, `SupplementsScreen` is the sole caller of `CatalogCard`.
   - Move `lib/shared/catalog_card.dart` -> `lib/features/supplements/widgets/catalog_card.dart` and `test/shared/catalog_card_test.dart` -> `test/features/supplements/widgets/catalog_card_test.dart`, and update the doc comment and import in `supplements_screen.dart`.
   - *No `ARCHITECTURE.md` deviation*: this upholds the existing structure rule.

6. **Prune dead exercise-first plumbing**
   - Delete `exercises_screen.dart`, `exercise_pick_screen.dart`, `exercise_card.dart`, and `picker_order.dart`.
   - In `exercise_catalog.dart`, remove `pickRoute`, `description` (only displayed on `ExerciseCard`; `IntroSheet` uses `about`), and `exerciseByKey` (only called by `exerciseDonenessProvider`).
   - In `exercise_providers.dart`, remove `exerciseDonenessProvider`.
   - In `exercise_records_dao.dart`, remove `watchAnswersByThought`.

7. **Test migration to thought-first entry**
   - Delete the 5 test files that tested only the removed list/picker: `exercises_screen_test.dart`, `exercise_card_tap_test.dart`, `exercise_pick_test.dart`, `exercise_pick_create_test.dart`, `picker_order_test.dart`.
   - Update `app_shell_test.dart` for the four tabs (`Diary` index 0, `Thoughts` index 1, `Supplements` index 2, `Settings` index 3).
   - Update `saved_sheet_test.dart` for `'Not now'` and `/diary` (button tap, tap outside, swipe down, Back, while animating).
   - Update the 4 `*_delete_test.dart`, 3 `*_form_test.dart`, `exercise_info_sheet_test.dart`, and `detective_journey_test.dart` so they open forms from `/thoughts/$thoughtId` (or directly via `formRoute(thoughtId)`) instead of `/exercises/<slug>/pick`.
   - Remove tests for `watchAnswersByThought` in `exercise_records_dao_test.dart` and `exerciseDonenessProvider` in `exercise_providers_test.dart`.
   - Check `test/helpers/doneness_finders.dart` and remove it if no test uses it after picker tests are gone.

## Risks / Trade-offs

- **Tests that implicitly navigated through `/exercises` or `/pick`** → Grep `test/` for `/exercises`, `/pick`, `ExerciseCard`, `ExercisesScreen`, `ExercisePickScreen`, and `Explore other exercises` before running the final suite so no stale helper or assertion survives.
- **Orphaned test helper (`doneness_finders.dart`)** → Check all imports of `doneness_finders.dart` during cleanup; delete it if unused so `flutter analyze` and dead-code hygiene stay clean.
- **No-hardcoded-colors / theme guard tests** → Moving `CatalogCard` stays under `lib/features/`, so theme guard tests continue to scan it automatically.
