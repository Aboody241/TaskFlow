# Flutter Conventions

## Naming and layout

- Use Dart lower_snake_case filenames and UpperCamelCase types.
- Name Cubits/Blocs and states after the feature and responsibility, for example `TasksCubit` and `TasksState`.
- Keep widgets small and feature-local unless they are genuinely shared.
- Group each feature by `data/`, `domain/`, and `presentation/`; avoid folders organized only by technical type.

## Dart and Flutter

- Follow `dart format` and the repository lint configuration.
- Prefer `final`, `const`, null safety, and explicit return types for public APIs.
- Keep build methods declarative; move orchestration into Cubits/Blocs or use cases where it improves clarity.
- Do not put network calls, token handling, or persistence directly in widgets.

## State, errors, and loading

- Model initial, loading, success, empty, and failure states deliberately; do not use ambiguous booleans.
- Emit one user-actionable error state and preserve useful existing data when a background refresh fails.
- Map Dio/API failures to a small application error model at the data boundary.
- Display server validation messages only after safely mapping the contract-defined error shape.

## API and repositories

- Keep endpoint paths, JSON field names, query parameters, and status handling aligned with `backend/taskflow_backend_docs/API_CONTRACT.md`.
- Keep DTO serialization in data; keep domain entities independent of JSON and Dio.
- Repositories expose intent-focused methods and hide whether data came from network or read-only cache.
- Do not add client-side fields or fallback response formats that the backend does not define.

## Reviews

Before merging, check formatting, lint, loading/error behavior, authentication boundaries, cache behavior, and tests for changed features.
