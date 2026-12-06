---
status: done
depends_on: [T001]
---

# Design

## Context

T001 provides the Expo Router project, theme tokens and test setup. This ticket adds only the navigation shell. See `proposal.md` for scope; behavior is specified in the `app-navigation` spec.

## Goals / Non-Goals

**Goals:**
- A bottom tab bar with two tabs, Thoughts and Exercises, each showing an empty placeholder screen.
- The app opens on Thoughts.

**Non-Goals:**
- No content, lists, forms or data access on either screen.
- No stack navigation, headers beyond the default, or deep linking.

## Decisions

- **Expo Router tabs** under `src/app/(tabs)/`: `_layout.tsx` defines the tab bar, `index.tsx` is Thoughts (the first route, so it opens first), `exercises.tsx` is Exercises. Alternative: a code-defined React Navigation tree; rejected because file-based routing is the project default.
- **Plural labels** "Thoughts" and "Exercises" (each will become a list). Tab icons from `@expo/vector-icons`, one per tab; it is a dependency to install (not bundled with Expo) and needs `expo-asset`.
- **Placeholders** are plain screens that show their tab name, styled with theme tokens. They sit in `src/features/<name>/screens/` (moved there by T003), so later work replaces their contents without touching the route files.
- **Theming:** tab bar colors (active, inactive, background) come from `src/theme/`, not hardcoded.
- **Accessibility:** each tab has an accessibility label equal to its name; tab targets meet the 48dp baseline from `ARCHITECTURE.md`.
- **Tests:** render the router with `expo-router/testing-library`; test files live outside `src/app/` (first in `src/shared/`, moved to `src/tests/` by T003), since files in `src/app/` are routes.

## Risks / Trade-offs

- [Route files stay thin, which splits each screen across two files] → accepted; it keeps tests and later features out of `src/app/`.
- [Tab names or labels may change when the specs are written] → labels are single strings in one layout file.
