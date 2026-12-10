---
status: done
depends_on: [T002, T003]
---

# Design

## Context

`SettingsScreen` is a `ListView` holding one `StorageSection`: a `Storage` label, a progress bar while busy, and three `StorageActionTile`s (icon, name in `titleMedium`, hint in `bodyMedium`). The tiles are disabled while an action runs. `showDialog`-based confirmations already exist in Settings (`confirmReplace`, `confirmDelete`). See proposal.md and the spec `settings` (SE-001 to SE-005 and SE-013 to SE-025), and T002's providers.

## Goals / Non-Goals

**Goals:**
- An Interface section above Storage with a Theme tile and a dialog of three choices that apply at once.

**Non-Goals:**
- No other interface setting, and no change to the Storage section's behavior.

## Decisions

- **`StorageActionTile` becomes `SettingsTile`** (`settings_tile.dart`): the same widget, renamed because a second section now uses it. It keeps its look, its 48-high button semantics and its disabled state; the Storage tests and the SE-012 style test follow the rename.
- **`InterfaceSection`** (`widgets/interface_section.dart`) is a `Storage`-like label "Interface" in the same style as the Storage label, then one `SettingsTile`: icon `Icons.brightness_6_outlined`, title "Theme", hint `themeChoiceLabel(current)` (SE-013, SE-014). The tile is never disabled, so it ignores the busy flag (SE-016). It is read aloud as "Theme, System default" (SE-024).
- **`SettingsScreen` order** (SE-002): `InterfaceSection`, a `Spacing.xl` gap, then `StorageSection` as today.
- **`ThemeDialog`** (`widgets/theme_dialog.dart`): a `SimpleDialog` titled "Theme" with three single-choice rows, System default, Light, Dark, each at least 48 high with a radio mark, the current one marked and announced as selected (SE-017, SE-018, SE-023, SE-025). Tapping a row saves it through `setThemeMode`, which the app root is already watching, so it applies at once, then pops the dialog (SE-019, SE-020). The dialog is dismissible, so back and a tap outside close it and change nothing (SE-021, SE-022). If the framework's radio group API is available it is used for the marks and semantics; otherwise the rows draw the mark themselves with the selected state in their semantics.
- **No Save and no Cancel**, as agreed: the choice is one tap, and it can be changed again at once.
- **Tests** use the real in-memory database through the helpers, so the stored value and the live theme change are both checked (SE-019 asserts the `MaterialApp`'s resolved brightness after the tap).
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [The tile rename touches several Storage tests] → It is a mechanical rename; the tests' behavior is unchanged.
- [Radio widgets changed across Flutter versions] → The design allows either the group API or hand-drawn marks, and the tests check semantics and behavior, not the widget type.
