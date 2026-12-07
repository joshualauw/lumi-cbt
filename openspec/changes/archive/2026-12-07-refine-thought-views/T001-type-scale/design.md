---
status: done
depends_on: []
---

# Design

## Context

This ticket started as a whole-app text size bump (`lumiTextScale = 1.1`, applied through the typography size tables in `lib/theme/app_theme.dart`). It was tried on the device and dropped. The theme still carries the leftovers: the `lumiTextScale` constant (the user already set it to `1.0` by hand), a `typography:` override, the `flutter/foundation` import it needed, and a test that asserts the 10% step. The ticket is now a revert. See `proposal.md`.

## Goals / Non-Goals

**Goals:**
- `app_theme.dart` and `app_theme_test.dart` end exactly as they were before this change: no text-scale code or test left.
- Every screen reads its text sizes from Material's defaults again.

**Non-Goals:**
- No new text sizing, in the theme or per screen (the detail's larger labels and values are T003's own choice).
- No change to the seed color, the bottom bar height or the bottom bar color.

## Decisions

- **Remove, do not leave a switch at 1.0.** Delete `lumiTextScale`, the `typography:` override and the `flutter/foundation` import, and go back to a plain `ThemeData(useMaterial3: true, colorScheme: ..., navigationBarTheme: ...)`. Alternative: keep the constant at 1.0 as a future switch; rejected, it is dead code and invites a second try with the same unknowns.
- **Tests:** remove only the text-scale test from `test/theme/app_theme_test.dart`; the Material 3, bottom bar and spacing tests stay.
- **Bottom bar:** unchanged at `lumiNavigationBarHeight = 64`, as it was before the experiment.
- **Docs:** no change to `ARCHITECTURE.md` (the "Type & spacing" row never mentioned a scale).

## Risks / Trade-offs

- [A stray reference to `lumiTextScale` breaks the build] → search `lib/` and `test/` for it; `flutter analyze` and the whole suite must pass.
- [Leaving this learning out loses it if text sizing comes back] → recorded below.

## Outcome (learned while trying it)

- A theme's raw `TextTheme` has no font sizes in this Flutter version (sizes are added when the theme is localized in a widget tree), so `textTheme.apply(fontSizeFactor: ...)` fails an assertion. Scaling text app-wide has to go through `Typography` (`englishLike2021`, `dense2021`, `tall2021`) passed to `ThemeData(typography: ...)`.
- A test that reads `Theme.of(context).textTheme` must settle the theme animation (`pumpAndSettle`) before reading, because Material animates theme changes.
