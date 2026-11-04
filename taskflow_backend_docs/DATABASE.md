# Database Schema

**Database:** PostgreSQL  
**Primary key strategy:** UUID  
**Soft deletes:** Not used in MVP; deletes are permanent.

## 1. users

| Column | Type | Rules |
|---|---|---|
| id | UUID | Primary key |
| name | VARCHAR(100) | Not null |
| email | VARCHAR(255) | Not null, unique |
| email_verified_at | TIMESTAMP nullable | Optional |
| password | VARCHAR(255) | Not null |
| remember_token | VARCHAR(100) nullable | Laravel-compatible |
| created_at | TIMESTAMP | Not null |
| updated_at | TIMESTAMP | Not null |

Use Laravel's standard password reset token storage required by the configured password broker. Do not create a custom password-reset mechanism.

## 2. projects

| Column | Type | Rules |
|---|---|---|
| id | UUID | Primary key |
| user_id | UUID | Not null, FK → users.id |
| name | VARCHAR(150) | Not null |
| description | TEXT nullable | Optional |
| created_at | TIMESTAMP | Not null |
| updated_at | TIMESTAMP | Not null |

Index `user_id`. User deletion may cascade to projects.

## 3. tasks

| Column | Type | Rules |
|---|---|---|
| id | UUID | Primary key |
| user_id | UUID | Not null, FK → users.id |
| project_id | UUID nullable | FK → projects.id, ON DELETE SET NULL |
| title | VARCHAR(200) | Not null |
| description | TEXT nullable | Optional |
| status | VARCHAR(20) | Not null, default `todo` |
| priority | VARCHAR(20) | Not null, default `medium` |
| due_date | TIMESTAMPTZ nullable | Optional |
| created_at | TIMESTAMP | Not null |
| updated_at | TIMESTAMP | Not null |

Recommended indexes:
- `(user_id, created_at)`
- `(user_id, status)`
- `(user_id, priority)`
- `(user_id, due_date)`
- `(project_id)`

Avoid premature additional indexes. Add more only if measured query plans justify them.

## 4. Enum values

`status`:
- `todo`
- `in_progress`
- `completed`

`priority`:
- `low`
- `medium`
- `high`

Use PHP backed enums in Laravel. Enforce allowed values at the application validation layer and, if straightforward with the selected migration approach, PostgreSQL CHECK constraints. Prefer VARCHAR + CHECK over native PostgreSQL enum types to keep schema changes straightforward.

## 5. Relationships

- User has many Projects.
- User has many Tasks.
- Project belongs to User.
- Project has many Tasks.
- Task belongs to User.
- Task belongs to Project optionally.

The application must validate that `tasks.user_id` and the selected project's `user_id` match. A simple foreign key on `project_id` alone does not guarantee same-owner consistency. Enforce this in backend logic; add a composite database constraint only if it can be implemented cleanly without unnecessary complexity.

## 6. Delete behavior

- Deleting a project through the API is handled by application logic in one transaction.
- For `tasks_action=keep`, update matching tasks to `project_id = NULL`, then delete the project.
- For `tasks_action=delete`, delete matching tasks, then delete the project.
- `ON DELETE SET NULL` is a database safety net, not a replacement for the explicit API behavior.
- User deletion is not exposed in MVP. If account deletion is added later, define its behavior explicitly.

## 7. UUID implementation

Use Laravel's UUID support consistently for model keys and migrations. Ensure route model binding and factories/tests work with UUID values.
