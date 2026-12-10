---
status: done
depends_on: []
---

# Design

## Context

`lib/shared/intro_page.dart` holds `IntroPage`: a pushed page with an app bar titled with the name, a 72 tonal circle holding the icon, the about text, a section title, the lines (numbered or plain) and a full-width button. Two screens wrap it: `ExerciseIntroScreen` (section "You will write down", numbered part labels, Start) and `SupplementIntroScreen` ("You will keep", what it holds, Open). `lib/shared/` already holds small app-bar helpers used by several features, `EditIconButton` and `DeleteIconButton`. See proposal.md and the spec `intro-sheet`.

## Goals / Non-Goals

**Goals:**
- One shared bottom sheet that shows the same intro content, and one shared info icon button, used by exercises and supplements.

**Non-Goals:**
- No wiring into any screen and no routing change; those are T002 and T003.
- No change to what the intros say.

## Decisions

- **`showIntroSheet(context, {icon, name, about, sectionTitle, lines, numbered})`** in `lib/shared/intro_sheet.dart`, replacing `IntroPage` (the file is deleted once T002 and T003 have removed their screens). It opens `showModalBottomSheet` with `isScrollControlled: true`, `showDragHandle: true` and the default scrim, so a swipe down, a tap outside and the back button all close it (IS-020 to IS-022) with no extra code, and a sheet taller than the screen scrolls (IS-024).
- **Content** (IS-013 to IS-018): a `SafeArea` `SingleChildScrollView` with `Spacing.lg` side padding, then a centered 56 `CircleAvatar` in `primaryContainer` holding the icon, the name in `titleLarge` centered, the about text in `bodyLarge`, the section title in `titleMedium`, the lines in `bodyLarge` ("1. …" when numbered) with `Spacing.sm` between them, and a full-width `FilledButton` "I understand", 48 high, that pops the sheet. The circle is 56 across, smaller than the page's 72, because the sheet sits over a screen and should not fill it.
- **Semantics** (IS-025, IS-026): the sheet's content is wrapped in `Semantics(scopesRoute: true, namesRoute: true, label: name)`, so a screen reader announces the name when it opens. The button keeps its own 48 high target.
- **`InfoIconButton({tooltip, onPressed})`** in `lib/shared/info_action.dart`, like `EditIconButton`: an `IconButton` with `Icons.info_outline`; `IconButton` already gives a 48 target and the tooltip is the accessible name (IS-009). Callers pass "About" and the name (IS-001, IS-004, IS-005).
- **A feature-side helper per catalog** is added in T002 and T003 (`ExerciseInfoButton`, `SupplementInfoButton`) so the screens pass only the catalog entry. The shared pieces know nothing about exercises or supplements.
- **No deviation from ARCHITECTURE.md**; the sheet and the button are used by two features, so they belong in `shared/`.

## Risks / Trade-offs

- [A modal sheet does not block the app's back stack] → Closing is a pop of the sheet route only, so going back with the sheet open closes just the sheet (IS-022).
- [The sheet could cover a half-typed form] → It is modal and the form keeps its state underneath (IS-011).
