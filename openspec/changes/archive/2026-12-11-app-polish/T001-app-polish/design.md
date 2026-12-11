---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md` for motivation and scope, and `ARCHITECTURE.md` for project structure and conventions.

Today `SettingsScreen` (`lib/features/settings/screens/settings_screen.dart`) renders `InterfaceSection` and `StorageSection` using `SettingsTile`. Android uses Flutter's default `@mipmap/ic_launcher` and blank white/black `LaunchTheme` (`android/app/src/main/res/values/styles.xml` and `values-night/styles.xml`), with no app assets declared in `pubspec.yaml`.

## Goals / Non-Goals

**Goals:**
- Bundle a minimalist matte-green (`#3F6148`) leaf+"L" app icon in `assets/icon/` and generate all Android launcher mipmaps + Adaptive Icon layers.
- Generate Light (`#F6FBF3`) and Dark (`#101510`) native Android launch splash screens (pre-Android 12 and Android 12+ `values-v31`) displaying the centered Lumi icon and matte-green `"Lumi CBT"` app name branding.
- Add an `About` section below `Storage` in `SettingsScreen` with a live version read from `package_info_plus` and a clean `About Lumi` dialog displaying the icon, name, version, description, and workbook credit.

**Non-Goals:**
- Changing `applicationId`, creating a release keystore, or running `flutter build apk --release` (handled in a separate release step).
- Adding an open-source licenses screen or custom animated in-app splash route.

## Decisions

1. **Runtime version via `package_info_plus` + Riverpod `FutureProvider`**
   - Add `package_info_plus` to `dependencies` in `pubspec.yaml` and expose `appVersionProvider` (`FutureProvider<String>`) in `lib/features/settings/providers/app_info_providers.dart` reading `(await PackageInfo.fromPlatform()).version`.
   - While loading or in tests where overridden, `AboutSection` displays `'Version $version'` (or falls back cleanly without flashing an error). Widget tests override `appVersionProvider` directly without platform channel mocking.
   - *Alternative considered*: Hard-coding a Dart `const appVersion = '1.0.0'`. Rejected because it can silently drift from `pubspec.yaml` on future releases.
   - *Technical note for `ARCHITECTURE.md`*: adds `package_info_plus` for reading app metadata at runtime, and `flutter_launcher_icons` + `flutter_native_splash` as dev-only asset generators.

2. **App icon asset & Android generation (`flutter_launcher_icons`)**
   - Store the approved 1024×1024 matte-green (`#3F6148`) leaf+"L" PNG at `assets/icon/lumi_icon.png` and register `assets/icon/` in `pubspec.yaml` so the About dialog can render it directly with `Image.asset('assets/icon/lumi_icon.png')` clipped to a rounded square (`BorderRadius.circular(16)`).
   - Configure `flutter_launcher_icons` in `pubspec.yaml` (or `flutter_launcher_icons.yaml`) with `android: true`, `image_path: assets/icon/lumi_icon.png`, `adaptive_icon_background: "#3F6148"`, and `adaptive_icon_foreground: assets/icon/lumi_icon.png` (the icon's generous 22%+ safe margin ensures clean cropping in circles and squircles).

3. **Light/Dark native splash screen (`flutter_native_splash`)**
   - Configure `flutter_native_splash` for Android (both standard and `android_12` sections):
     - Light background: `#F6FBF3` (Lumi light `surface`)
     - Dark background: `#101510` (Lumi dark `surface`)
     - Centered lockup: transparent 1024×1024 PNGs `assets/icon/splash_lockup_light.png` and `assets/icon/splash_lockup_dark.png` combining the pre-rounded matte-green Lumi icon (`312×312`, `76px` corner radius) with `"Lumi CBT"` directly underneath (`#3F6148` light / `#96D5A6` dark), sized inside Android 12+'s circular safe zone with no separate bottom branding slot (avoiding aspect-ratio stretching).
   - Note: `flutter_native_splash` is a dev-only code/resource generator; no runtime splash package call is needed because Android removes the native splash automatically on Flutter's first frame.

4. **About section & dialog (`about_section.dart` + `about_dialog.dart`)**
   - `AboutSection` (`lib/features/settings/widgets/about_section.dart`): matches `InterfaceSection` (`labelLarge` primary heading `'About'`, `Spacing.sm`, `SettingsTile(icon: Icons.info_outline, title: 'About Lumi', description: 'Version $version', onTap: () => showAboutLumiDialog(context, version: version))`). Never disables when Storage is busy.
   - `AboutLumiDialog` (`lib/features/settings/widgets/about_dialog.dart`): Material 3 `AlertDialog` with a 56×56 rounded `Image.asset('assets/icon/lumi_icon.png')`, `'Lumi CBT'` (`titleLarge`), `'Version $version'` (`bodyMedium`, `onSurfaceVariant`), short description (`'A personal, offline app for capturing anxious thoughts and working through CBT exercises.'`), muted workbook credit (`'Exercises and supplements borrowed from CBT Toolbox for Children & Adolescents (Phifer, Crowder, Elsenraat, Hull; PESI, 2017).'`), and a `'Close'` `TextButton` with `minimumSize: Size(0, 48)`.

## Risks / Trade-offs

- **Native Android splash follows OS Dark/Light mode, not in-app Theme override** → Expected Android platform behavior because the OS splash renders before Dart/SQLite loads `app_settings`; using Lumi's exact light/dark surface colors makes the transition seamless for `System default` and calm for explicit overrides.
- **Theme guard test (`no_hardcoded_colors_test.dart`)** → All Dart widgets in `about_section.dart` and `about_dialog.dart` use only `Theme.of(context).colorScheme` tokens (no hex colors in `lib/`). Hex colors `#3F6148`, `#F6FBF3`, `#101510` live only in native Android XML / generator YAML config.
