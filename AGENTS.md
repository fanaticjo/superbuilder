# AI Coding Agent Instructions — superbuilder

## 0. Shared use
This repository is the shared context for autonomous feature development and
bug fixing by the owner and any collaborator. Clone it, run
`sh scripts/fetch-deps.sh`, and every rule below applies unchanged.

## 1. Project context
- Project: superbuilder, a repo-local autonomous spec-writing agent.
- Purpose: research a project, ask material questions, understand any codebase,
  then write requirements, design and tasks from templates, pass review gates,
  and implement with tests.
- Primary users: this repository's owner and any agent they dispatch.

## 2. Source of truth
Read before significant changes: `GLOSSARY.md`,
`.kiro/specs/superbuilder-agent/{requirements,design,tasks}.md`, `templates/`,
`docs/aws-context.md`, `docs/adr/`. Do not contradict these without naming the
conflict.

## 3. Operating rules
- Research before spec: record sources used (URLs or paths).
- Understand codebases through the graph, not grepping: run
  `python3 scripts/graphify_runner.py <repo-root>` and read
  `graphify-out/GRAPH_REPORT.md`; query `graph.json` when it exists.
- Refresh external sources with `sh scripts/fetch-deps.sh`; never hand-copy a
  third-party skill or engine into this repository.
- Ask only questions whose answers change the spec; state the default otherwise.
- Copy templates from `templates/` for every new spec.
- Every design artifact carries a `## Tradeoffs` table with real alternatives.
- Review gates before approval: `grill-with-docs`, `sr-engineer`
  (`agents/sr-engineer.json`), `ponytail`, `asd-ste100`.
- Implementation tasks carry a unit test and, when they cross components, an
  integration test covering the functional use case.
- After implementation, run the `ponytail` and `thermo-nuclear-code-quality-review`
  passes and record their findings.
- Use plain, unambiguous wording (asd-ste100): one reading per sentence.

## 4. Planning and validation
Before a non-trivial change: read the relevant docs, inspect the code, list
affected files and tests. After it: run `pytest`, review the diff, update docs
when behavior changes. A task is complete only when its tests pass and the
spec's acceptance criteria are met.
