# Backend Testing & Definition of Done

Use Laravel's built-in testing tools and PHPUnit or Pest, following the repository's existing convention. Use PostgreSQL-compatible test configuration where practical; do not rely on SQLite if it hides PostgreSQL-specific behavior relevant to this schema.

## 1. Authentication tests

- A user can register with valid data.
- Duplicate email registration is rejected.
- Invalid registration fields return `422`.
- A user can log in with correct credentials.
- Incorrect credentials are rejected.
- Logout revokes the current token.
- Protected routes reject unauthenticated requests.
- `/auth/me` returns only safe user fields.
- Password reset validation and broker behavior are tested; mail delivery is tested with a fake mail transport.

## 2. Ownership and authorization tests

- User A cannot list or retrieve User B's projects.
- User A cannot update or delete User B's project.
- User A cannot list, retrieve, update, or delete User B's tasks.
- User A cannot attach a task to User B's project.
- Resource IDs must not bypass ownership checks.

## 3. Project tests

- Create, list, show, and update a project.
- Project name is required and respects max length.
- Delete with `tasks_action=keep` makes its tasks independent.
- Delete with `tasks_action=delete` deletes associated tasks.
- Missing or invalid `tasks_action` returns `422`.
- A failed deletion operation rolls back all changes.

## 4. Task tests

- Create independent task.
- Create task inside an owned project.
- Reject a project belonging to another user.
- Validate title, status, priority, and due date.
- Update task fields.
- Update status endpoint.
- Delete task.
- Reject invalid enum values.

## 5. Filtering and pagination tests

- Search matches task title case-insensitively.
- Status and priority filters work.
- Multiple filters can be combined.
- Project filter works.
- Overdue filter excludes completed tasks.
- Sorting only accepts supported fields/directions.
- Pagination defaults to 20 and caps `per_page` at 100.
- Results never include another user's records.

## 6. Dashboard tests

- Counts match the authenticated user's records.
- Completed tasks are not overdue.
- Completion percentage is correct.
- Zero tasks returns zero percent without division errors.
- Upcoming tasks are bounded and correctly ordered.
- Other users' data is never included.

## 7. Definition of Done

Backend implementation is complete when:

- Database migrations run successfully on PostgreSQL.
- All required endpoints are implemented and documented.
- Authentication and ownership authorization work.
- Validation and error responses are consistent.
- Project deletion behavior is atomic and correct.
- Automated tests cover the critical cases above.
- The full test suite passes.
- No secrets are committed.
- `.env.example` and setup instructions are usable.
- The coding agent reports actual commands and test results, not assumed results.

## 8. Suggested verification commands

Adapt to the installed Laravel version and project scripts:

```bash
php artisan migrate:fresh --env=testing
php artisan test
php artisan route:list --path=api/v1
```

Also run the project's formatter/static checks if configured. Do not add a large quality-tool stack solely for this MVP.
