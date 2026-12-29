---
name: codebase-creation
description: Scaffold a new codebase from an approved superbuilder spec's tasks — repo layout, packaging, tests, AGENTS.md and docs skeleton — without building features ahead of the tasks. Use when an approved spec says the target codebase is new.
triggers: create the codebase, scaffold a new project, new codebase from spec
inject_on_trigger: false
---

# Codebase-creation (superbuilder)

1. Confirm the repository name. When no codebase exists, ask after spec
   approval and before scaffolding:
   - If the product name is final, propose `<product-name>` as the repository
     name and ask the user to confirm it.
   - If the product name is not final, ask what the repository should be
     called. Do not invent a name.
   - Record the chosen name in `tasks.md` and the design. Use it for the local
     directory and the remote repository.
2. Read the approved `.kiro/specs/<spec-name>/tasks.md` and the design's
   components table: scaffold exactly what the tasks need, nothing ahead of them.
3. Create, in the target repo root:
   - package layout for the chosen stack (default: Python package + module
     files named after the design's components);
   - `pyproject.toml` (or the stack's manifest) with the test runner configured;
   - `tests/unit/` and `tests/integration/`;
   - static analysis wired into the build so it fails on violations: Checkstyle
     and SpotBugs for Java, ESLint for TypeScript, with the rules in
     `docs/static-analysis.md` of the superbuilder repo;
   - `AGENTS.md` operating rules and `GLOSSARY.md` first terms;
   - `docs/adr/` for the first settled decision.
4. Each scaffolded unit gets its unit test in the same change; a runnable entry
   point gets an integration test that exercises the functional use case.
5. Prefer the standard library and already-installed dependencies; name any new
   dependency in the design's tradeoff table before adding it.
6. Commit the scaffold with one message naming the spec and task it serves.
