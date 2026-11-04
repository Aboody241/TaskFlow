# Flutter Architecture

## Scope

- Flutter mobile client for Android and iOS.
- The backend API contract is authoritative: `backend/taskflow_backend_docs/API_CONTRACT.md`.
- Do not infer, rename, or invent endpoints, fields, status codes, or response envelopes in the client.

## Feature-first structure

Organize client code by business feature, with the same three layers inside each feature:

```text
lib/
  core/                 # shared networking, storage, routing, errors, theme
  features/
    auth/
      data/             # DTOs, data sources, repository implementation
      domain/           # entities, repository contract, use cases when useful
      presentation/     # pages, widgets, Cubits/Blocs, states
    projects/
    tasks/
    dashboard/
    profile/
```

Keep dependencies flowing inward: presentation → domain → data. Domain code must not depend on Flutter widgets, Dio, or storage details.

## State and data flow

- Use BLoC/Cubit for screen and feature state; keep state immutable and explicit.
- Use repositories as the boundary between domain logic and remote/local data sources.
- Use Dio in a shared API client for base configuration, authentication headers, timeouts, and consistent error mapping.
- Parse API payloads in data models, then expose domain entities to presentation code.
- Use `go_router` for declarative routes and authentication-aware redirects.

## Authentication and cache

- Store the Sanctum bearer token with `flutter_secure_storage`; never persist it in ordinary preferences or logs.
- Restore the session at startup by reading the token and validating it through the contract-supported auth flow.
- Offline support is limited to read-only cached data. Writes require an online connection; do not create an implicit sync queue.
- Treat remote data as authoritative and make cache invalidation explicit after successful refreshes or mutations.

## Abstraction rule

Add an abstraction only when it protects a boundary, removes meaningful duplication, or is required for testing. Prefer small feature-local classes over generic framework layers.
