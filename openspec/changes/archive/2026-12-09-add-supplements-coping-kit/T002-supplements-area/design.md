---
status: done
depends_on: [T001]
---

# Design

## Context

The Exercises list is `ExercisesScreen` over `ExerciseCard` (icon circle, name, one-line description, chevron), and each exercise has an `ExerciseIntroScreen` (icon, about text, a numbered list of parts, a Start button) reached by `introRoute` and registered per catalog entry in `lib/app/router.dart`. The bottom bar has three destinations over three `StatefulShellBranch`es, with Settings last. `shared/` holds four small files. See proposal.md - Why, the specs `supplement-list` and `app-navigation`, and the mockup frames "Supplements list", "Coping kit intro", "Coping kit with no methods" and "Coping kit with methods".

## Goals / Non-Goals

**Goals:**
- The Supplements area, the always-shown intro and a Coping kit screen that lists coping methods in full or shows the empty message, with a shared card and a shared intro layout.

**Non-Goals:**
- No adding, editing or deleting yet (T003, T004), and no change to how exercises look or behave.

## Decisions

- **Shared card**: `lib/shared/catalog_card.dart`, `CatalogCard(icon, title, hint, onTap)`, moved out of `ExerciseCard` unchanged in look and in its spoken label (`<title>. <hint>`); `ExerciseCard` becomes a thin wrapper. Rationale: ARCHITECTURE.md puts what two features use in `shared/`, and the spec asks for the same look (SL-004).
- **Shared intro layout**: `lib/shared/intro_page.dart`, `IntroPage(title, icon, about, sectionTitle, lines, numbered, actionLabel, onAction)`: the scaffold, the centered 72 icon circle, the about text, a section title with its lines (numbered or plain) and a full-width button. `ExerciseIntroScreen` passes its parts numbered with "You will write down" and "Start"; the supplement intro passes "You will keep", one plain line and "Open". The existing exercise intro tests must pass unchanged.
- **Catalog**: `features/supplements/widgets/supplement_catalog.dart`, `SupplementInfo(key, slug, name, hint, icon, about, holds, openBuilder)` with `introRoute` `/supplements/<slug>` and `openRoute` `<introRoute>/open`, and `supplementCatalog` holding the Coping kit (key `coping_kit`, slug `coping-kit`, `Icons.volunteer_activism_outlined`, hint "Things that help when you feel anxious"). A new supplement is one entry plus its screen. The key constants live in `logic/supplement_keys.dart`.
- **Routes and bar**: a fourth `StatefulShellBranch` at `/supplements` is inserted before Settings, so Settings becomes index 3; `AppShell` gets a `NavigationDestination` between Exercises and Settings with `Icons.spa_outlined` and `Icons.spa`, labelled Supplements. The intro and open routes for each catalog entry are top-level routes like the exercises', so the bar is hidden on them.
- **Intro always shown**: the card always pushes the intro route; nothing is stored about having seen it (SL-011).
- **Coping kit screen**: `CopingKitScreen` is a `ConsumerWidget` watching `copingMethodsProvider` (a `StreamProvider` over `watchItems(copingKit)` in `providers/supplement_providers.dart`, next to the DAO provider). Loading shows nothing, so the empty message never flashes. Empty shows the centered message. Otherwise a padded `ListView` of `CopingMethodCard`: an outlined card with the name in `titleMedium` and, only when the details are not empty, the details in `bodyMedium`, with no `maxLines` and no overflow so everything shows (CK-003 to CK-005). The card is one `Semantics` node reading the name then the details (CK-033).
- **Folder size**: `features/supplements/` gets `logic/`, `providers/`, `screens/` (three files) and `widgets/` (three files), all under the nesting line in ARCHITECTURE.md.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [Moving `ExerciseCard` and the exercise intro onto shared widgets could change them] → Their existing tests (EL-001 to EL-026) run unchanged as the check.
- [Four bar items are tighter than three] → Labels are one word each; Material's bar is built for up to five.
- [The intro adds a tap before the kit] → Chosen on purpose to match exercises; pinning supplements on a home page is a later idea, not part of this change.
