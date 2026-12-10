---
status: done
depends_on: [T001]
---

# Design

## Context

`SupplementsScreen` builds a `CatalogCard` per catalog entry with `onTap: () => context.push(supplement.introRoute)`. `SupplementInfo` derives `openRoute` (`$introRoute/open`) and `editRoute` (`$openRoute/edit`) from `introRoute` (`/supplements/$slug`); the router registers the intro screen, the open route and the optional edit route. The Coping kit screen has `AppBar(title: const Text('Coping kit'))` and the Things I like about me screen uses `wrappingTitleAppBar` with the pencil in `actions`. See proposal.md and the specs `intro-sheet` and `supplement-list`.

## Goals / Non-Goals

**Goals:**
- A card opens the supplement's own screen. The info icon, on the Coping kit and Things I like about me screens, opens the sheet.
- The intro screen and its route are gone.

**Non-Goals:**
- No change to the supplements' content, the edit screen or the Coping kit dialogs, none of which get the icon (IS-008).

## Decisions

- **`introRoute` becomes `basePath`** (`/supplements/$slug`), still the prefix of `openRoute` and `editRoute`, so those URLs are unchanged. `SupplementIntroScreen` and its route registration are deleted.
- **The card taps `context.push(supplement.openRoute)`** (SL-005, SL-015). Back from the screen returns to the Supplements list.
- **`SupplementInfoButton(supplement)`** in `lib/features/supplements/widgets/` returns an `InfoIconButton` with the tooltip "About ${supplement.name}", opening `showIntroSheet` with the catalog's name, icon, about, "You will keep" and `supplement.holds`, not numbered (IS-004, IS-005, IS-016 to IS-018).
- **Placement:** Coping kit: `actions: [SupplementInfoButton(copingKitSupplement)]`. Things I like about me: `actions: [SupplementInfoButton(thingsILikeSupplement), EditIconButton(...)]`, so the icon is left of the pencil (IS-005).
- **The long title** (the Things I like about me app bar): the back arrow, the info icon and the pencil leave about 216 for the title, and "Things I like about me" needs about 230 at 22, so it wraps to two lines at the normal text size. The existing `wrappingTitleAppBar` allows two lines in a 56 bar (2 lines of 28), so nothing changes in the helper; the mockup shows the two-line title, which is the look to build. If the wrap looks wrong on the device, the alternatives are a smaller title style on this one screen, or moving the info icon out of the bar; both are separate decisions.
- **Tests:** `supplements_flow_test.dart` taps a card and lands on the screen, and its intro and "tap Open" checks move to sheet tests; the app bar tests of Things I like about me gain the icon.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [The wrapped title at the normal size is a visible change] → It is the cost of a third icon in the bar and was accepted in the exploration; the mockup shows it.
- [At large text sizes the three icons and a two-line title crowd the bar] → The title is capped at two lines with an ellipsis at extreme sizes, as before; the icons keep their 48 targets.
