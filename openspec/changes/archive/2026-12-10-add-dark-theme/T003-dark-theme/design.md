---
status: done
depends_on: [T002]
---

# Design

## Context

`buildAppTheme()` returns a light `ThemeData` from `ColorScheme.fromSeed(#3F6148)` with a navigation bar theme using `surfaceContainer`. `LumiApp` is a stateful widget holding the router; it builds `MaterialApp.router(theme: buildAppTheme(), builder: DatabaseGate(...))`. The database opens after that first build. `ThoughtsTestApp` and `DiaryTestApp` build their own `MaterialApp.router(theme: buildAppTheme())`. `AppShell` sets a `SystemUiOverlayStyle` with `systemNavigationBarIconBrightness: Brightness.dark` fixed. See proposal.md and the spec `app-theme`.

## Goals / Non-Goals

**Goals:**
- A dark theme from the same seed, applied to the whole app by the stored choice, with the system navigation bar following it.

**Non-Goals:**
- No new palette beyond the seed's dark scheme, no per-screen changes, and no splash in the chosen theme before the database is ready.

## Decisions

- **`buildAppTheme({Brightness brightness = Brightness.light})`** builds the scheme with that brightness and keeps everything else the same (the navigation bar color is `surfaceContainer` of the scheme, so it follows). Every existing test and caller keeps getting the light theme.
- **One themed app widget, `LumiMaterialApp`** in `lib/app/`, a `ConsumerWidget` that builds `MaterialApp.router` with `theme: buildAppTheme()`, `darkTheme: buildAppTheme(brightness: Brightness.dark)`, `themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system`, the router config and an optional builder. `LumiApp` uses it with the `DatabaseGate` builder; the two test helpers use it without one. Production and tests therefore share exactly the same theme wiring.
- **The flash (accepted).** The first frames, including the loading spinner while the database opens, use `ThemeMode.system`, then the saved choice applies as soon as `themeModeProvider` has a value. A user who chose Dark on a light phone sees the spinner briefly in light. A splash in the chosen theme would need the choice before the database, for example a second small store, and is out of scope.
- **System bar** (AT-010, AT-011): `AppShell` sets `systemNavigationBarIconBrightness` from `Theme.of(context).brightness`: dark icons when the theme is light and light icons when it is dark. The bar color already follows the theme.
- **Fixed colors keep one value in both themes** (AT-012, AT-013). Measured against the dark scheme's surface (`#101510`) and a card surface (`#1a211b`): belief low `#658f9e` 5.3 and 4.7, medium `#669858` 5.5 and 4.9, high `#b27b79` 5.3 and 4.7; priority high `#b5544b` 3.8 and 3.4, medium `#a68a2e` 5.5 and 4.9, low `#4f76a8` 3.9 and 3.5. All clear the 3:1 needed for graphics, so no dark variants are added. T005 turns this into a test so a future change cannot break it silently. If the red or blue looks dim on the phone, lightening them for dark is a small separate change.
- **Places checked for dark and left alone**, because they derive from scheme roles: the Diary's future-day fade (`onSurface` at 38%), the rating slider's track and thumb (`onSurface` at 24% and 38%), the exercise card's "missing" check (`primary` at 70% over `surface`), the saved checkmark (`primary` and `onPrimary`), and the belief gauge track (`outlineVariant`). They are what the dark pass and the phone check look at first.
- **Dark pass tests**: widget tests pump the Diary, a thought's detail, a Detective form, Settings and an intro sheet with the dark theme (the helpers take a `themeMode` override of `themeModeProvider`), and assert that no exception is thrown, that the theme's brightness is dark, and that a key text and icon use the dark scheme's `onSurface` and `primary`.
- **`app_shell_test.dart` builds `LumiApp`**, which now reads the theme provider and so the real database; the test overrides `themeModeProvider` with a fixed value, as it already overrides the thoughts and diary providers.
- **Real verification is on the phone** on this branch. The mockup judges the palette on a few screens; it is not a substitute for opening the app in dark.
- **No deviation from ARCHITECTURE.md**; the UI Color row changes at archive.

## Risks / Trade-offs

- [The brief light flash at start for a Dark user] → Accepted and recorded above.
- [A screen looks wrong in dark in a way no test catches] → The dark pass samples the main visual families, and the phone check covers the rest before this branch is merged.
- [The seed's dark scheme feels cold or too green] → The mockup and the phone show it early; a custom dark palette is a separate decision.
