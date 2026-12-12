---
status: done
depends_on: []
---

# Design

## Context

`lib/shared/info_action.dart` (`InfoIconButton`) and `lib/shared/intro_sheet.dart` (`showIntroSheet`) already provide the 48x48 info icon button and the modal bottom sheet layout used by exercises and individual supplements. `DiaryScreen` and `SupplementsScreen` have standard `AppBar`s with no actions; `ThoughtsScreen` has no `AppBar` and renders `ThoughtSearchBar` at the top.

## Decisions

- **Reuse `InfoIconButton` and `showIntroSheet` unchanged**: Both shared widgets already accept `icon`, `name`, `about`, `sectionTitle`, and `lines`. Passing `sectionTitle: "What's here"` with a short list of what each screen holds avoids adapting `showIntroSheet` or creating a new sheet widget.
- **No separate catalog or wrapper class**: Unlike exercises and supplements (which each have multiple catalog entries), Diary, Thoughts, and Supplements are single screens. Each screen/widget calls `InfoIconButton` and `showIntroSheet` directly.
- **Icons match `AppShell` navigation**: Use `Icons.menu_book_outlined` for Diary, `Icons.lightbulb_outline` for Thoughts, and `Icons.spa_outlined` for Supplements so each intro sheet matches its bottom-bar destination.
- **Thoughts placement in `ThoughtSearchBar`**: Place `InfoIconButton` directly to the right of the sort `IconButton` inside the pill `Row` (before the trailing `Spacing.xs` padding), keeping its `48x48` minimum touch target.
- **Generic Supplements summary line**: Under `"What's here"`, Supplements uses a single generic sentence rather than listing each supplement so the sheet does not grow as new supplements are added.
- **No cross-cutting architectural deviations**: Uses existing `lib/shared/` components and feature folders as documented in `ARCHITECTURE.md`.
