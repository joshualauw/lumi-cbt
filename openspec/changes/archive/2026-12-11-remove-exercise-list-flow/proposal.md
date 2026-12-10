# Proposal

## Why

In practice, every exercise starts from a saved thought on its detail page and returns there—the dedicated Exercises tab and its thought picker are never used. Keeping an unused second entry path adds an extra bottom-bar tab, an extra screen and picker flow to maintain, and a post-save button ("Explore other exercises") that sends the user somewhere they do not want to go.

## What Changes

- **Remove the Exercises top-level area and its thought picker** entirely: the Exercises bottom-bar tab, the exercise list screen, the shared thought picker (including inline thought creation from the picker), their routes (`/exercises` and `/exercises/<slug>/pick`), their dead providers/queries/helpers, and their specs. **BREAKING**: exercises can no longer be launched from a standalone Exercises tab or thought picker; they are opened exclusively from a thought's detail screen.
- **Reorder the four remaining bottom-bar tabs**: `Diary`, `Thoughts`, `Supplements`, `Settings` (Diary moves to the first position since the app always opens on Diary and there is no longer a five-tab center slot).
- **Update the exercise saved sheet**: rename the secondary text button from `Explore other exercises` to `Not now`, and route `Not now` and every dismissal (tap outside, swipe down, Back) to `Diary` (`/diary`) instead of `/exercises`. `Go to thought` is unchanged (opens the thought's detail with `Thoughts` behind it).
- **Update exercise form fallback routes**: when a thought is deleted out from under an open form, fall back to `/thoughts` (instead of `/exercises`); when an exercise record is deleted from a deep-linked form with no back stack, fall back to `/thoughts/<thoughtId>` (instead of the removed picker route).
- **Move `CatalogCard` out of `lib/shared/`** into `lib/features/supplements/widgets/`, because Supplements is now its sole consumer.
- **Keep all four exercises, their forms, intro sheets, doneness, and records intact** on the thought detail screen (attempted cards + collapsible `Not yet attempted` section), with canonical exercise order and icons owned by `thought-detail`.

## Capabilities

### New Capabilities

_(none)_

### Modified Capabilities

- `app-navigation`: bottom bar has four areas (`Diary`, `Thoughts`, `Supplements`, `Settings`, in that order) instead of five; `Exercises` is removed; app still opens on `Diary`.
- `exercise-saved-sheet`: secondary button reads `Not now` instead of `Explore other exercises`; tapping `Not now` or dismissing the sheet opens `Diary` instead of the Exercises list.
- `thought-detail`: owns the canonical exercise order (`Control check`, `Body feelings`, `Detective`, `Brace yourself`) and each exercise's icon (sliders, standing-figure, magnifying-glass, shield) previously defined in `exercise-list`.
- `intro-sheet`: removes thought picker and Exercises list references; the info icon remains on every exercise form, Coping kit, and Things I like about me.
- `thought-capture`: removes creating a thought from an exercise's thought picker and removes picker mentions from priority and date rules.
- `body-feelings-exercise`: removes the thought-picker doneness scenario (`BF-028`).
- `brace-yourself-exercise`: removes the thought-picker doneness scenario (`BY-014`).
- `control-check-exercise`: removes the thought-picker doneness scenario (`CC-018`).
- `detective-exercise`: removes the thought-picker doneness-gone scenario (`DE-027`).
- `supplement-list`: defines the supplement card layout directly without comparing against the removed Exercises list or exercise cards.
- `settings`: references Supplements card typography rather than Exercises card typography for tile styling.

### Retired Capabilities

- `exercise-list`: every requirement is removed and the main spec is deleted at archive.
- `exercise-thought-picker`: every requirement is removed and the main spec is deleted at archive.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | remove-exercise-list-flow | — | Remove the Exercises tab, exercise list screen, thought picker, dead plumbing, and picker routes; reorder bottom bar to Diary/Thoughts/Supplements/Settings; update SavedSheet (`Not now` and dismiss -> Diary) and form fallbacks; relocate `CatalogCard` to supplements; clean up specs and tests |

## Impact

- **Users and features** (`GLOSSARY.md`): Me; the Exercises feature (entry path is now thought detail only) and top-level navigation. Thought capture, Diary, Exposures, Rescore, Supplements, and Settings keep their core behavior.
- **Out of scope**: any change to the four exercises' fields, doneness rules, intro sheet content, or the `ThoughtDetail` Exercises / `Not yet attempted` layout; any database schema change or backup format change; renaming the internal `/exercises/<slug>/thought/:thoughtId` form route paths.
- **Code**: `lib/app/` (`app_shell.dart`, `router.dart`), `lib/features/exercises/` (delete `exercises_screen.dart`, `exercise_pick_screen.dart`, `exercise_card.dart`, `picker_order.dart`; update `saved_sheet.dart`, `exercise_form_loader.dart`, `exercise_catalog.dart`, `exercise_providers.dart`, and the four form screens), `lib/db/daos/exercise_records_dao.dart` (remove unused `watchAnswersByThought`), `lib/shared/catalog_card.dart` -> `lib/features/supplements/widgets/catalog_card.dart`, plus matching deletions and updates under `test/`.
- **Data**: no database schema change, no migration, no change to backup export/import.
- **GLOSSARY.md**: will change at archive, through `/domain-expert`. Proposed: in the `Exercises` feature row, remove `"and the thought picker shows its doneness"` (doneness is shown on the thought detail).
- **ARCHITECTURE.md**: no change. Moving `CatalogCard` out of `lib/shared/` follows the existing `shared/` rule (2+ features).
- **UI**: yes, so `mockup.html` is expected. It covers the four-tab bottom navigation bar (`Diary`, `Thoughts`, `Supplements`, `Settings`, with Diary first and selected at start) and the updated `SavedSheet` (`Go to thought` -> thought detail; `Not now` / dismiss -> Diary).
