# Coding Agent Guide

## Your assignment

Implement the TaskFlow backend described in this documentation. The user will build the Flutter mobile application separately. Your job is backend implementation only.

Do not merely produce a plan: implement the backend, migrations, API, validation, authorization, tests, and concise setup documentation in the repository.

## Approved technology

- Laravel + PostgreSQL.
- Laravel Sanctum personal access tokens.
- UUID primary keys for `users`, `projects`, and `tasks`.
- REST + JSON under `/api/v1`.

Use Laravel's standard structure. A small modular organization is sufficient; do not create an elaborate architecture.

## Implementation order

1. Inspect the existing repository and runtime before changing anything.
2. If the repository is empty, create a Laravel application compatible with the installed PHP and Composer versions. Do not overwrite existing work.
3. Configure PostgreSQL through environment variables; never commit credentials.
4. Implement UUID models and migrations.
5. Implement Sanctum authentication.
6. Implement project and task CRUD, filtering, sorting, pagination, and dashboard.
7. Implement project deletion transactionally.
8. Add feature tests, run migrations and tests, and fix failures.
9. Add concise `.env.example` guidance and API usage documentation.
10. Report exactly what was implemented, commands run, test results, and any remaining limitations.

## Required engineering behavior

- Validate all client input on the server.
- Derive the authenticated user from the Sanctum token; never accept `user_id` from client input as ownership authority.
- Scope every project/task read, update, and delete to the authenticated user.
- A task's project, when supplied, must belong to the same authenticated user.
- Use database transactions for multi-record operations.
- Use explicit API Resources or an equally consistent response strategy.
- Return appropriate HTTP status codes.
- Do not expose password hashes, tokens, stack traces, SQL details, or secrets in API responses/logs.
- Keep controllers thin. Use Form Requests for validation and a small service/action class only where it materially helps, especially project deletion.
- Do not add dependencies unless necessary; explain any added dependency.
- Do not claim security or tests pass unless they were actually verified.

## Important decisions

- No soft deletes in MVP. Deletions are permanent.
- Project deletion requires `tasks_action` equal to `keep` or `delete`.
- `keep`: set the project's tasks `project_id` to null, then delete the project.
- `delete`: delete the project's tasks, then delete the project.
- Both choices must execute inside one database transaction.
- Do not use database `ON DELETE CASCADE` from projects to tasks because it would break the `keep` option. Use `ON DELETE SET NULL` as a safety net, while explicitly deleting tasks for the `delete` option.
- User deletion is not an MVP API feature. Configure foreign-key behavior sensibly, but do not add account deletion endpoints unless asked.

## Out of scope

Do not implement:
- Admin dashboard or admin roles.
- Team/shared projects.
- Notifications, email verification workflows beyond what is needed by password reset, social login.
- Realtime/WebSockets.
- Offline synchronization logic (the mobile app may cache data locally).
- Attachments, comments, recurring tasks, calendar integration, AI features.
- Soft deletes, audit log systems, event sourcing, microservices, queues, or elaborate caching.

## Assumptions to preserve unless blocked

- Registration fields: `name`, `email`, `password`, `password_confirmation`.
- Login fields: `email`, `password`.
- Password reset follows Laravel's standard broker flow. If outbound email is not configured, document the required mail environment configuration; do not fake successful delivery.
- Task statuses: `todo`, `in_progress`, `completed`.
- Task priorities: `low`, `medium`, `high`.
- Dates are stored consistently and returned as ISO 8601 timestamps. Treat client-provided due dates as timezone-aware; document the chosen parsing convention.
- Pagination defaults to 20 records, maximum 100 per page.
- Search is a case-insensitive partial match on task title.
- Default task ordering is newest first unless the client supplies a supported sort option.

If an assumption requires a material product decision or prevents correct implementation, ask one concise question. Otherwise proceed and document it.

## Completion report

At the end, provide:
- Runtime/framework versions.
- Files and features created.
- Database setup/migration commands.
- Test command and actual result.
- Example local run command.
- Any required environment variables/services.
- Known limitations or decisions requiring user input.
