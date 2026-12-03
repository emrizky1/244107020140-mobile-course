# Week 14 Beta Release Report

> Status: **prepared locally; distribution and live telemetry verification remain pending**. No Play Console or Firebase App Distribution upload, tester installation, or dashboard result is claimed without account/device evidence.

## Candidate identity

| Field | Value |
|---|---|
| App version / build | `1.0.0+2` |
| Android application ID | `com.example.campus_notify` |
| Source commit | `7ed98a81a4d2b2179d6dd44b5285cc072140b052` (`feat: prepare Week 14 beta release candidate`) |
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
| `flutter build appbundle --release` | Passed | `build/app/outputs/bundle/release/app-release.aab`, 55.7 MB; SHA-256 `5162ceb7b4b4f9581d9f0b7bd1f0ac0d0e4fb70ca3f6ab67651439cb6016fd1d` |

## Distribution and test evidence

- Track / service: Not uploaded; no Play Console or App Distribution release is represented as complete.
- Testers / device / OS: No Android device/emulator is connected (`flutter devices` found only macOS); no tester installation was performed.
- Validation steps for a tester: install build `1.0.0+2`; sign in with a test account; verify Home, announcement navigation, notes, and chat; confirm no secrets or real personal data are used; capture sanitized results.
- Firebase dashboard screenshot: Pending. Firebase dashboard access and an Android test installation were unavailable, so receipt of `beta_app_started` and any Crashlytics test report is unverified. After installation, verify the event in Analytics DebugView/Events and send a controlled test error to Crashlytics. Do not trigger a fatal crash on a production device.

## Finding, impact, and decision

- Finding: Local code/configuration is prepared for telemetry, but remote receipt is unverified because no test installation or Firebase dashboard session was available.
- Impact: Crash reporting and feature-usage evidence cannot yet guide a rollout decision.
- Decision: **Hold distribution expansion** until an invited tester installs the candidate, the non-sensitive event appears in Analytics, Crashlytics receives a controlled test report, and core flows pass.
- Next steps: use an authorized private testing track; invite a small tester group; collect device/OS, reproduction steps, expected/actual results, and sanitized evidence; resolve any key-flow issue before expanding.

## AI and log handling

- AI used: OpenAI Codex assisted with repository inspection and implementation.
- Sanitized context supplied: project configuration, CI workflow, and source files relevant to Firebase initialization. No credentials, tokens, user IDs, private URLs, or production log payloads were supplied.
- Suggestions verified: dependency resolution and the configured build/test commands are recorded above. Firebase dashboard receipt and device behavior still require manual verification in the actual test environment.

## Reflection

Before expanding a beta, require passing analysis/tests, a traceable artifact and commit, successful installation on supported test devices, verified key flows, no unresolved high-impact crashes, and dashboard evidence tied to the candidate version. Hold when a reproducible crash affects a key flow, user data may be exposed, or telemetry cannot be linked to the release. Monitoring must not receive passwords, authentication tokens, email addresses, user IDs, private URLs, form contents, or other sensitive payloads.
