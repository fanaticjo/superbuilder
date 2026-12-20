# ADR 0001 — Everything lives in the superbuilder repository

- **Status**: accepted (user ruling, this session)
- **Context**: superbuilder content could live beside its tooling, in a separate
  templates repo, or as a marketplace power.
- **Decision**: one repository holds specs (`.kiro/specs/`), `templates/`,
  `skills/`, `agents/`, `scripts/`, `docs/`, `tests/` and `AGENTS.md`.
- **Consequences**: a single clone runs the whole pipeline; review and tests are
  co-located with the artifacts they check; no publishing step in the MVP.
