# Week 14 Beta Release Report

> Status: **candidate built and distributed to one Firebase App Distribution tester; the tester reports accepting the invitation and opening the app. A debug validation run confirmed `beta_app_started` in Analytics DebugView and a synthetic non-fatal report in Crashlytics.**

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
- Testers / device / OS: The user reports opening the distributed app and completing app checks on their Android phone with no issues observed. Device model and OS for this App Distribution test were not recorded. Separately, a debug telemetry validation APK was run on device model `24095PCADG`, Android 16; the original release APK was restored afterward and the temporary Analytics debug property was cleared.
- Device screenshot: [`screenshots/android-test-install.png`](../screenshots/android-test-install.png) shows the installed app at its empty login screen; no credentials or personal data were entered.
- Validation steps for a tester: install build `1.0.0+2`; sign in with a test account; verify Home, announcement navigation, notes, and chat; confirm no secrets or real personal data are used; capture sanitized results.
- Local Analytics evidence: With the device's DNS changed to a configuration that resolves Firebase endpoints, the debug validation app logged and uploaded `beta_app_started`.
- Crashlytics evidence: The gated synthetic non-fatal report was emitted by the debug validation APK. Device logs show successful HTTP 200 responses from the Crashlytics report transport.
- Firebase dashboard status: Google Analytics is enabled. DebugView displayed `beta_app_started`, `screen_view`, and `user_engagement` (3 events total) from the validation device.
- Crashlytics dashboard status: The non-fatals view displayed the controlled validation issue, **5 events / 1 user**. The overview showed **100% crash-free users and sessions** for the selected 7-day range; this small test sample is not a reliability estimate.
- Dashboard screenshot: Not saved as a repository file. The live Firebase DebugView and Crashlytics views were verified. The app screenshot at `screenshots/android-test-install.png` remains available as device evidence.

## Finding, impact, and decision

- Finding: The tester reports opening and exercising the distributed app without issues. The first telemetry attempt was blocked by Private DNS resolving Firebase's Crashlytics endpoint to `0.0.0.0`. After the user changed the DNS setting, the endpoint resolved, Analytics events appeared in DebugView, and Crashlytics showed the synthetic non-fatal report.
- Impact: Remote crash and feature-usage signals cannot yet guide a rollout decision.
- Decision: **Continue the limited internal beta; do not expand beyond the invited tester yet.** App checks were reported clean, and both telemetry systems received their test signals. Keep telemetry on a network/DNS configuration that permits Firebase endpoints.
- Next steps: capture a sanitized screenshot of DebugView and the Crashlytics non-fatal issue for the assignment evidence; record device/OS and specific core-flow results; configure a proper release signing key before any Play release. Recheck App Distribution acceptance/download counters after they refresh.

## AI and log handling

- AI used: OpenAI Codex assisted with repository inspection and implementation.
- Sanitized context supplied: project configuration, CI workflow, and source files relevant to Firebase initialization. No credentials, tokens, user IDs, private URLs, or production log payloads were supplied.
- Suggestions verified: dependency resolution and the configured build/test commands are recorded above. Firebase dashboard receipt and device behavior still require manual verification in the actual test environment.

## Reflection

Before expanding a beta, require passing analysis/tests, a traceable artifact and commit, successful installation on supported test devices, verified key flows, no unresolved high-impact crashes, and dashboard evidence tied to the candidate version. Hold when a reproducible crash affects a key flow, user data may be exposed, or telemetry cannot be linked to the release. Monitoring must not receive passwords, authentication tokens, email addresses, user IDs, private URLs, form contents, or other sensitive payloads.
