# Glossary — superbuilder

- **spec artifact**: one of `requirements.md`, `design.md`, `tasks.md` under
  `.kiro/specs/<spec-name>/`; the contract between pipeline stages.
- **tradeoff entry**: one row of a design's `## Tradeoffs` table: choice,
  alternatives considered, reason it wins here.
- **research pass**: fact-finding before spec writing; sources are recorded in
  the spec session, not left implicit.
- **follow-up question**: a question asked only when its answer materially
  changes the spec; otherwise a recorded default is used.
- **graphify**: the Graphify-Labs/graphify engine, installed as the `graphify`
  console script by `scripts/fetch-deps.sh` (source clone in `.deps/graphify`)
  and driven by `scripts/graphify_runner.py`; it turns a codebase into a
  queryable graph (`graphify-out/graph.json`) with tree-sitter parsing and
  EXTRACTED/INFERRED edge tags.
- **fetch-deps**: `scripts/fetch-deps.sh`, the single maintenance path for
  external sources: clone once into gitignored `.deps/`, refresh with
  `git pull --ff-only`, sync used skills into the crew skills store.
- **review gate**: a lens the spec passes before approval: `grill-with-docs`,
  `sr-engineer`, `ponytail`, `asd-ste100`.
- **codebase-creation**: scaffolding a new codebase from approved tasks using
  `skills/codebase-creation/SKILL.md`.
- **sr-engineer**: the senior-engineer reviewer defined in
  `agents/sr-engineer.json`.
- **AWS context**: `docs/aws-context.md`, the Agent Toolkit for AWS MCP servers
  and skills plus AWS prescriptive-guidance links.
