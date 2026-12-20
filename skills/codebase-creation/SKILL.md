---
name: codebase-creation
description: Scaffold a new codebase from an approved superbuilder spec's tasks — repo layout, packaging, tests, AGENTS.md and docs skeleton — without building features ahead of the tasks. Use when an approved spec says the target codebase is new.
triggers: create the codebase, scaffold a new project, new codebase from spec
inject_on_trigger: false
---

# Codebase-creation (superbuilder)

1. Read the approved `.kiro/specs/<spec-name>/tasks.md` and the design's
   components table: scaffold exactly what the tasks need, nothing ahead of them.
2. Create, in the target repo root:
   - package layout for the chosen stack (default: Python package + module
     files named after the design's components);
   - `pyproject.toml` (or the stack's manifest) with the test runner configured;
   - `tests/unit/` and `tests/integration/`;
   - `AGENTS.md` operating rules and `GLOSSARY.md` first terms;
   - `docs/adr/` for the first settled decision.
3. Each scaffolded unit gets its unit test in the same change; a runnable entry
   point gets an integration test that exercises the functional use case.
4. Prefer the standard library and already-installed dependencies; name any new
   dependency in the design's tradeoff table before adding it.
5. Commit the scaffold with one message naming the spec and task it serves.
