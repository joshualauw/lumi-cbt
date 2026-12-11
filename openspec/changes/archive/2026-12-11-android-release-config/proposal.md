# Proposal

## Why

Lumi CBT is ready to be sideloaded as a personal release APK on Android, but the Android build still uses Flutter's placeholder `com.example.lumi_cbt` application ID, raw `lumi-cbt` launcher label, and debug signing keys for release builds. Configuring a permanent application ID, proper display name, side-by-side debug build suffix, and local release keystore lets the user install a signed release APK alongside future dev builds without overwriting their personal therapy data.

## What Changes

- **Set permanent Android identity**: change `namespace`, `applicationId`, and `MainActivity.kt` package from `com.example.lumi_cbt` to `com.joshualauw.lumi_cbt`.
- **Set launcher display name via manifest placeholder**: replace `android:label="lumi-cbt"` in `AndroidManifest.xml` with `android:label="${appName}"`, resolving to `"Lumi CBT"` for release builds and `"Lumi CBT Dev"` for debug builds.
- **Enable side-by-side debug and release installs**: add `applicationIdSuffix = ".debug"` to the Android `debug` build type so `flutter run` installs as `com.joshualauw.lumi_cbt.debug` without clashing with the signed release app's database.
- **Wire local release signing**: configure `signingConfigs.release` in `android/app/build.gradle.kts` to load from gitignored `android/key.properties` and `android/lumi-release.jks`, add a committed `android/key.properties.example` template, generate the local keystore and `android/key.properties` during apply, and build the signed release APK (`0.1.0+1`).

## Capabilities

### New Capabilities

_(none — build and release configuration only; `skip_specs: true` set in `.openspec.yaml`)_

### Modified Capabilities

_(none)_

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | android-release-config | — | Update Android applicationId/namespace/MainActivity, add side-by-side debug suffix and appName placeholder, wire Gradle release signing with `key.properties.example`, generate local gitignored keystore + `key.properties`, and build the signed release APK |

## Impact

- **Users and features** (`GLOSSARY.md`): Me (the user); no domain features or terms change. `GLOSSARY.md` does not need updating at archive.
- **Out of scope**: Play Store publishing, bumping `pubspec.yaml` version beyond `0.1.0+1`, CI/CD signing automation, iOS signing, or any Flutter UI/database changes.
- **Code**: `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/kotlin/com/joshualauw/lumi_cbt/MainActivity.kt` (moved from `com/example/lumi_cbt/`), `android/key.properties.example` (committed); plus local gitignored `android/lumi-release.jks` and `android/key.properties`.
- **Data**: no database schema change, no migration, no Backup format change. Debug builds get an isolated app ID (`com.joshualauw.lumi_cbt.debug`) with their own separate SQLite database.
- **UI**: no (`mockup.html` is not needed).
