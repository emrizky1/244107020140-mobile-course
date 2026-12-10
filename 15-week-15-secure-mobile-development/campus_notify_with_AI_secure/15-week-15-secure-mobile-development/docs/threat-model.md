# Threat Model

## System and trust boundaries

Campus Notify is a Flutter client with Android/iOS storage and networking, Firebase Cloud Messaging, a placeholder campus API, and a direct Google Gemini API integration. The device is an untrusted environment: local data, runtime state, and compiled client code may be inspected. Server-side authentication/authorization is outside this repository and cannot be verified here.

## Assets and initial risk

| Asset | Classification | Threat and attack path | Existing controls | Initial risk |
|---|---|---|---|---|
| Access/refresh session tokens | Restricted | Device compromise, backup extraction, logs, stale session after logout | `flutter_secure_storage`; targeted local deletion | High |
| User-supplied AI API key | Restricted credential | Rooted-device/process inspection, binary/runtime extraction, quota theft | OS-backed secure storage; HTTPS request; no known key logging | High |
| FCM device token | Confidential identifier | UI/log disclosure enables unwanted targeting or correlation | Firebase token lifecycle; UI/log disclosure removed | Medium |
| Local notes database | Confidential user content | Device/backup extraction, unauthorized local access | SQLite app sandbox; no verified database encryption | High |
| Backend records and privileged actions | Confidential / integrity-critical | IDOR, missing authorization, replay, abuse through API | Client attaches bearer token; server controls unavailable for review | High |
| Release artifact and signing identity | Restricted integrity asset | Debug-key signing, dependency compromise, reverse engineering | Flutter release build support; dependency lockfile | High |

## Threat actors and paths

- A malicious user can alter client requests, bypass UI checks, or replay captured requests.
- A person with physical access or a rooted/jailbroken device can inspect app files, backups, process memory, and traffic endpoints.
- A network attacker can target misconfigured transport or user-installed trust roots; HTTPS and platform certificate validation are expected controls.
- A compromised or unmaintained dependency can execute code in the app's trust context.
- A repository or CI user can expose signing material or credentials if secret access and repository hygiene are weak.

Primary attack paths are local storage and backups, API requests and authorization, FCM identifiers and logs, direct AI-provider calls, dependency/build pipeline, and release signing.

## Prioritized controls

1. Replace mock authentication with server-issued short-lived access tokens, rotating refresh tokens, server-side revocation, and per-object authorization.
2. Move shared AI provider credentials behind a backend proxy; keep only user-scoped, restricted credentials on the client where unavoidable.
3. Keep tokens in OS-backed secure storage, clear them on logout/fatal refresh failure, and never display or log tokens.
4. Require HTTPS, reject cleartext, retain platform certificate validation, and test certificate failures on a controlled device.
5. Disable or narrowly scope backups; classify and minimize stored notes and define retention/deletion.
6. Use a dedicated production signing key via a protected release process, obfuscate release builds, and retain symbols securely.
7. Review pinned dependencies, provenance, licenses, and advisories continuously.

## Scope limitations

The live backend, Firebase project rules, Google API-key restrictions, device security state, and production CI/signing environment were not available. Client-side review cannot prove server authorization or provider-side credential restrictions.
