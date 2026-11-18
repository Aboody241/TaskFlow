# TaskFlow GitHub Workflow

## Purpose

This document defines how TaskFlow changes are planned, implemented, reviewed, tested, and merged. Follow it for all mobile, backend, documentation, and configuration work.

## Repository structure

Keep the project as a monorepo:

```text
taskflow/
├── mobile/                         # Flutter Android/iOS client
├── backend/                        # Laravel REST API
├── Docs/                           # Product and project documentation
├── .github/
│   ├── workflows/                  # CI workflows
│   ├── ISSUE_TEMPLATE/             # Issue forms/templates
│   └── pull_request_template.md
├── Architecture.md
├── Conventions.md
├── ROADMAP.md
├── security.md
├── testing.md
├── skills.json
└── GitHubWorkflow.md
```

Do not split `mobile/` and `backend/` into separate repositories unless they later require independent teams, permissions, or release cycles.

## Branch strategy

`main` is the only long-lived development branch. Do not create a `develop` branch unless the team and release process materially require it.

Create a short-lived branch from the latest `main` for every Issue:

```text
feature/mobile-auth
feature/mobile-projects
feature/mobile-tasks
feature/mobile-dashboard
fix/token-expiration
fix/task-pagination
chore/flutter-ci
docs/update-roadmap
```

Branch rules:

- Use lowercase names with hyphens.
- Keep one logical task per branch.
- Never push directly to `main`.
- Never force-push `main`.
- Update a feature branch from `main` before merging when required checks are stale.
- Delete merged branches.

## Issue workflow

Every meaningful change starts as an Issue or is linked to an existing Issue.

Break the Roadmap into small Issues that can usually be completed in one or two days. Use these labels where applicable:

```text
area:mobile
area:backend
area:docs
type:feature
type:bug
type:chore
priority:high
priority:medium
priority:low
```

Use this Project flow:

```text
Backlog → Ready → In Progress → Review → Done
```

An Issue should state:

- the problem or desired outcome;
- scope and non-goals;
- acceptance criteria;
- related PRD or API contract sections;
- testing expectations.

## Implementation workflow

For every Issue:

1. Read the relevant PRD, API contract, architecture guidance, and existing code.
2. Confirm the exact acceptance criteria and affected directories.
3. Create a branch from the latest `main`.
4. Implement the smallest complete change that satisfies the Issue.
5. Add or update tests for the changed behavior.
6. Run the local quality checks before opening a PR.
7. Open a focused PR and link the Issue.

The backend API contract at `backend/taskflow_backend_docs/API_CONTRACT.md` is authoritative. Do not invent endpoints, request fields, response shapes, query parameters, permissions, or status codes to make a client implementation convenient.

## Commit convention

Use short, imperative Conventional Commit-style messages:

```text
feat(mobile): add authentication flow
fix(tasks): handle expired token response
test(auth): cover session restoration
chore(ci): add Flutter checks
docs(workflow): document GitHub process
```

Keep commits focused. Avoid mixing formatting-only changes with feature logic unless the formatting is required by the feature.

## Pull Request rules

Every PR must:

- target `main`;
- represent one logical change;
- link an Issue, for example `Closes #123`;
- explain what changed and why;
- list tests and checks that were run;
- mention risks, migrations, contract changes, or follow-up work;
- include screenshots or recordings for meaningful UI changes.

Use this PR structure:

```markdown
## What changed?

## Why?

## Related Issue

Closes #123

## Testing

- [ ] Formatting
- [ ] Static analysis
- [ ] Unit tests
- [ ] Widget tests
- [ ] Integration tests

## Screenshots

## Notes / Risks
```

Keep PRs small. Do not combine authentication, projects, tasks, and dashboard work in one PR.

## Merge policy

Protect `main` with these rules:

- require a Pull Request before merging;
- require all configured CI status checks to pass;
- require conversation resolution;
- require at least one approval when another reviewer is available;
- prevent force pushes and branch deletion;
- use Squash Merge for focused history.

For solo work, an approval may be optional, but a passing CI check and Pull Request are still required.

## Required CI

Store workflows under `.github/workflows/`:

```text
.github/workflows/mobile-ci.yml
.github/workflows/backend-ci.yml
.github/workflows/docs-check.yml
```

### Mobile CI

Run for changes under `mobile/` and on Pull Requests targeting `main`:

```text
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Run integration tests in a suitable controlled environment before release candidates.

### Backend CI

Run for changes under `backend/` and on Pull Requests targeting `main`:

```text
composer validate
php artisan test
```

Use the repository's configured PHP, Laravel, and database versions. Do not silently change backend behavior to make CI pass.

### Documentation CI

Run for documentation or configuration changes and verify:

- Markdown files are valid and internally consistent.
- `skills.json` is valid JSON.
- referenced paths exist where practical.
- examples do not contradict the API contract.

Use path filters so mobile checks do not run unnecessarily for backend-only changes, while still running relevant checks on shared configuration changes.

## Security rules

- Never commit API keys, production secrets, passwords, bearer tokens, or private certificates.
- Use GitHub Secrets and Environments for deployment configuration.
- Keep GitHub Actions permissions as narrow as possible.
- Use the normal `pull_request` event for untrusted Pull Requests.
- Do not use `pull_request_target` to execute untrusted Pull Request code with target-repository privileges.
- Review third-party Actions before enabling them and pin versions where the repository policy requires it.

## Release workflow

1. Complete the relevant Roadmap phase and its exit criteria.
2. Open a release-readiness Issue.
3. Run the full mobile and backend quality gates.
4. Verify production configuration without committing secrets.
5. Merge the release PR into `main`.
6. Create a version tag and GitHub Release using the project's chosen versioning scheme.
7. Record known limitations, rollback steps, and any follow-up Issues.

## Model operating rules

When an AI model works in this repository, it must:

- inspect the relevant files before editing;
- follow `ROADMAP.md`, `Architecture.md`, `Conventions.md`, `security.md`, and `testing.md`;
- keep changes limited to the requested Issue;
- preserve unrelated user changes;
- avoid destructive Git operations;
- add regression tests for reproducible bugs;
- report modified files and verification results honestly;
- stop and identify the conflict when the PRD and backend contract disagree.
