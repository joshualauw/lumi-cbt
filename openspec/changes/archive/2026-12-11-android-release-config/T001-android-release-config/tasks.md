# Tasks

<!-- Build/release configuration change (skip_specs: true; no behavioral UI specs). -->

## 1. Android Identity and Side-by-Side Debug Build

- [x] 1.1 [feat] Update `android/app/build.gradle.kts` (`namespace` and `applicationId` to `com.joshualauw.lumi_cbt`, `manifestPlaceholders["appName"] = "Lumi CBT"`, `buildTypes.debug` with `applicationIdSuffix = ".debug"` and `manifestPlaceholders["appName"] = "Lumi CBT Dev"`) and change `android:label` in `android/app/src/main/AndroidManifest.xml` to `${appName}` — verify both files match the design
- [x] 1.2 [refactor] Move `MainActivity.kt` from `android/app/src/main/kotlin/com/example/lumi_cbt/` to `android/app/src/main/kotlin/com/joshualauw/lumi_cbt/`, update its `package` declaration to `com.joshualauw.lumi_cbt`, and delete empty `com/example` folders — verify no `com.example.lumi_cbt` references remain under `android/`

## 2. Local Release Signing and APK Build

- [x] 2.1 [feat] Create committed `android/key.properties.example` and configure `signingConfigs.release` in `android/app/build.gradle.kts` to load `android/key.properties` (throwing a clear Gradle error if a release build runs without it) — verify Gradle config compiles
- [x] 2.2 [feat] Generate local gitignored `android/lumi-release.jks` (RSA 2048-bit, 10,000-day validity, alias `lumi`) via JDK 17 `keytool` with a strong generated password and write local gitignored `android/key.properties` — verify `git check-ignore` ignores both files and `git status` does not list them
- [x] 2.3 [feat] Run `flutter build apk --release`, verify `build/app/outputs/flutter-apk/app-release.apk` exists and is signed with the `lumi` release certificate (via `keytool -printcert -jarfile`), and verify `flutter analyze` and `flutter test` pass

## Workflow follow-up

- Remind the user to back up `android/lumi-release.jks` and `android/key.properties` to a password manager or safe location outside the repo.
- After `/opsx-apply` finishes, run `/opsx-archive` and update `ARCHITECTURE.md` via `/architect` to mark `Android application ID` and `Release signing keystore` resolved.
