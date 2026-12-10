# Tasks

## 1. Reusing the tile

- [x] 1.1 [refactor] Rename `StorageActionTile` to `SettingsTile` (file `settings_tile.dart`) and update its users and tests; verify the Storage tests still pass unchanged in behavior

## 2. The Interface section

- [x] 2.1 [feat] Add `InterfaceSection` (an "Interface" label and one `SettingsTile`: `Icons.brightness_6_outlined`, "Theme", the current choice as its hint, never disabled) and put it above the Storage section in `SettingsScreen`; build to the mockup's Settings frames and verify the order and the live hint
- [x] 2.2 [feat] Add `ThemeDialog` (a `SimpleDialog` titled "Theme" with System default, Light and Dark as single-choice rows of at least 48 high, the current one marked and announced as selected; tapping a row saves it with `setThemeMode` and closes the dialog; back and a tap outside close it without a change); build to the mockup's dialog frames and verify it applies at once
- [x] 2.3 [test] Interface tests: the Interface label comes first and Storage second, a fresh install's tile shows the brightness icon, Theme and System default, its name and hint have the Storage tiles' styles, the tile stays usable while an import runs, and the Storage section is unchanged; verify the tests pass (covers SE-001, SE-002, SE-003, SE-004, SE-005, SE-013, SE-015, SE-016)
- [x] 2.4 [test] Dialog tests: it lists System default, Light and Dark in order with the current one marked, tapping Dark closes it, turns the app dark at once and changes the tile's hint, tapping the marked row closes it and changes nothing, back and a tap outside close it without a change; verify the tests pass (covers SE-014, SE-017, SE-018, SE-019, SE-020, SE-021, SE-022)
- [x] 2.5 [test] Accessibility tests: the tile and each row are at least 48 high, the tile is read as "Theme, System default", and the rows are read with Dark said to be selected; verify the tests pass (covers SE-023, SE-024, SE-025)
