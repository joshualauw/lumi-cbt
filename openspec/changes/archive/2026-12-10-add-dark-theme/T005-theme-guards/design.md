---
status: done
depends_on: [T003]
---

# Design

## Context

A dark theme is a standing rule: every later screen must follow the scheme. Today `lib/` has no hard-coded colors outside `lib/theme/` (an audit found only the six fixed colors and the seed there). The mockup template's skeleton (`openspec/schemas/lumi/templates/mockup.html`) holds `--m-*` tokens with the light and dark `ColorScheme.fromSeed` values, copied by hand. See proposal.md and the spec `app-theme` (AT-012, AT-013).

## Goals / Non-Goals

**Goals:**
- Three cheap tests that keep the theme rule true without anyone having to remember it.

**Non-Goals:**
- No lint package, no golden tests, and no change to the guarded files themselves.

## Decisions

- **No hard-coded colors test** (`test/theme/no_hardcoded_colors_test.dart`): reads every `.dart` file under `lib/` except `lib/theme/`, skips comment lines, and fails with `file:line` for any `Color(0x`, `Colors.` followed by a name other than `transparent`, `Color.fromARGB` or `Color.fromRGBO`. It has no allow-list: a fixed color belongs in `lib/theme/`. The failure message says so.
- **Mockup tokens test** (`test/theme/mockup_tokens_test.dart`): reads the template, parses each `--m-<name>: light-dark(#xxxxxx, #xxxxxx);`, and compares the pair with the matching `ColorScheme.fromSeed(lumiSeedColor)` role for light and dark through a name-to-role table in the test, and the six `--m-belief-*` and `--m-priority-*` tokens with the constants in `lib/theme/`. A token with no entry in the table, a missing template file, or a mismatch fails with a message saying to update the template skeleton. The table covers the 30 roles in the template today.
- **Contrast test** (`test/theme/fixed_colors_contrast_test.dart`, AT-012, AT-013): computes the WCAG contrast of each of the six fixed colors against `surface` and `surfaceContainerLow` (the card color) of both schemes and requires at least 3.0. It prints the ratios, so the numbers in T003's design stay checkable.
- **Where the three tests live:** `test/theme/`, mirroring `lib/theme/`, as ARCHITECTURE.md's test layout asks.
- **No deviation from ARCHITECTURE.md**; the Testing row will mention the guards at archive.

## Risks / Trade-offs

- [The regex misses an exotic way to build a color] → It targets the usual spellings, and the dark pass in T003 catches a screen that still looks wrong.
- [Updating the token table is one more chore on a theme change] → That chore is the point: the test fails loudly instead of the mockups drifting quietly.
