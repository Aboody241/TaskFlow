# TaskFlow REST API Contract

**Base path:** `/api/v1`  
**Content type:** `application/json`  
**Authentication:** Sanctum Bearer token, except register/login/forgot-password/reset-password.

## 1. Standard response shape

Successful resource response:
```json
{
  "success": true,
  "message": "Task created successfully",
  "data": {
    "id": "UUID",
    "title": "Study Flutter"
  }
}
```

Validation/error response:
```json
{
  "success": false,
  "message": "The given data was invalid.",
  "errors": {
    "title": ["The title field is required."]
  }
}
```

Use Laravel pagination metadata for paginated lists. Keep response structure consistent and document any framework-standard pagination envelope.

## 2. Authentication

| Method | Endpoint | Auth | Purpose |
|---|---|---|---|
| POST | `/auth/register` | No | Register and issue token |
| POST | `/auth/login` | No | Login and issue token |
| POST | `/auth/logout` | Yes | Revoke current token |
| GET | `/auth/me` | Yes | Current user profile |
| POST | `/auth/forgot-password` | No | Request password reset |
| POST | `/auth/reset-password` | No | Complete password reset |

Register request:
```json
{
  "name": "Abdullah",
  "email": "user@example.com",
  "password": "strong-password",
  "password_confirmation": "strong-password"
}
```

Login request:
```json
{
  "email": "user@example.com",
  "password": "strong-password"
}
```

Successful authentication returns safe user data and a plaintext token once:
```json
{
  "success": true,
  "message": "Authenticated successfully",
  "data": {
    "user": {
      "id": "UUID",
      "name": "Abdullah",
      "email": "user@example.com"
    },
    "token": "SANCTUM_TOKEN"
  }
}
```

Forgot-password and reset-password payloads should follow Laravel's password broker requirements. Document exact fields after implementation and ensure mail delivery is configured rather than pretending an email was sent.

## 3. Projects

All routes require authentication.

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/projects` | Paginated projects |
| POST | `/projects` | Create project |
| GET | `/projects/{id}` | Project details |
| PUT | `/projects/{id}` | Update project |
| DELETE | `/projects/{id}` | Delete project with task decision |

Create/update fields:
- `name` (required on create, max 150)
- `description` (optional, nullable)

Project responses may include task count and completion percentage if computed efficiently. Do not issue an N+1 query per project.

Delete request:
```json
{
  "tasks_action": "keep"
}
```

Allowed values:
- `keep`: tasks become independent (`project_id = null`).
- `delete`: associated tasks are permanently deleted.

A missing/invalid value returns `422`. Successful deletion returns `204`.

## 4. Tasks

All routes require authentication.

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/tasks` | Paginated task list |
| POST | `/tasks` | Create task |
| GET | `/tasks/{id}` | Task details |
| PUT | `/tasks/{id}` | Update task |
| PATCH | `/tasks/{id}/status` | Update task status |
| DELETE | `/tasks/{id}` | Permanently delete task |

Create/update fields:
- `title` (required on create, max 200)
- `description` (optional, nullable)
- `project_id` (optional, nullable UUID; must belong to current user)
- `status` (`todo`, `in_progress`, `completed`)
- `priority` (`low`, `medium`, `high`)
- `due_date` (optional, nullable ISO 8601 date-time)

Defaults on create:
- `status = todo`
- `priority = medium`
- `project_id = null`
- `due_date = null`

Status update:
```json
{
  "status": "completed"
}
```

## 5. Task list query parameters

`GET /tasks`

| Parameter | Allowed values / meaning |
|---|---|
| `search` | Partial, case-insensitive title search |
| `status` | `todo`, `in_progress`, `completed` |
| `priority` | `low`, `medium`, `high` |
| `project_id` | UUID; support `null`/independent filter only if documented consistently |
| `overdue` | `true` or `false` |
| `sort` | `due_date`, `priority`, `created_at` |
| `direction` | `asc`, `desc` |
| `page` | Page number, default 1 |
| `per_page` | Default 20, maximum 100 |

Filtering must be combined (e.g. status + priority + search). Default order is newest first. Define null due-date ordering consistently and document it.

Overdue definition: `due_date` is before the current time and status is not `completed`.

## 6. Dashboard

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/dashboard` | Current user's summary |

Return at minimum:
- `total_tasks`
- `completed_tasks`
- `in_progress_tasks`
- `todo_tasks`
- `overdue_tasks`
- `completion_percentage`
- `upcoming_tasks`

`upcoming_tasks` should be a small bounded list (recommended maximum 5), ordered by nearest future due date. All counts and tasks must be scoped to the authenticated user. Completion percentage is zero when there are no tasks.

## 7. HTTP status codes

- `200` successful read/update.
- `201` resource created.
- `204` successful deletion with no body.
- `401` unauthenticated.
- `404` resource missing or outside the user's scope.
- `422` validation error.
- `429` rate limit exceeded.
- `500` generic server error without internal details.

## 8. General API rules

- Never accept `user_id` as a trusted client-controlled field.
- Do not expose password hashes or authentication internals.
- Use ISO 8601 date-time values.
- All private routes must require a valid token.
- All resource queries must be user-scoped.
- Keep field names consistent (snake_case in JSON).
