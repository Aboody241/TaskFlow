# TaskFlow Backend

TaskFlow is a personal task and project management backend built with Laravel and PostgreSQL, exposing a versioned REST API (`/api/v1`) secured by Laravel Sanctum personal access tokens for mobile client integration (Flutter).

---

## 1. Requirements

- **PHP**: `^8.3` (tested on PHP 8.5) with `pdo_pgsql` and `pgsql` extensions
- **Composer**: `^2.x`
- **PostgreSQL**: `^16.x`

---

## 2. Setup and Installation

### 2.1 Clone and Install Dependencies

```bash
composer install
```

### 2.2 Environment Configuration

Copy the `.env.example` file to `.env`:

```bash
cp .env.example .env
php artisan key:generate
```

Configure PostgreSQL credentials in `.env`:

```env
DB_CONNECTION=pgsql
DB_HOST=127.0.0.1
DB_PORT=5432
DB_DATABASE=taskflow
DB_USERNAME=your_postgres_username
DB_PASSWORD=your_postgres_password
```

Create the application and testing databases:

```bash
createdb taskflow
createdb taskflow_testing
```

### 2.3 Run Migrations

```bash
php artisan migrate
```

For the testing environment:

```bash
php artisan migrate:fresh --env=testing
```

### 2.4 Start the Local Server

```bash
php artisan serve
```

The API will be accessible at: `http://127.0.0.1:8000/api/v1`

---

## 3. Running the Test Suite

Run the full automated test suite against PostgreSQL:

```bash
php artisan test
# or
./vendor/bin/phpunit --testdox
```

Code formatting check:

```bash
./vendor/bin/pint --test
```

---

## 4. API Endpoints Overview

All endpoints are versioned under `/api/v1`. Private endpoints require `Authorization: Bearer <token>`.

### Authentication

| Method | Endpoint | Auth | Purpose |
|---|---|---|---|
| POST | `/api/v1/auth/register` | No | Register new user and return token |
| POST | `/api/v1/auth/login` | No | Authenticate user and return token |
| POST | `/api/v1/auth/logout` | Yes | Revoke active token |
| GET | `/api/v1/auth/me` | Yes | Get authenticated user profile |
| POST | `/api/v1/auth/forgot-password` | No | Request password reset link |
| POST | `/api/v1/auth/reset-password` | No | Reset password with token |

### Projects

| Method | Endpoint | Auth | Purpose |
|---|---|---|---|
| GET | `/api/v1/projects` | Yes | List paginated user projects (with task counts) |
| POST | `/api/v1/projects` | Yes | Create a new project |
| GET | `/api/v1/projects/{id}` | Yes | Show project details |
| PUT | `/api/v1/projects/{id}` | Yes | Update project name and description |
| DELETE | `/api/v1/projects/{id}` | Yes | Delete project atomically (`tasks_action: keep \| delete`) |

#### Project Deletion Payload
```json
{
  "tasks_action": "keep" // or "delete"
}
```
- `keep`: sets `project_id = null` for all tasks in the project within a transaction, then deletes the project.
- `delete`: permanently deletes all project tasks within a transaction, then deletes the project.

### Tasks

| Method | Endpoint | Auth | Purpose |
|---|---|---|---|
| GET | `/api/v1/tasks` | Yes | List paginated user tasks with filters & sorting |
| POST | `/api/v1/tasks` | Yes | Create a new task (independent or in project) |
| GET | `/api/v1/tasks/{id}` | Yes | Show task details |
| PUT | `/api/v1/tasks/{id}` | Yes | Update task fields |
| PATCH | `/api/v1/tasks/{id}/status` | Yes | Update task status (`todo`, `in_progress`, `completed`) |
| DELETE | `/api/v1/tasks/{id}` | Yes | Delete task permanently |

#### Task Query Parameters (`GET /api/v1/tasks`)
- `search`: Case-insensitive partial title match (`ILIKE`)
- `status`: Filter by `todo`, `in_progress`, `completed`
- `priority`: Filter by `low`, `medium`, `high`
- `project_id`: UUID of project, or `null` / `independent` for unassigned tasks
- `overdue`: `true` or `false` (overdue = past due date and not completed)
- `sort`: `due_date`, `priority`, `created_at` (default `created_at`)
- `direction`: `asc`, `desc` (default `desc`)
- `page`: Page number (default 1)
- `per_page`: Records per page (default 20, max 100)

### Dashboard

| Method | Endpoint | Auth | Purpose |
|---|---|---|---|
| GET | `/api/v1/dashboard` | Yes | Get task counts, completion percentage, and upcoming tasks |

Returns:
```json
{
  "success": true,
  "message": "Dashboard data retrieved successfully",
  "data": {
    "total_tasks": 10,
    "completed_tasks": 4,
    "in_progress_tasks": 3,
    "todo_tasks": 3,
    "overdue_tasks": 1,
    "completion_percentage": 40.0,
    "upcoming_tasks": [...]
  }
}
```

---

## 5. Security & Authorization

- **Client Input Isolation**: Client-supplied `user_id` is never trusted. All records are scoped to `Auth::user()`.
- **Cross-User Protection**: Attempts to access or mutate projects/tasks belonging to other users return `404 Not Found`.
- **Database Safety Net**: Foreign keys enforce referential integrity (`ON DELETE SET NULL` on `tasks.project_id`).
- **PostgreSQL Constraints**: Schema enforces `status` and `priority` enum values via PostgreSQL CHECK constraints.
