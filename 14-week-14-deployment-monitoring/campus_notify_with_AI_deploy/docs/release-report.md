# Week 14 Beta Release Report

> Status: **candidate built; Firebase App Distribution release `1.0.0 (2)` was distributed to one tester, who reports accepting the invitation and opening the app; remote telemetry receipt remains pending**. Console counters had not refreshed when last checked.

## Candidate identity

| Field | Value |
|---|---|
| App version / build | `1.0.0+2` |
| Android application ID | `com.example.campus_notify` |
| Source commit | `071d550b0a91d95e26eb9e1b87caabf03b4df3a3` (candidate plus gated telemetry validation path and device evidence) |
| Artifact | Android App Bundle (`build/app/outputs/bundle/release/app-release.aab`) |
| Signing | Current Gradle release configuration uses the debug signing key; this is for a local classroom demonstration only and is not suitable for Play distribution |
| Distribution track | Firebase App Distribution release `1.0.0 (2)`; console reported successful distribution to one invited tester. Play distribution is not configured, and the debug signing key is unsuitable for Play |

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

- Track / service: Firebase App Distribution, release `1.0.0 (2)`, distributed successfully to one tester. The tester reports accepting the invitation and opening the app from the distribution flow. At the last console check, counters still showed invited 1, accepted 0, downloaded 0; these server-side counters are pending refresh and are not claimed as verified.
- Testers / device / OS: The user reports opening the distributed app and completing app checks on their Android phone with no issues observed. Device model and OS for this App Distribution test were not recorded. Separately, a release-mode telemetry test APK was installed and opened on device model `24095PCADG`, Android 16. This is one-device validation only.
- Device screenshot: [`screenshots/android-test-install.png`](../screenshots/android-test-install.png) shows the installed app at its empty login screen; no credentials or personal data were entered.
- Validation steps for a tester: install build `1.0.0+2`; sign in with a test account; verify Home, announcement navigation, notes, and chat; confirm no secrets or real personal data are used; capture sanitized results.
- Local Analytics evidence: Firebase Analytics Debug logging showed `beta_app_started` recorded by the app and queued for upload. This is local device evidence only; the upload attempt was refused by the network, so it is not proof of dashboard receipt.
- Crashlytics evidence: SDK initialized and the gated synthetic non-fatal report was emitted by the release-mode test APK. The SDK could not retrieve settings from `firebase-settings.crashlytics.com` (the device resolved it to `0.0.0.0` and the connection was refused), so server receipt remains unverified.
- Firebase dashboard status: Google Analytics has been enabled for the project. DebugView showed **0 debug devices and 0 events** when checked. Although the app logs `beta_app_started` locally, its upload was refused by the network, so dashboard receipt is not verified.
- Crashlytics dashboard status: the project page still displays **Add SDK** and no crash issues; the SDK initialized locally but could not reach the Crashlytics settings endpoint. Remote receipt is not verified.
- Dashboard screenshot: Pending. A screenshot of the app on the test device is saved at `screenshots/android-test-install.png`; no dashboard screenshot can truthfully show telemetry receipt yet.

## Finding, impact, and decision

- Finding: The tester reports opening and exercising the distributed app without issues. App Distribution’s acceptance/download counters had not refreshed at the last check. `beta_app_started` is logged locally, but DebugView has no events; Crashlytics starts on-device but cannot reach its settings endpoint. Firebase requests are refused on the test phone’s current network.
- Impact: Remote crash and feature-usage signals cannot yet guide a rollout decision.
- Decision: **Hold distribution expansion** until the non-sensitive event appears in Analytics and Crashlytics receives a controlled test report. The tester-reported app checks had no observed issues.
- Next steps: confirm App Distribution counters refresh, use a network that can reach Firebase endpoints, verify the event and synthetic non-fatal report in dashboards, and configure a release signing key before any Play release. Collect device/OS, reproduction steps, expected/actual results, and sanitized evidence before expanding.

## AI and log handling

- AI used: OpenAI Codex assisted with repository inspection and implementation.
- Sanitized context supplied: project configuration, CI workflow, and source files relevant to Firebase initialization. No credentials, tokens, user IDs, private URLs, or production log payloads were supplied.
- Suggestions verified: dependency resolution and the configured build/test commands are recorded above. Firebase dashboard receipt and device behavior still require manual verification in the actual test environment.

## Reflection

Before expanding a beta, require passing analysis/tests, a traceable artifact and commit, successful installation on supported test devices, verified key flows, no unresolved high-impact crashes, and dashboard evidence tied to the candidate version. Hold when a reproducible crash affects a key flow, user data may be exposed, or telemetry cannot be linked to the release. Monitoring must not receive passwords, authentication tokens, email addresses, user IDs, private URLs, form contents, or other sensitive payloads.
