# TaskFlow

A project and task manager: a Flutter app backed by a Laravel REST API.

## Features

- Register, log in and log out with token authentication (Laravel Sanctum)
- Create and manage projects and tasks, with status and priority
- Dashboard with in-progress work
- Each user can only access their own data, enforced in the API and by a database trigger
- Rate-limited authentication endpoints
- Onboarding, dark mode and reduced-motion support

## Stack

| Part | Tools |
|---|---|
| `mobile/` | Flutter, flutter_bloc, Dio, go_router, flutter_secure_storage |
| `backend/` | Laravel 13 (PHP 8.3+), Sanctum, PostgreSQL |

## Getting started

### API

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
createdb taskflow
php artisan migrate
php artisan serve
```

Set `DB_USERNAME` and `DB_PASSWORD` in `.env` to match your PostgreSQL install.

### App

```bash
cd mobile
flutter pub get
flutter run
```

By default the app calls `localhost:8000` (`10.0.2.2:8000` on the Android emulator). To point it elsewhere:

```bash
flutter run --dart-define=API_BASE_URL=https://your-host/api/v1
```

## API overview

All routes are under `/api/v1`.

| Resource | Routes |
|---|---|
| Auth | `auth/register`, `auth/login`, `auth/logout`, `auth/me`, `auth/change-password`, `auth/forgot-password`, `auth/reset-password` |
| Projects | `projects` (CRUD) |
| Tasks | `tasks` (CRUD), `tasks/{id}/status` |
| Dashboard | `dashboard` |

## Tests

```bash
cd mobile && flutter test
```

```bash
cd backend && php artisan test --testsuite=Feature
```

147 Flutter tests and 55 API tests. The API tests need a PostgreSQL database named `taskflow_testing`; set your username in `phpunit.xml`.
