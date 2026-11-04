# TaskFlow Backend Documentation

**Version:** 1.0  
**Status:** Implementation-ready baseline  
**Purpose:** Source of truth for the coding agent implementing the TaskFlow backend.

## Documentation map

1. `AGENT_GUIDE.md` — implementation instructions, scope and workflow.
2. `BACKEND_SPEC.md` — architecture, conventions and business rules.
3. `DATABASE.md` — PostgreSQL schema and deletion behavior.
4. `API_CONTRACT.md` — REST endpoints, parameters and response formats.
5. `TESTING.md` — required automated tests and completion criteria.

Read all five files before implementation. If two requirements appear to conflict, follow the latest explicit decisions in this documentation and report the conflict rather than silently inventing behavior.

## Approved stack

- Laravel (use the current stable version compatible with the selected PHP runtime).
- PostgreSQL.
- Laravel Sanctum using personal access tokens for the mobile client.
- REST API, JSON, versioned under `/api/v1`.
- Flutter client for Android and iOS; application language is English.

## Product summary

TaskFlow is a personal task and project management application. Each account owns its own projects and tasks. A task may belong to one project or be independent.

## Important scope boundary

This is a deliberately small backend. Implement only the requirements in these documents. Do not introduce microservices, queues, WebSockets, complex caching, roles/teams, recurring tasks, attachments, notifications, AI features, or soft deletes.

The backend is a supporting part of a Mobile Engineering project. Prefer straightforward Laravel conventions over custom infrastructure.
