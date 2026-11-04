# Flutter Testing Guidance

## Unit tests

Cover domain logic, repository behavior, DTO parsing, error mapping, cache policy, and Cubit/Bloc transitions. Test both successful and failure paths, including empty results and expired or missing tokens.

Use fakes or mocks at boundaries so unit tests do not require a live API, real secure storage, or a network connection.

## Widget tests

Test feature screens and important shared widgets with controlled Cubit/Bloc states. Verify loading, success, empty, validation failure, retry, navigation, and offline read-only presentation. Keep widget tests independent of real backend endpoints.

## Integration tests

Exercise critical journeys on Android and iOS targets where practical:

- register/login, session restoration, and logout;
- project and task read/write flows;
- filters, sorting, dashboard summaries, and authentication redirects;
- read-only cached data while offline and recovery after reconnection.

Use a controlled test backend or contract-compatible test environment. Do not invent endpoint behavior in tests; derive requests and assertions from `backend/taskflow_backend_docs/API_CONTRACT.md`.

## Test boundaries

- Assert repository calls and mapped domain results, not Dio implementation details in presentation tests.
- Test user-visible behavior rather than private widget structure.
- Include malformed payloads, validation errors, unauthorized responses, timeouts, and empty collections.
- Keep tests deterministic: fixed clocks, isolated storage, predictable fixtures, and no dependence on production data.

## Quality gate

Run formatting, static analysis, unit tests, widget tests, and the relevant integration suite for every changed feature. Add a regression test before fixing a reproducible defect.
