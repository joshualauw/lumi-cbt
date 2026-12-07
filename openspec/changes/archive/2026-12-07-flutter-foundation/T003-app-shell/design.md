---
status: done
depends_on: [T002]
---

# Design

## Context

After T002 the app has a theme, a database provider and a `databaseReadyProvider`, but `lib/main.dart` is still a stub. The behavior to rebuild is the existing `app-navigation` spec (scenarios AN-001 to AN-006 and AN-008). The main spec says Thoughts is no longer a placeholder because `thought-list` defines it; until `flutter-thoughts` returns that content, Thoughts is a temporary placeholder on this branch. The Expo version had a migration gate and two tabs, which is the reference in the `dev` worktree. See `proposal.md`.

## Goals / Non-Goals

**Goals:**
- The app starts, waits for the database, then shows a bottom bar with Thoughts and Exercises, opening on Thoughts.
- Each existing `app-navigation` scenario that applies has a widget test.

**Non-Goals:**
- No thought content, forms or detail routes (`flutter-thoughts`).
- No exercise content.
- No state restoration: the app always starts on Thoughts.

## Decisions

- **Router:** `go_router` `StatefulShellRoute.indexedStack` with two branches, `/thoughts` and `/exercises`, `initialLocation` `/thoughts`. Built by a `buildRouter()` function in `lib/app/router.dart`, not a global, so each test or app start gets a fresh router and always opens on Thoughts (AN-005, AN-006). Alternative: `NavigationBar` driven by a local index with no router; rejected because later detail routes (thought detail, capture form) need real routes, and `ARCHITECTURE.md` already picks `go_router`.
- **Bottom bar:** `lib/app/app_shell.dart` renders the shell inside a `Scaffold` with a Material 3 `NavigationBar` of two `NavigationDestination`s labelled Thoughts and Exercises, with icons. It sits outside the branch content, so it stays visible on both areas (AN-004). Selection comes from the shell's `currentIndex`; tapping calls `goBranch`.
- **Placeholders:** `ThoughtsScreen` in `lib/features/thoughts/screens/` and `ExercisesScreen` in `lib/features/exercises/screens/`, each a centered text of the area's name and no app bar. Exercises matches AN-008 exactly. Each feature also gets an empty `widgets/` folder with `.gitkeep`, as `ARCHITECTURE.md` requires.
- **Database gate:** `DatabaseGate` in `lib/app/database_gate.dart` watches `databaseReadyProvider`, shows a progress indicator while loading, a short error message if it fails, and the child otherwise. Same idea as the Expo migration gate.
- **Entry point:** `lib/main.dart` runs `ProviderScope(child: LumiApp())`; `LumiApp` in `lib/app/lumi_app.dart` is a `MaterialApp.router` using `buildAppTheme()` and the router, wrapped by the gate. `lib/app/` holds no feature logic.
- **Tests:** widget tests in `test/app/` and `test/features/*/screens/`, with `databaseProvider` overridden by an in-memory database. Tests find text inside the screen widget (not the bar label) to tell the two "Exercises" texts apart.
- **Smoke test removed** (from T001) once real tests exist.

## Risks / Trade-offs

- [The word "Exercises" appears twice (bar and screen), which makes text finders ambiguous] → finders scope to `ExercisesScreen` and `NavigationBar`.
- [`StatefulShellRoute` keeps branch state alive, so a screen seen earlier is not rebuilt] → fine for placeholders; revisit in `flutter-thoughts` if list state should reset.
- [Placeholder Thoughts differs from the main spec's "no longer a placeholder"] → temporary on this experiment branch; `flutter-thoughts` replaces it before anything returns to `dev`.
