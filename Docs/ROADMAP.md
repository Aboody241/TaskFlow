# TaskFlow Roadmap

## Direction

Build the Flutter Android/iOS client in small vertical slices against the existing Laravel API. The backend API contract at `backend/taskflow_backend_docs/API_CONTRACT.md` is authoritative. Complete each phase's acceptance checks before starting the next phase.

## Current baseline

- [x] Product requirements documented in `Docs/PRD.md`.
- [x] Backend implementation and API documentation present.
- [x] Flutter engineering guidance added at the project root.
- [ ] Mobile client implementation.

## Phase 0 — Contract and workspace alignment

- [x] Read the PRD and the complete backend API contract.
- [x] Confirm the mobile API base URL and development environments without changing the contract.
- [x] Create or open the Flutter project under `mobile/`.
- [x] Confirm Android and iOS builds run on a clean starter app.

**Exit criteria:** A clean Flutter app builds for both platforms and the client configuration has a documented API base URL.

## Phase 1 — Flutter foundation

- [x] Add the approved core dependencies: BLoC/Cubit, Dio, `flutter_secure_storage`, and `go_router`.
- [x] Create the feature-first `data/`, `domain/`, and `presentation/` structure.
- [x] Add shared theme, app configuration, routing shell, and common error model.
- [x] Configure formatting, static analysis, and environment-safe logging.

**Exit criteria:** The app launches, has a stable route shell, and passes formatting and static analysis.

## Phase 2 — Networking and authentication

- [x] Implement the shared Dio client with timeouts and contract-compatible error mapping.
- [x] Implement auth data sources, DTOs, repository, and Cubit.
- [x] Build login, registration, password-reset entry, session restoration, and logout flows.
- [x] Store and clear Sanctum bearer tokens only through secure storage.
- [x] Protect authenticated routes with `go_router` redirects.

**Exit criteria:** A user can authenticate, restart the app with the session restored, reach protected screens, and log out safely.

## Phase 3 — Projects and tasks vertical slice

- [x] Implement project list, details, create, edit, and delete flows.
- [x] Implement the project deletion decision: keep tasks or delete tasks.
- [x] Implement task list, details, create, edit, delete, and status update flows.
- [x] Add task status, priority, due date, project association, and independent-task handling.
- [x] Add loading, empty, validation, unauthorized, and retry states.

**Exit criteria:** Core project and task journeys work end to end against the documented API, with no invented endpoints or response formats.

## Phase 4 — Search, dashboard, profile, and settings

- [x] Add combined task search, filtering, sorting, pagination, and overdue handling.
- [x] Build the dashboard using the backend dashboard response and bounded upcoming tasks.
- [x] Add profile display/edit and password-change flows supported by the contract.
- [x] Add light/dark theme switching and persist only non-sensitive preferences.

**Exit criteria:** All in-scope PRD screens and user flows are reachable, usable, and consistent with backend data.

## Phase 5 — Limited offline read-only support

- [x] Define the minimum read-only cache for recently loaded projects, tasks, and dashboard data.
- [x] Show cached data clearly when the network is unavailable.
- [x] Keep all writes online; do not add an implicit sync queue.
- [x] Invalidate or re-scope cached data on refresh, logout, and account changes.
- [x] Test recovery when connectivity returns.

**Exit criteria:** Previously loaded read-only data remains useful offline without creating stale writes or leaking data between accounts.

## Phase 6 — Verification and hardening

- [ ] Add unit tests for models, repositories, error mapping, cache policy, and Cubit/Bloc transitions.
- [ ] Add widget tests for loading, success, empty, validation, retry, and offline states.
- [ ] Add integration tests for authentication, task/project journeys, redirects, and offline recovery.
- [ ] Verify secure logging, token handling, accessibility, responsive layouts, and performance on Android and iOS.
- [ ] Test contract edge cases: pagination, validation errors, unauthorized responses, empty collections, and null due dates.

**Exit criteria:** Required tests pass, critical journeys are covered, and no high-severity security or contract issue remains.

## Phase 7 — Release readiness

- [ ] Configure production environments without embedding secrets in the app.
- [ ] Verify release builds, app icons, signing configuration, and privacy disclosures.
- [ ] Run the full quality gate on release candidates.
- [ ] Prepare a short known-limitations and rollback checklist.

**Exit criteria:** A release candidate builds reproducibly, communicates its limitations, and meets the PRD definition of done.

## Explicitly out of scope for this roadmap

Microservices, teams and roles, recurring tasks, attachments, notifications, WebSockets, AI features, soft deletes, and complex sync are not part of the MVP unless the product requirements and backend contract are explicitly revised.
