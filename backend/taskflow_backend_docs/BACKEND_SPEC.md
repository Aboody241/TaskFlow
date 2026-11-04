# Backend Specification

## 1. System shape

TaskFlow uses a single Laravel application (Modular Monolith) backed by PostgreSQL.

```text
Flutter (Android / iOS)
        |
        | HTTPS + JSON + Sanctum Bearer Token
        v
Laravel REST API (/api/v1)
        |
        v
PostgreSQL
```

Laravel is responsible for authentication, authorization, validation, business rules, persistence, and dashboard aggregation. Flutter is responsible for presentation and client-side state; it is not a trusted security boundary.

## 2. Core entities

- User: owns projects and tasks.
- Project: belongs to one user and contains zero or more tasks.
- Task: belongs to one user and optionally to one project.

A task has its own `user_id` even when it belongs to a project. This makes ownership checks direct and prevents a task from being exposed merely because a project ID was manipulated.

## 3. Business rules

1. A user can access only their own projects and tasks.
2. `name` is required for a project.
3. `title` is required for a task.
4. A task may have `project_id = null`.
5. A non-null `project_id` must identify a project owned by the same authenticated user.
6. Status must be one of `todo`, `in_progress`, `completed`.
7. Priority must be one of `low`, `medium`, `high`.
8. A task is overdue when `due_date` is before the current time and status is not `completed`.
9. A completed task is never overdue.
10. Completion percentage = completed task count / total task count × 100. If there are no tasks, return zero.
11. Project deletion requires an explicit task action: `keep` or `delete`.
12. All project deletion effects occur atomically in a database transaction.
13. The backend must not trust client-supplied `user_id`.
14. Lists must be paginated and bounded.

## 4. Authentication

Use Laravel Sanctum personal access tokens for the mobile application.

- Registration creates a user and returns an authenticated token.
- Login validates credentials and returns a token.
- Logout revokes the current token.
- Protected endpoints require `Authorization: Bearer <token>`.
- `/auth/me` returns the authenticated user's safe profile fields.
- Password reset uses Laravel's password broker and configured mail transport.
- Never return password hashes or raw token values except the one-time token returned during successful authentication.

Suggested token abilities are not required for the MVP; ownership authorization is mandatory regardless.

## 5. Authorization approach

Use the authenticated user relationship or explicit user-scoped queries for every resource operation.

Examples of required behavior:
- `GET /projects/{id}` must not return another user's project.
- `PUT /tasks/{id}` must not update another user's task.
- Assigning a project owned by another user must fail validation/authorization.
- Do not rely on UUID unpredictability as authorization.

Use a consistent not-found/forbidden policy. Prefer returning `404` for resources outside the authenticated user's scope to avoid confirming their existence.

## 6. Validation and error handling

Use Laravel Form Requests or equivalent centralized request validation.

- Return `422` for validation failures.
- Return `401` when unauthenticated.
- Return `404` for missing or out-of-scope resources.
- Return `201` when creating a resource.
- Return `200` for successful reads/updates.
- Return `204` for successful deletes with no response body.
- Return a safe generic `500` response in production; do not leak internals.

## 7. Query behavior

Task list supports:
- `search`: case-insensitive partial title match.
- `status`
- `priority`
- `project_id`
- `overdue`: `true` or `false`
- `sort`: `due_date`, `priority`, `created_at`
- `direction`: `asc` or `desc`
- `page`
- `per_page` (default 20, maximum 100)

Project list is paginated. Dashboard counts and upcoming tasks are scoped to the authenticated user.

## 8. Data deletion

No soft deletes in MVP.

### Project deletion

Endpoint: `DELETE /api/v1/projects/{id}`

Body:
```json
{
  "tasks_action": "keep"
}
```

- `keep`: set `project_id = null` for all tasks belonging to that project and user; delete the project.
- `delete`: permanently delete all tasks belonging to that project and user; delete the project.
- Missing or invalid `tasks_action` returns `422`.
- Entire operation is one transaction.
- Project must belong to the authenticated user.

## 9. Security baseline

- HTTPS in deployed environments.
- Sanctum authentication on all private routes.
- Server-side authorization and validation.
- Secure password hashing via Laravel's supported hasher.
- Mass-assignment protection.
- No secrets committed to Git.
- Rate-limit authentication and password-reset endpoints.
- Avoid logging passwords, tokens, or sensitive request payloads.
- Keep CORS origins restricted to the actual clients/environments when deployed.

## 10. Minimal architecture guidance

Use normal Laravel conventions:
- Models and relationships.
- Form Requests for validation.
- API Resources for response serialization.
- Controllers for HTTP orchestration.
- A small service/action for transactional project deletion if useful.
- Feature tests for API behavior.

Do not create interfaces, repositories, factories, managers, or abstraction layers without a concrete need.
