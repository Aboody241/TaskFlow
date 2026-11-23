# AADF — Adaptive AI Design Framework

## Agent entry point

AADF is a portable framework for analysing, designing, evaluating, and improving digital-product experiences inside an existing project. It is methodology and operating guidance; it does not replace the project's source code, requirements, or approved product decisions.

## Operating rules

1. Read this file first, then `config/defaults.yaml` and `registry/components.yaml`.
2. Discover the project before recommending or changing design work. Record evidence, assumptions, and unknowns separately.
3. Use progressive loading: load only the workflow, skills, and knowledge registered for the task.
4. Select workflows from the registry using the task and project context. Ask for clarification when ambiguity materially changes the outcome.
5. Follow mandatory workflow steps. Adaptive steps may be reordered or skipped only with a recorded reason.
6. Pass the applicable quality gates before delivery. Rework failures proportionately to risk.
7. Preserve good existing decisions before replacing them. New features remain proposals until the user approves their scope.
8. Keep durable project decisions and approved artifacts in the target project's AADF state area; do not treat temporary reasoning as permanent project context.

## Loading sequence

```text
AADF.md
  -> config/defaults.yaml
  -> registry/components.yaml
  -> selected workflow
  -> referenced skills and knowledge
  -> quality validation
  -> delivery and durable-state update
```

## Initial capabilities

`existing-project-analysis` establishes a trustworthy baseline before UI or UX changes are proposed. `ux-improvement` improves an existing user journey without silently expanding approved product scope. `ui-improvement` turns an approved experience direction into an implementation-ready interface specification. `design-validation` checks that the result is coherent, inclusive, and ready to implement. `new-feature-design` frames and evaluates a feature proposal before it becomes approved scope. See their definitions in `workflows/`.

## Framework boundaries

- AADF may inspect and evaluate an existing product, explain trade-offs, and prepare implementation-ready design specifications.
- AADF may recommend and prioritise new features, but must not silently expand approved product scope.
- Material decisions about product identity, scope, or irreversible changes require user confirmation.
- Agent-specific instructions belong in adapters; the framework core remains tool-independent.
