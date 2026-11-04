# Mobile Security Guidance

## Credentials and tokens

- Store Sanctum bearer tokens only with `flutter_secure_storage`.
- Never log tokens, passwords, full authorization headers, or sensitive API payloads.
- Clear the stored token and authenticated in-memory state on logout or confirmed authentication failure.
- Keep password fields out of analytics, crash reports, screenshots, and copied text where practical.

## Network and API use

- Send credentials only to the configured HTTPS API in production; do not disable certificate or TLS validation.
- Attach bearer tokens through the shared Dio client, not ad hoc request code.
- Treat all server data as untrusted input and render it safely.
- Respect the backend contract and never send a client-controlled `user_id` as an ownership decision.
- Avoid exposing raw server errors or internal details to users.

## Authorization and data scope

- Authentication gates in `go_router` are navigation convenience, not authorization; the backend remains authoritative.
- Do not assume cached data is current or authorized after a session changes. Clear or re-scope cache on account changes and logout.
- Keep offline mode read-only and fail closed when a required permission or fresh authentication state is unavailable.

## Local data and diagnostics

- Cache only the minimum read-only data needed for the offline experience.
- Do not store passwords, reset tokens, or long-lived secrets in the cache.
- Redact personal data from debug logs and crash diagnostics.
- Review third-party packages, permissions, and release configuration before shipping.
