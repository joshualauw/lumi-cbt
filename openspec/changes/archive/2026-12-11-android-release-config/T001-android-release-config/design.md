---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md` for motivation and scope, and `ARCHITECTURE.md` for project foundations.

Currently `android/app/build.gradle.kts` uses `namespace = "com.example.lumi_cbt"`, `applicationId = "com.example.lumi_cbt"`, and `signingConfig = signingConfigs.getByName("debug")` for the `release` build type. `android/app/src/main/kotlin/com/example/lumi_cbt/MainActivity.kt` declares `package com.example.lumi_cbt`, and `android/app/src/main/AndroidManifest.xml` hard-codes `android:label="lumi-cbt"`. `.gitignore` already excludes `*.jks`, `*.keystore`, and `/android/key.properties`.

## Goals / Non-Goals

**Goals:**
- Set the permanent Android `applicationId` and `namespace` to `com.joshualauw.lumi_cbt` and relocate `MainActivity.kt` to match.
- Configure side-by-side debug and release installs via `applicationIdSuffix = ".debug"` and `manifestPlaceholders["appName"]` (`"Lumi CBT"` for release, `"Lumi CBT Dev"` for debug).
- Wire `signingConfigs.release` in `android/app/build.gradle.kts` to read from gitignored `android/key.properties` and `android/lumi-release.jks`, with a committed `android/key.properties.example` template.
- Generate the local keystore and `android/key.properties`, and verify `flutter build apk --release` produces a signed release APK (`0.1.0+1`).

**Non-Goals:**
- Bumping `pubspec.yaml` version beyond `0.1.0+1`.
- Play Store App Bundle (`.aab`) publishing, CI/CD secret injection, or iOS signing.

## Decisions

1. **Application ID & package alignment**
   - Set `namespace = "com.joshualauw.lumi_cbt"` and `defaultConfig.applicationId = "com.joshualauw.lumi_cbt"` in `android/app/build.gradle.kts`.
   - Move `MainActivity.kt` to `android/app/src/main/kotlin/com/joshualauw/lumi_cbt/MainActivity.kt`, update `package com.joshualauw.lumi_cbt`, and remove the empty `com/example/lumi_cbt/` directories.
   - *Technical note for `ARCHITECTURE.md`*: resolves the `Open` item **Android application ID** (`com.joshualauw.lumi_cbt`, with `.debug` suffix on debug builds).

2. **Side-by-side debug & release installs (`applicationIdSuffix` + `manifestPlaceholders`)**
   - In `buildTypes.debug`, set `applicationIdSuffix = ".debug"` and `manifestPlaceholders["appName"] = "Lumi CBT Dev"`.
   - In `defaultConfig`, set `manifestPlaceholders["appName"] = "Lumi CBT"`, and update `AndroidManifest.xml` to `android:label="${appName}"`.
   - *Alternative considered*: Separate `android/app/src/debug/AndroidManifest.xml` overriding `android:label`. Rejected as noisier than a single `manifestPlaceholders["appName"]` line in Gradle.

3. **Local release signing (`android/key.properties` + `android/lumi-release.jks`)**
   - Load `rootProject.file("key.properties")` via `java.util.Properties` at the top of `android/app/build.gradle.kts`.
   - Define `signingConfigs.create("release")` using `keyAlias`, `keyPassword`, `storeFile` (resolved relative to `android/app/` via `file(keystoreProperties.getProperty("storeFile"))`, e.g. `../lumi-release.jks`), and `storePassword` when `key.properties` exists.
   - In `buildTypes.release`, assign `signingConfig = signingConfigs.getByName("release")` when `key.properties` exists, and fail with a clear Gradle error if someone runs a release build without `android/key.properties` (preventing accidental debug-signed release APKs).
   - Commit `android/key.properties.example` with placeholder values; keep real `android/key.properties` and `android/lumi-release.jks` gitignored.
   - During apply, generate `android/lumi-release.jks` (RSA 2048-bit, 10,000-day validity, alias `lumi`) with JDK 17 `keytool` and a freshly generated strong password, write `android/key.properties`, and remind the user to back up both to a password manager / safe location.
   - *Technical note for `ARCHITECTURE.md`*: resolves the `Open` item **Release signing keystore** (local gitignored `android/lumi-release.jks` + `android/key.properties`, template in `android/key.properties.example`, loaded by `android/app/build.gradle.kts`).

## Risks / Trade-offs

- **Losing `android/lumi-release.jks` or its password** → Android refuses to install future APKs over an existing release signed with a different key. Mitigation: remind the user to back up the `.jks` file and `key.properties` outside the repo; in the worst case, Lumi's in-app JSON Backup export/import preserves all user data across a clean reinstall.
- **Building release on a fresh clone without `key.properties`** → Gradle throws a clear error explaining to copy `android/key.properties.example` to `android/key.properties`, rather than silently shipping a debug-signed APK.
