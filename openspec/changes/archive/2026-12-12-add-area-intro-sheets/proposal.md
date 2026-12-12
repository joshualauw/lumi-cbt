# Proposal

## Why

Exercises and individual supplements already explain what they are and what they hold through an info icon and intro sheet, while the three main work areas (Diary, Thoughts, and Supplements) do not. Adding the same intro sheet to those three screens gives the user a consistent way to see what each area is for without putting explanatory text in the way.

## What Changes

- Add an info icon (`InfoIconButton`, tooltip `"About <Area>"`, at least 48dp high) to the app bar of **Diary** and **Supplements**, and to the right of the sort icon inside the **Thoughts** search/sort bar (`ThoughtSearchBar`).
- Tapping any of those three info icons opens the existing `showIntroSheet` modal bottom sheet with that area's icon, name, short `about` description, `"What's here"` section with its key lines, and `"I understand"` button.
- Update the `intro-sheet` specification so the **Supplements** list screen now shows an info icon (replacing `IS-007`) and **Diary** and **Thoughts** are covered alongside exercises and supplements.

## Capabilities

### New Capabilities

<!-- None; this extends existing intro-sheet behavior to the three area screens. -->

### Modified Capabilities

- `intro-sheet`: Add info icon and intro sheet requirements for the Diary, Thoughts, and Supplements screens; remove the exclusion on the Supplements list (`IS-007`) and specify that on Thoughts the info icon sits to the right of the sort icon in the search/sort bar.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | area-intro-sheets | — | Add `InfoIconButton` and `showIntroSheet` to Diary, Thoughts (`ThoughtSearchBar`), and Supplements screens with widget tests |

## Impact

- **Affected `GLOSSARY.md` features**: Diary, Thoughts, Supplements (UI guidance only; no new domain data or behavior).
- **Proposed glossary terms**: None.
- **Out of scope**: Settings screen; modifying `showIntroSheet` or `InfoIconButton` in `lib/shared/`; adding an `AppBar` to `ThoughtsScreen`.
- **Affected code**: `lib/features/diary/screens/diary_screen.dart`, `lib/features/thoughts/widgets/thought_search_bar.dart`, `lib/features/supplements/screens/supplements_screen.dart`, and widget tests under `test/features/`.
- **UI**: yes (`mockup.html` expected).
