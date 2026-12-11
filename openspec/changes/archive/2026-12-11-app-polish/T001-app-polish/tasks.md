# Tasks

## 1. App icon, Light/Dark splash screen, and dependencies

- [x] 1.1 [feat] Copy the approved matte-green leaf+"L" icon (`openspec/changes/app-polish/frames/lumi_icon.jpg`) as a clean 1024×1024 PNG at `assets/icon/lumi_icon.png`, generate transparent Light (`#3F6148`) and Dark (`#96D5A6`) `"Lumi CBT"` splash wordmark PNGs at `assets/icon/splash_wordmark_light.png` and `assets/icon/splash_wordmark_dark.png`, register `assets/icon/` in `pubspec.yaml`, add `package_info_plus` (dependency) plus `flutter_launcher_icons` and `flutter_native_splash` (dev dependencies), and run `flutter pub get` — verify `flutter pub get` succeeds
- [x] 1.2 [feat] Configure and run `flutter_launcher_icons` matching mockup frame `f1` (Android launcher mipmaps + Adaptive Icon with `#3F6148` background) and `flutter_native_splash` matching mockup frame `f2` (Android Light `#F6FBF3` / Dark `#101510` surface, centered icon, and `"Lumi CBT"` branding wordmark for pre-Android 12 and Android 12+ `values-v31`) — verify generated resources exist under `android/app/src/main/res/`

## 2. About section and About Lumi dialog in Settings

- [x] 2.1 [feat] Add `lib/features/settings/providers/app_info_providers.dart` (`appVersionProvider` reading `PackageInfo.fromPlatform().version`), `lib/features/settings/widgets/about_dialog.dart` matching mockup frame `f4` (`AboutLumiDialog` showing the 56×56 rounded `assets/icon/lumi_icon.png`, `Lumi CBT`, `Version <version>`, short description, workbook attribution, and 48dp `Close` button), and `lib/features/settings/widgets/about_section.dart` matching mockup frame `f3` (`About` heading + `About Lumi` `SettingsTile` with `Icons.info_outline` and `Version <version>` description, never disabled when Storage is busy), and wire `AboutSection` below `StorageSection` in `lib/features/settings/screens/settings_screen.dart` — verify `flutter analyze lib/features/settings` is clean
- [x] 2.2 [test] Add `test/features/settings/widgets/about_section_test.dart` and update `test/features/settings/screens/settings_screen_test.dart` to verify section order (`Interface`, `Storage`, `About`), `About Lumi` tile with info icon and `Version <version>`, stays enabled while Storage is busy, 48dp touch target and spoken semantics, tapping opens the `About Lumi` dialog with icon, `Lumi CBT`, version, description, workbook credit, and 48dp `Close` button, and Close/outside/Back dismisses it — verify `flutter test test/features/settings` passes (covers SE-001, SE-002, SE-003, SE-004, SE-005, SE-026, SE-027, SE-028, SE-029, SE-030, SE-031, SE-032, SE-033)

## 3. Cleanup and full verification

- [x] 3.1 [refactor] Delete the throwaway mockup script `test/mockups/app-polish_mockup.dart` (keeping `openspec/changes/app-polish/mockup.html` and `frames/*`) and confirm `test/theme/` guard tests pass with zero hard-coded colors
- [x] 3.2 [test] Run `flutter analyze` and the full `flutter test` suite to confirm zero regressions across the app (covers SE-026, SE-030)

## Workflow follow-up

- At archive time, run `/domain-expert` to update the `Settings` feature row in `GLOSSARY.md` (add the third `About` section alongside `Interface` and `Storage`).
- At archive time, run `/architect` to add `package_info_plus` (runtime app metadata) and `flutter_launcher_icons` / `flutter_native_splash` (dev-only asset generators) to `ARCHITECTURE.md`.
