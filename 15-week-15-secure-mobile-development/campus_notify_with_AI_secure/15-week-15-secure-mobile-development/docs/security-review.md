# Security Review

## Scope and method

Reviewed the current Flutter source, Android manifest and Gradle release configuration, iOS app transport settings, dependencies, local storage, authentication, AI integration, push-token handling, and logs. Reviewed only this application; no external service was scanned. Findings below are tied to source locations and were checked against current code. No production secrets or real personal data were used.

## Findings

| ID | Finding / OWASP Mobile Top 10 (2024) | Evidence and impact | Mitigation / status |
|---|---|---|---|
| SEC-001 | Mock authentication issues predictable client-created tokens (M3 Insecure Authentication/Authorization; M4 Insufficient Input/Output Validation) | `lib/features/auth/data/repositories/auth_repository_impl.dart` constructs `mock-access-for-$email` and `mock-refresh-for-$email`; refresh similarly returns a local mock. There is no server identity or authorization here. A client-side token cannot prove identity or protect API actions. | Open, High. Replace with a real authenticated backend, server-side authorization, short-lived tokens, rotation and revocation. No backend is configured to verify this fix. |
| SEC-002 | User API key is used directly by the mobile client (M1 Improper Credential Usage) | `lib/ai/ai_service.dart` reads the user-entered key and sends it in `x-goog-api-key` to `generativelanguage.googleapis.com`. Secure storage protects at rest but the key is available to the running app and can be extracted on a compromised device. | Open, High for a shared/project key. Use a backend proxy and provider-side restrictions, quotas, monitoring, and rotation. User-supplied personal keys reduce shared-secret exposure but do not eliminate extraction. |
| SEC-003 | FCM token was exposed in the home screen and registration logs (M6 Inadequate Privacy Controls) | `home_page.dart` rendered a selectable token prefix; `push_service.dart` logged a token prefix and raw exception. A device token is a persistent device identifier. | Fixed. UI no longer renders token; logs are generic. Verify by source inspection and static checks. |
| SEC-004 | Android cleartext and backup policy were implicit (M8 Security Misconfiguration; M9 Insecure Data Storage) | Main manifest previously lacked cleartext/backup restrictions. Sensitive local data could be included in OS backup depending on platform defaults. | Fixed for Android: explicit no cleartext, no backup, system trust anchors. Runtime policy validation on a device remains outstanding. |
| SEC-005 | Release build is signed with the debug key (M7 Insufficient Binary Protections; supply-chain/build integrity) | `android/app/build.gradle.kts` sets release `signingConfig` to `debug`. This is unsuitable for distribution and compromises release identity. | Open, High before distribution. Configure a protected production signing key through CI/local secret management; never commit the key. |
| SEC-006 | Notes are stored in local SQLite without demonstrated encryption or retention controls (M6 Privacy; M9 Insecure Data Storage) | `lib/features/notes/data/notes_database.dart` opens a local SQLite database. No database encryption or retention policy was found in the reviewed code. | Open, Medium/High depending on note content. Minimize sensitive content, define deletion/retention, and evaluate encryption if restricted data is necessary. Device filesystem protections are not proof of database encryption. |

## Implemented hardening and evidence

| Fix | Before | After | Verification |
|---|---|---|---|
| Android transport and backup policy | Main manifest did not define these policies. | Main manifest disables backup and cleartext and references an explicit network configuration; that configuration denies cleartext and trusts system CAs. | Inspect merged release manifest and verify HTTP rejection on a controlled Android device before release. Static source check confirms declarations; device check remains pending. |
| FCM token display | Home page rendered a selectable token prefix. | Token is no longer rendered; only a generic unavailable state can be shown. | Source search confirms no FCM token label/display in the home page; Flutter analyze and tests pass. |
| FCM token logging | Registration logged token prefix and raw exception text. | Registration and failure logs are generic and contain neither value. | Source search confirms disclosure strings are absent; Flutter analyze and tests pass. |
| Logout storage scope | `TokenStore.clear()` deleted every value in the secure-storage namespace. | It deletes only this store's access and refresh keys. | Source inspection confirms key-scoped deletions; existing Flutter tests pass. Device plugin behavior remains pending. |

## AI-assisted review and manual verification

No repository source or credential was sent to an external AI service for this exercise. The review used the following redacted review prompt as a method template: “Act as a mobile application security reviewer. Map this redacted Flutter authentication, Dio, and storage excerpt to OWASP Mobile Top 10 (2024). For each hypothesis, give rationale, impact, code evidence to inspect, and a verification step. Mark uncertainty and do not invent API or package behavior.”

Manual verification rejected any inference that OS-backed secure storage makes a client-held API key unextractable. The current app code confirms the key is loaded into client memory and sent in a request header; therefore the residual-risk finding remains open. Recommendations in this report are tied to inspected repository code, while untested backend and runtime behavior is explicitly marked unknown.

## Verification record

| Check | Result |
|---|---|
| Source/configuration inspection | Confirmed the four changes above in the working tree. |
| `flutter analyze --fatal-infos` | Passed: no issues found. |
| `flutter test` | Passed: all tests passed. |
| Android install/network-capture/backup test | Not performed: no authorized test device/backend was provided. |
| iOS runtime and certificate-failure test | Not performed: no iOS device/runtime test available. |

No claim is made that static checks prove device or backend security.
