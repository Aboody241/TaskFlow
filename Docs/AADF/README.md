# AADF

**Adaptive AI Design Framework** is a portable, tool-independent set of instructions, workflows, skills, and quality standards for AI-assisted product design work.

It can be integrated selectively into an existing web, mobile, desktop, or dashboard project. An AI agent reads the framework, understands the target project, selects the relevant workflow, and produces validated design outputs.

## Status

This is version `0.1.0`: a small working foundation rather than a complete library. It currently includes the framework entry point, Existing Project Analysis, UX Improvement, UI Improvement, Design Validation, and New Feature Design workflows.

## Start here

1. An agent reads [AADF.md](AADF.md).
2. It loads [the component registry](registry/components.yaml).
3. For an existing product, it runs `existing-project-analysis`.
4. It runs `ux-improvement` when an evidence-based UX improvement is required.
5. It runs `ui-improvement` to turn approved UX direction into an interface specification.
6. It runs `design-validation` before implementation or approval.

Use `new-feature-design` when a feature is only an idea or request. It produces a decision-ready proposal first; implementation design begins only after the feature scope is approved.

## Repository layout

| Location | Purpose |
| --- | --- |
| `core/` | Framework principles, operating model, and quality rules. |
| `context/` | Schemas for structured project context. |
| `workflows/` | End-to-end, outcome-oriented processes. |
| `skills/` | Reusable specialist capabilities used by workflows. |
| `knowledge/` | Reusable principles and references. |
| `registry/` | The discoverable inventory of components. |
| `config/` | Defaults and precedence rules. |
| `templates/` | Integration material for target projects. |
| `adapters/` | Tool-specific compatibility guidance, added when validated. |

## Integration model

AADF stays independently maintained. A target project adopts only the workflows and skills it needs, together with a small project-state area such as `.aadf/`. The template at `templates/project-integration/` shows the initial configuration shape.

## Core principles

- Understand before changing.
- Preserve before replacing.
- Separate confirmed facts from observations, inferences, assumptions, and unknowns.
- Load progressively to keep work focused.
- Make quality checks proportional to risk.
- Keep the core universal; adapt delivery instructions per AI tool only when necessary.
