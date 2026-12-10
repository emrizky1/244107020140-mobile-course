# Week 15: Secure Mobile Development

## Objectives

Review the Campus Notify Flutter application using OWASP Mobile Top 10 (2024), model threats to its data and services, apply practical mobile hardening, and record evidence and residual risk. The review is limited to this source repository and its local Android/iOS project configuration. No third-party service was scanned and no production credentials or personal data were used.

## Scope and method

Reviewed authentication/session handling, AI API-key handling, push token display and logs, Android network/backup configuration, local SQLite notes, dependencies, and release signing configuration. Static source review and local Flutter analysis/tests are the verification methods. A device/emulator and authorized live backend were not available for runtime security testing.

## Result summary

Implemented four hardening changes in the application:

1. Android now denies cleartext traffic, disables app backup, and explicitly uses system certificate trust through a network security configuration.
2. The home screen no longer displays the FCM registration token.
3. Push registration logs no longer include token prefixes or raw transport exceptions.
4. Logout deletes only the app's access and refresh token entries from secure storage instead of deleting every entry in the shared secure-storage namespace.

Session tokens and the AI provider key already use `flutter_secure_storage`. The review also found unresolved architectural risks: login and refresh are mocks; the AI API key is sent directly from the client to Google; Android release currently uses the debug signing key; and the API base URL is a placeholder. These are recorded as open findings and residual risks rather than represented as completed fixes. See [threat model](docs/threat-model.md), [security review](docs/security-review.md), and [risk register](docs/risk-register.md).

## Verification summary

Verification evidence and commands are in `docs/security-review.md`. `flutter analyze --fatal-infos` completed with no issues and `flutter test` passed all tests. Device behavior, certificate failure behavior, and production authentication cannot be claimed without a configured backend and device/emulator.

## Reflection

### Which security risk has the greatest impact on this application, and why?

The highest-impact risk is the mock authentication and refresh implementation. It creates predictable client-side tokens and does not establish a real server-verified identity, so protected actions cannot be trusted in a release system. The AI provider key embedded in a user's client workflow is also exposed to extraction and quota abuse; secure local storage protects it at rest but cannot make a client-held provider credential secret.

### Which control failed or is missing, and how did you prioritize the fix?

The app previously rendered an FCM token and logged its prefix and raw request exceptions. I removed the token display and made registration logs generic because these were direct, low-cost disclosures of a device identifier. Android also lacked an explicit cleartext and backup policy; I added both platform controls. Real authentication, a backend proxy for AI calls, and production signing require service ownership and release credentials, so they are documented as high-priority open work rather than simulated in this source-only exercise.

### Which part of the AI output did you reject after verification, and why?

No external AI-generated code-review findings were used as evidence in this submission. I treated the module's example fixes as hypotheses and verified each change against this repository. In particular, I did not claim that secure storage hides the AI key from a rooted device or from inspection of the app process; secure storage only improves protection at rest.

### Which residual risk did you accept, and with what justification?

For this educational prototype only, the direct client-to-Google AI key flow remains accepted temporarily because the app has no server proxy in this workspace and the key is user-supplied and stored with OS-backed secure storage. This is not acceptable for a production shared key: move provider credentials to a backend, restrict and rotate them, and monitor usage before release. The demo mock authentication and debug signing key are likewise not production-ready and must be replaced before distribution.

## Evidence index

- `docs/threat-model.md`: assets, threat actors, attack paths, controls, and initial risk.
- `docs/security-review.md`: verified findings, evidence, remediation, and verification results.
- `docs/risk-register.md`: residual risks, owners/actions, and acceptance decisions.
- `screenshots/`: source/configuration verification capture. No application or account data is included.

## Reproduction

From the project root, run `flutter analyze --fatal-infos` and `flutter test`. Build and install only on a device/emulator you control. Do not use real credentials in tests or share unredacted logs/screenshots.
