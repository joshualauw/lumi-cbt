# Proposal

## Why

The app is moving from "works" to "presentable". Two things are asked for first: it should open on the Diary, which the user reaches for most, and it should have a dark theme the user can choose. The app was built on the Material 3 color scheme, so a dark theme is mostly wiring a second scheme and a setting. Because a dark theme becomes a standing rule for every later screen, this change also adds guards that fail when a screen stops following the theme.

## What Changes

- **The app opens on the Diary.** It still starts on the Diary every time, with Diary marked in the bottom bar. The bar's order does not change.
- **A dark theme** from the same green seed, next to the light one. The theme is System default (the phone's setting, and the first run), Light or Dark.
- **A Theme setting.** Settings gets a new first section, **Interface**, above Storage, with one **Theme** tile whose hint shows the current choice. Tapping it opens a dialog with System default, Light and Dark. Tapping one applies it at once and closes the dialog.
- **The choice is kept on the phone.** It is stored in a new small `app_settings` table (schema 11). It is **not** in the Backup, a backup import does not touch it, and Delete everything keeps it, because it is a preference of this phone and not the user's data.
- **System bar fix.** The Android navigation bar's icons follow the theme instead of being always dark.
- **Guard tests.** A test that fails when `lib/` (outside `lib/theme/`) has a hard-coded color, a test that the mockup template's color tokens match the real scheme in both themes, a contrast check on the six fixed colors, and a dark pass over a few key screens.

### Decisions the user should know about

- **Fixed colors stay as they are.** The belief ring and priority flag colors keep one value for both themes. Measured on the dark surfaces, the tightest are the priority high red and low blue, at about 3.4 to 3.9 against the 3:1 needed for graphics. A contrast guard keeps that true. If the red or blue looks dim on the phone, lightening them for dark is a small follow-up.
- **A brief theme flash at start.** The database opens after the app is drawn, so the first fraction of a second (the loading spinner) uses the phone's theme before the saved choice applies. Showing a splash in the chosen theme is out of scope.
- **The Diary default ships in this branch** (`experiment/dark-mode`) as its own small ticket, though it is unrelated to dark mode.

## Capabilities

### New Capabilities

- `app-theme`: the light and dark themes, how the choice behaves (System follows the phone, the choice survives restarts, a fresh install is System), that the whole app follows it, the system bars, and the fixed colors staying readable.

### Modified Capabilities

- `app-navigation`: the app opens on the Diary, not the Thoughts.
- `settings`: the Interface section with the Theme tile and its dialog, above Storage.
- `data-backup`: the theme choice is not part of the backup and an import leaves it as it is.
- `delete-everything`: Delete everything keeps the theme choice.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | diary-default | — | The router opens on `/diary`, the navigation spec and the test helper follow, and a test covers the real default |
| T002 | app-settings-storage | — | The `app_settings` table (schema 11), its migration, a DAO, and the theme mode logic and provider |
| T003 | dark-theme | T002 | The dark scheme, the app root wiring `theme`, `darkTheme` and `themeMode`, the navigation bar icon fix, and a dark pass over key screens |
| T004 | theme-setting-ui | T002, T003 | The Interface section, the Theme tile and its dialog in Settings |
| T005 | theme-guards | T003 | The no hard-coded colors test, the mockup tokens test and the fixed-color contrast test |

## Impact

- **Users and features** (GLOSSARY.md): Me; Settings, and the app's look as a whole.
- **Out of scope**: redesigning any screen, a custom dark palette beyond the seed's, putting the theme in the Backup, dynamic (Material You) colors, a theme that changes by time of day, screenshot (golden) tests, and a splash shown in the chosen theme before the database opens.
- **Code**: `lib/app/` (router, app root, app shell), `lib/theme/app_theme.dart`, `lib/db/` (a table, a DAO and schema 11), `lib/features/settings/` (the section, tile, dialog and providers), and tests, including three guard tests. `drift_schemas/` gets a version 11 snapshot.
- **Data**: one new table, `app_settings`, with a step migration from version 10. Existing data is untouched. The backup format stays at version 1.
- **GLOSSARY.md**: will probably change at archive, through `/domain-expert`: the Features row for Settings says its first section is Storage and should name Interface (Theme) too. A "Theme" term (System default, Light or Dark; a preference of this phone, not in the Backup) can be added if it helps.
- **ARCHITECTURE.md**: will change at archive, through `/architect`: the UI Color row (light and dark, colors only from the scheme or `lib/theme/`, a guard test enforces it), the Open table's "Dark theme: Deferred" row removed, the Storage row naming `app_settings` and that it is not in the backup, and the Testing row mentioning the guards. The mockup token rule is already in the OpenSpec schema on this branch and is not part of this change.
- **UI**: yes, so `mockup.html` is expected. It uses the new color tokens and the Auto / Light / Dark switcher. It shows the new UI (Settings, the Theme dialog) and the Diary as the opening screen, plus a small sampler of existing screens to judge the dark palette. It does **not** draw every screen: the real check of the rest is the app itself on this branch.
