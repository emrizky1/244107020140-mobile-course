# Residual Risk Register

Likelihood and impact are qualitative initial judgments for this prototype. Acceptance applies only to the classroom/demo scope and is not production approval.

| ID | Residual risk | Likelihood | Impact | Priority | Decision / action | Status |
|---|---|---:|---:|---:|---|---|
| SEC-001 | Mock client authentication does not establish server identity or enforce authorization | High | Critical | Critical | Do not use for production. Backend owner must implement authentication, authorization, token rotation/revocation, then verify negative cases. | Open; not accepted for production |
| SEC-002 | Direct client use of a Gemini API key permits extraction and quota abuse | Medium | High | High | Temporarily accepted only for a user-supplied key in the educational prototype. Before shared production use, proxy through backend, restrict, monitor, and rotate. | Accepted for demo with explicit limit |
| SEC-005 | Android release uses the debug signing key | Medium | Critical | Critical | No distributed release until production signing is provisioned outside source control and release artifact is verified. | Open; not accepted for distribution |
| SEC-006 | Local SQLite notes may be readable on compromised devices/backups and have no documented retention | Medium | High | High | Demo acceptance only for non-sensitive notes. Minimize content and define deletion; evaluate encryption before storing confidential data. | Accepted for demo with explicit limit |
| SEC-007 | Firebase/API backend authorization, rate limits, and rules could not be reviewed from this client repository | Unknown | High | High | Backend owner must review object-level authorization, least privilege, abuse controls, and audit logs; run authorized integration tests. | Open / out of scope |
| SEC-008 | Android hardening has not been validated on a built release and physical device | Low | Medium | Medium | Validate manifest merge, backup behavior, and cleartext rejection on a controlled device before release. | Open verification task |

## Acceptance rationale

Only SEC-002 and SEC-006 are temporarily accepted for a local educational prototype, with non-production data and no shared production key. SEC-001 and SEC-005 block production authentication/distribution. Unknown backend controls and unverified device behavior remain open; absence of evidence is not treated as evidence of security.
