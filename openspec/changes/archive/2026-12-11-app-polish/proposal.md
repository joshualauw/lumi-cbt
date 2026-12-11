# Proposal

## Why

Lumi CBT is feature-complete for v1, but still ships with Flutter's default launcher icon, blank white/black launch screen, and no way to see the installed app version or attribution inside Settings. Adding a calm matte-green leaf+"L" app icon, matching Light/Dark launch splash screens, and an About section in Settings gives the app a finished identity before building the first sideloaded Android release APK.

## What Changes

- **Add an `About` section to Settings** (third section, below `Interface` and `Storage`):
  - One plain `About Lumi` list tile with an info icon and the live app version (`Version <version>`) as its description, matching the style of the `Theme` and `Storage` tiles and remaining usable while a backup export, import, or delete is running.
  - Tapping `About Lumi` opens an About dialog showing the Lumi app icon, `"Lumi CBT"`, `"Version <version>"`, a short description of the app, and source workbook attribution (*CBT Toolbox for Children & Adolescents*, Phifer, Crowder, Elsenraat, Hull; PESI, 2017), with a `Close` button.
- **Add a custom Lumi app icon**:
  - Minimalist flat emblem combining a botanical leaf and the letter `L` in matte green (`#3F6148`) and warm off-white (`#F6FBF3`), bundled in `assets/icon/` and generated into all Android launcher mipmaps and Adaptive Icon layers via `flutter_launcher_icons`.
- **Add a Light/Dark native Android splash screen**:
  - Matches Lumi's surface colors (`#F6FBF3` in Light mode, `#101510` in Dark mode) with the matte-green Lumi icon centered and the `"Lumi CBT"` app name in matte green (`#3F6148` light / `#96D5A6` dark), configured via `flutter_native_splash` for both pre-Android 12 and Android 12+ (`values-v31`).

## Capabilities

### New Capabilities

_(none)_

### Modified Capabilities

- `settings`: add a third `About` section below `Storage` with an `About Lumi` tile displaying the live app version (`Version X.Y.Z`) and opening an About dialog with app icon, name, version, description, and book attribution.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | app-polish | — | Bundle the matte-green leaf+L app icon and generate Android launcher icons and Light/Dark splash screens; add `package_info_plus` version provider, `AboutSection`, and `AboutDialog` to `SettingsScreen`; add widget tests |

## Impact

- **Users and features** (`GLOSSARY.md`): Me and Therapist; polishes `Settings` (third section: `About`) and Android launch branding. No other feature changes.
- **Out of scope**: Android release keystore creation, changing `applicationId`, Play Store publishing, or adding an open-source licenses screen.
- **Code**: `assets/icon/` (app icon + light/dark splash wordmark PNGs), `pubspec.yaml` (add `package_info_plus` dependency; `flutter_launcher_icons` and `flutter_native_splash` dev dependencies; register icon asset), `android/app/src/main/res/` (generated mipmaps, adaptive icon, and light/dark/v31 splash resources), `lib/features/settings/` (new `providers/app_info_providers.dart`, `widgets/about_section.dart`, `widgets/about_dialog.dart`; update `screens/settings_screen.dart`), plus updated/new tests under `test/features/settings/`.
- **Data**: no database schema change, no migration, no change to Backup export/import.
- **GLOSSARY.md**: will change lightly at archive through `/domain-expert` (in the `Settings` feature row, mention the third `About` section alongside `Interface` and `Storage`).
- **UI**: yes, so `mockup.html` is expected. It covers the generated Lumi leaf+L app icon, the Light and Dark splash screens (matching Lumi surface colors with the icon and matte-green `"Lumi CBT"` app name), the updated `Settings` screen with the `About` section, and the `About Lumi` dialog.
