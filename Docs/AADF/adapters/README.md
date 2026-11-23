# Agent adapters

AADF's core files remain tool-independent. An adapter is added only after the target tool's instruction-loading and project-integration behaviour has been verified.

Each adapter must:

1. point the tool to `AADF.md` as the framework entry point;
2. preserve progressive loading and the registry as the component index;
3. avoid duplicating the core methodology; and
4. document any tool-specific limitation or precedence rule.

Planned adapters include Claude, Gemini, and Cursor. They are intentionally not scaffolded yet: each needs a validated native format rather than an empty placeholder.
