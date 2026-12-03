# Week 14 Beta Release Report

> Status: **prepared locally; distribution and live telemetry verification remain pending**. No Play Console or Firebase App Distribution upload, tester installation, or dashboard result is claimed without account/device evidence.

## Candidate identity

| Field | Value |
|---|---|
| App version / build | `1.0.0+2` |
| Android application ID | `com.example.campus_notify` |
| Source commit | `071d550b0a91d95e26eb9e1b87caabf03b4df3a3` (candidate plus gated telemetry validation path and device evidence) |
| Artifact | Android App Bundle (`build/app/outputs/bundle/release/app-release.aab`) |
| Signing | Current Gradle release configuration uses the debug signing key; this is for a local classroom demonstration only and is not suitable for Play distribution |
| Distribution track | Not uploaded. No Play Console/Firebase distribution session was available, and no Android device/emulator is connected |

## Changes in this candidate

- Added Firebase Crashlytics and Analytics Flutter packages.
- Installed Flutter and platform uncaught-error handlers to record fatal errors in Crashlytics.
- Added the non-sensitive `beta_app_started` Analytics event. It contains no user or form data.
- Added the Android Crashlytics Gradle plugin.
- Corrected the inherited CI working directory and artifact paths from the Week 13 project to this Week 14 project location in the parent course checkout.
- Kept the machine-specific Firebase Android configuration out of Git; configure `android/app/google-services.json` locally from the Firebase project before building elsewhere.

## Checks and artifact evidence

| Check | Result | Evidence |
|---|---|---|
| `flutter pub get` | Passed | Dependencies resolved; lockfile updated |
| `dart format --output=none --set-exit-if-changed lib test` | Passed | 46 files checked; no formatting changes required |
| `flutter analyze --fatal-infos` | Passed | No issues found |
| `flutter test` | Passed | All 33 tests passed |
| `flutter build appbundle --release` | Passed | `build/app/outputs/bundle/release/app-release.aab`, 55.7 MB; SHA-256 `b2ff34b0033d29abfb6d377fde13a0b5595f1438d95c8f7332f4a5b490b04c35` |

## Distribution and test evidence

- Track / service: Not uploaded; no Play Console or App Distribution release is represented as complete.
- Testers / device / OS: Installed and opened the release-mode telemetry test APK on device model `24095PCADG`, Android 16. This is a single-device validation, not an invited beta cohort.
- Device screenshot: [`screenshots/android-test-install.png`](../screenshots/android-test-install.png) shows the installed app at its empty login screen; no credentials or personal data were entered.
- Validation steps for a tester: install build `1.0.0+2`; sign in with a test account; verify Home, announcement navigation, notes, and chat; confirm no secrets or real personal data are used; capture sanitized results.
- Local Analytics evidence: Firebase Analytics Debug logging showed `beta_app_started` recorded by the app and queued for upload. This is local device evidence only; the upload attempt was refused by the network, so it is not proof of dashboard receipt.
- Crashlytics evidence: SDK initialized and the gated synthetic non-fatal report was emitted by the release-mode test APK. The SDK could not retrieve settings from `firebase-settings.crashlytics.com` (the device resolved it to `0.0.0.0` and the connection was refused), so server receipt remains unverified.
- Firebase dashboard screenshot: Pending. The correct Google account has access to the Firebase project, but Google Analytics is not enabled yet. Firebase now presents a setup form that creates a Google Analytics account/property, asks for acceptance of Google Analytics terms, and shows optional data-sharing defaults. The form has not been submitted.

## Finding, impact, and decision

- Finding: `beta_app_started` is logged locally and the test Crashlytics SDK starts, but Firebase endpoint requests are refused on this Wi-Fi network; the Analytics service is also awaiting project setup.
- Impact: Remote crash and feature-usage signals cannot yet guide a rollout decision.
- Decision: **Hold distribution expansion** until an invited tester installs the candidate, the non-sensitive event appears in Analytics, Crashlytics receives a controlled test report, and core flows pass.
- Next steps: finish the Analytics setup form, use a network that can reach Firebase endpoints, confirm the event and synthetic non-fatal report in dashboards, configure a release signing key, then distribute privately and invite testers. Collect device/OS, reproduction steps, expected/actual results, and sanitized evidence before expanding.

## AI and log handling

- AI used: OpenAI Codex assisted with repository inspection and implementation.
- Sanitized context supplied: project configuration, CI workflow, and source files relevant to Firebase initialization. No credentials, tokens, user IDs, private URLs, or production log payloads were supplied.
- Suggestions verified: dependency resolution and the configured build/test commands are recorded above. Firebase dashboard receipt and device behavior still require manual verification in the actual test environment.

## Reflection

Before expanding a beta, require passing analysis/tests, a traceable artifact and commit, successful installation on supported test devices, verified key flows, no unresolved high-impact crashes, and dashboard evidence tied to the candidate version. Hold when a reproducible crash affects a key flow, user data may be exposed, or telemetry cannot be linked to the release. Monitoring must not receive passwords, authentication tokens, email addresses, user IDs, private URLs, form contents, or other sensitive payloads.
