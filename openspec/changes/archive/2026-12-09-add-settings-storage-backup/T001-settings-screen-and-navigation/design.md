---
status: done
depends_on: []
---

# Design

## Context

`AppShell` draws a `NavigationBar` with two destinations over a `StatefulShellRoute.indexedStack` with two branches (`/thoughts`, `/exercises`) in `lib/app/router.dart`. The app opens on `/thoughts`. Screens use a plain `Scaffold` with an `AppBar` title and `Spacing` tokens. `shared/delete_action.dart` holds the trash icon and `confirmDelete`. No settings or storage code exists. See proposal.md - Why, and the mockup for the look.

## Goals / Non-Goals

**Goals:**
- A third bottom-bar item and branch for Settings, and a Settings screen whose first section is Storage with its three plain tiles, matching the mockup.

**Non-Goals:**
- No export, import or delete behaviour: the three actions are drawn but disabled until T002 to T004 wire them. No busy state yet.

## Decisions

- **Feature folder**: new `lib/features/settings/` with `screens/settings_screen.dart`, `widgets/storage_section.dart` and `widgets/storage_action_tile.dart`. `providers/` and `logic/` arrive with T002. Rationale: ARCHITECTURE.md organizes by feature, and Settings is a feature of its own, not part of thoughts or exercises.
- **Navigation**: a third `StatefulShellBranch` at `/settings` and a third `NavigationDestination` (`Icons.settings_outlined` / `Icons.settings`, label Settings). The initial location stays `/thoughts`. Rationale: same pattern as the two areas, so state is kept per branch like the others.
- **Screen**: `Scaffold` with `AppBar(title: Text('Settings'))` and no actions, a padded `ListView` with the Storage section. The section is a small `labelLarge` Storage label in the primary colour, then three plain tiles (no card, no dividers) and a `bodySmall` privacy line under them, matching the mockup.
- **Tile**: `StorageActionTile(icon, title, description, onTap, destructive)`: a plain list tile with the icon on the left, the title in `bodyLarge` bold (w600) and a description of up to three lines in `bodySmall` in `onSurfaceVariant` (muted, still 4.5:1), one `InkWell` of at least 48 (72 or more as drawn), `Semantics(button: true)` labelled `<title>, <description>`. The icon keeps its normal size and is centered vertically against the tile, so a longer description grows the tile and not the icon (SE-012). `onTap` null draws it disabled. Delete everything uses `colorScheme.error` for icon and text with the `delete_forever_outlined` icon. Export uses `Icons.output` and Import `Icons.input`, the closest built-in match to the box-with-arrow icons of the reference screen, so the three differ by shape as well as colour (SE-006, SE-007).
- **Delete-actions exception**: Settings has no app-bar trash icon; Delete everything is the labelled tile (DA-008). The exception is recorded in the delete-actions delta.
- **app-navigation Purpose text**: the main spec's Purpose still says "two top-level areas". Edit it by hand at archive, since a delta cannot change an existing Purpose. Noted in tasks.
- **No deviation from ARCHITECTURE.md** here. The three top-level areas wording is one of the foundation-doc updates listed in the proposal.

## Risks / Trade-offs

- [Three disabled tiles ship until T002 to T004 land] → The tickets are meant to be applied in order in one session; T001 is never released alone.
- [Existing tests expect two bottom-bar items] → Updated in this ticket (AN-001).
