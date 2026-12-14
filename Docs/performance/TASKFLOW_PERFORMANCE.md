# TaskFlow: Performance Optimization Spec (Flutter + Laravel)

## Context

TaskFlow is a Flutter task app with a Laravel backend that currently runs only on the local development machine. No specific performance problem has been reported. The goal is to find real bottlenecks, fix them, and prove each fix with numbers.

## Rules for the coding agent

- Inspect both codebases first. If the Laravel project is not accessible, say so and do the Flutter part only.
- **Measure before changing anything.** Every fix needs evidence: a measurement, or a concrete defect visible in the code. The checklists below are things to check, not assumed problems.
- Do not change behavior, UI design, or validation.
- Ask before changing an API contract (including adding pagination), adding a database migration, doing a large refactor, or upgrading Flutter, PHP, Laravel, or major packages.
- Follow the existing architecture and state management. Do not replace them.
- One logical fix at a time. After each, run `flutter analyze` and `flutter test` for app changes, and `php artisan test` for backend changes.
- Never run destructive database commands (`migrate:fresh`, `migrate:refresh`, `db:wipe`) on existing data. Use a separate local database for seeding and tests, and confirm which database the tests use before running them.
- Never report a number you did not measure. Mark it "not measured" and give the steps to measure it.

## Phase 0: Baseline

Stop after this phase and report.

### Setup

- Measure the app in profile mode on a physical device: `flutter run --profile`. Debug mode numbers are not valid, and the iOS Simulator does not support profile mode.
- A physical device cannot reach the computer through `localhost`. Use the computer's LAN address, with the server bound so the device can reach it (for example `php artisan serve --host=0.0.0.0`), on a trusted network only. Keep any cleartext HTTP exception limited to development builds.
- `php artisan serve` is a development server. Its timings and concurrency do not represent production. Use them only for before/after comparison, in the same environment.
- Prepare test data in the separate database: about 20 task groups and 500 tasks for one user.

### What to record

Run each scenario 3 times and report the median.

| Scenario | Metrics |
| --- | --- |
| Cold start (`flutter run --profile --trace-startup`) | Time to first frame |
| Home load | Time to content, request count, response time and size per request |
| Project Tasks: load and fast scroll | UI and raster frame times, janky frames |
| Search and filters | Frame times, requests per typed query |
| Complete and delete a task | Time until the UI updates, requests triggered |
| Home ↔ Profile, 20 times | Rebuilds, repeated requests, memory |
| Open and close Project Tasks, 20 times | Memory after garbage collection, retained objects |
| Release size (`--analyze-size`) | Total size and largest contributors |
| Each API endpoint | Response time, query count, query time, payload size |

Use Flutter DevTools (Performance, CPU Profiler, Memory, Network). For Laravel, use query logging, Telescope, or Debugbar in the local environment only. Take final response timings with these tools disabled.

**Report:** a baseline table and findings ranked by user impact, effort, and risk. Propose which to fix.

## Phase 1: Flutter rendering and state

- Rebuild scope: look for state changes that rebuild a whole screen. With BLoC, use `BlocSelector`, `buildWhen`, or `context.select` where measurements justify it.
- Check state equality so identical states do not trigger rebuilds. Do not mutate lists held in state.
- Move filtering, sorting, parsing, and object creation with real cost out of `build()`.
- Long lists use `ListView.builder` or slivers. Check for `shrinkWrap: true` and lists nested in a `SingleChildScrollView`.
- Use stable keys for task items.
- Add `const` where possible.
- Check expensive painting: large blurred shadows, `Opacity` and clipping in animations, `saveLayer`, `IntrinsicHeight`.
- In animations, pass static subtrees through the `child` argument. `CustomPainter.shouldRepaint` must return true only when its inputs change.
- Use `RepaintBoundary` only where profiling shows a benefit.
- If `TASKFLOW_ANIMATIONS.md` has been implemented, profile those animations too, especially confetti, staggered lists, and container transitions.

## Phase 2: Startup, memory, and assets

- Keep `main()` light. Defer work that the first screen does not need.
- Do not block the first frame on a network request.
- Size images to their display size (`cacheWidth` / `cacheHeight`), especially onboarding illustrations and the logo. Compress oversized assets without visible quality loss.
- Remove unused assets, fonts, and packages only after confirming they are unused.
- Dispose controllers, focus nodes, stream subscriptions, and timers. Close BLoCs and Cubits that the widget creates itself.
- Move large JSON parsing off the main isolate only if profiling shows it causes jank.

## Phase 3: Networking and data

- Find duplicate or repeated requests on rebuild, tab switch, and back navigation.
- Create futures and trigger loads outside `build()`.
- Reuse one HTTP client instance, with sensible timeouts.
- If search calls the server, debounce it (about 300ms) and make sure an old response cannot replace a newer one. With BLoC, use a restartable event transformer.
- Run independent requests in parallel.
- Retry only safe requests, with a limit and backoff. Never blindly retry task creation.
- Show cached data while refreshing only where stale data is acceptable. Clear all user caches on logout.
- Optimistic updates for completing and deleting tasks change failure behavior: propose them first, including rollback.

## Phase 4: Laravel backend

- **N+1 queries:** check every list endpoint and API Resource. Use eager loading. For task group totals and completion percentages, consider `withCount` instead of loading all tasks.
- Enable `Model::preventLazyLoading(! app()->isProduction())` to expose lazy loading. Fix the violations it reveals.
- Filter, sort, count, and aggregate in the database, not in PHP collections.
- Select only needed columns, keeping the keys that relationships require. Return only fields the app uses, without breaking the contract.
- **Indexes:** inspect the real queries with `EXPLAIN` on the project's database engine. Check columns used to filter and sort tasks, such as owner, task group, status, priority, due date, and created date. Add only indexes that a query needs, through new migrations, after approval.
- **Pagination:** if task lists are unbounded, propose it with the matching Flutter changes. Search, filters, sorting, and counts must still cover the full data set.
- Move slow work such as email and notifications to queues, if it exists and a queue worker is available.
- Cache only measured expensive reads. Keys must be scoped per user, with invalidation on every related write.
- Check middleware and authorization for repeated queries. Do not remove security checks for speed.

### Production readiness (document only)

List these for a future deployment: `APP_DEBUG=false`, `php artisan optimize`, Composer's optimized autoloader, OPcache, a production web server, and HTTPS. Do not apply them to the development setup. With cached config, `env()` calls outside config files return null, so report any such calls.

## Performance targets

These are goals to compare against, not pass/fail guarantees.

| Metric | Target |
| --- | --- |
| Frame time, UI and raster each | Under 16.7ms at 60Hz, under 8.3ms at 120Hz |
| Janky frames while scrolling | Under 1% |
| Queries per list endpoint | Constant as the number of rows grows |
| Local API response, p95 | Under 300ms, measured over at least 30 requests |
| Duplicate requests per user action | None |
| Memory after repeated navigation | No steady growth |

State the display refresh rate used. On iPhones with 120Hz displays, check whether the app is enabled for high refresh rates before choosing the frame budget.

## Final report

| Fix | Evidence | Before | After | Files changed |
| --- | --- | --- | --- | --- |

Also list skipped items with reasons, changes awaiting approval, anything not measured, and remaining risks. Revert any optimization that shows no measurable benefit and fixes no concrete defect.
