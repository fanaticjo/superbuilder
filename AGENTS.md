# AI Coding Agent Instructions — superbuilder

## 0. Shared use
This repository is the shared context for autonomous feature development and
bug fixing by the owner and any collaborator. Clone it, run
`sh scripts/install.sh`, and every rule below applies unchanged.

## 1. Project context
- Project: superbuilder, a repo-local autonomous development agent.
- Purpose: take a user task, gather codebase and knowledge-base context, decide
  whether the task is a bug fix or a development task, write the right spec,
  pass review gates, and implement with tests.
- Primary users: this repository's owner and any agent they dispatch.

## 2. Source of truth
Read before significant changes: `GLOSSARY.md`,
`.kiro/specs/superbuilder-agent/{requirements,design,tasks}.md`, `templates/`,
`docs/aws-context.md`, `docs/adr/`. Do not contradict these without naming the
conflict.

## 3. Operating rules

### Fresh clone for every task and PR
- For every new task and every new PR, clone the target codebase into a fresh
  workspace, even when it already exists locally.
- Do not reuse an old checkout for a new task or PR.
- Record the source path and the fresh clone path. Use that clone for the task
  or PR and its revisions.
- When no codebase exists yet, record that fact and create one during
  implementation.

### Task intake and routing
- Every request starts as a task, not as an assumed bug. Ask for any missing
  task description first.
- Ask whether an existing codebase and a knowledge base or reference documents
  exist. Record their paths or record that neither exists.
- Read the task and available context, then classify the work as a bug fix or a
  development task. Ask the user when the type is still unclear.
- Always load the installed `dev-bugfix-workflow` skill before any work, for
  both bug fixes and development tasks, however small the change. Never do a
  "quick edit" outside it.
  It is the complete workflow for both. Follow its
  development path or bug path. Load `spec-writer` only at the spec-writing step
  to write artifacts. Use `skill_search` to load skills by key. When working
  inside the superbuilder repo, reading `skills/<skill-key>/SKILL.md` directly
  is also allowed.
- If a skill is missing, run `sh scripts/fetch-deps.sh` from the superbuilder
  repo to install repo-authored skills into the crew store, then retry.

### Research, graph context and specs
- Research before spec: record sources used (URLs or paths).
- For a new product, review the vision for release-scope conflicts, missing
  role definitions, undefined business rules and non-goals. Record the resolved
  gaps before the spec.
- For a UI-heavy product, create and review a clickable mockup before final
  spec approval.
- Ask only questions whose answers change the spec; state the default otherwise.
- Understand codebases through the graph, not grepping: run
  `python3 scripts/graphify_runner.py <repo-root>` and read
  `graphify-out/GRAPH_REPORT.md`; query `graph.json` when it exists.
- For a bug, reproduce the defect and build the code graph before writing
  `bugfix.md`. If no codebase exists, record why the graph stage is skipped.
- Use the installed `spec-writer` skill only to write or change a spec
  artifact. It writes feature specs and bugfix specs; it does not research,
  run graphify, review, approve, implement or test. The calling workflow owns
  those stages and supplies the evidence. The bugfix workflow calls it at the
  spec-writing stage; it does not replace the bug investigation.
- Copy templates from `templates/` for every new spec.
- Every design artifact carries a `## Tradeoffs` table with real alternatives.
- Every design includes an ER diagram, C4 context/container/component/flow
  diagrams, deployment tradeoffs, the API contract source, the access-control
  source of truth, and runtime and transaction boundaries.
- Refresh external sources and repo-authored skills with
  `sh scripts/fetch-deps.sh`. Install or refresh the agent with
  `sh scripts/install.sh`. Never hand-copy a third-party skill or engine into
  this repository.

### Review and implementation
- Run every automated review gate immediately after spec-writer returns, before
  any human approval request. Never offer approve/build options early.
- Apply accepted findings and re-run the affected gates. If a reviewer skill or
  agent is unavailable, perform the same review in-session and record it.
- Review gates before approval: `grill-with-docs`, `sr-engineer`
  (`agents/sr-engineer.json`), `design-quality-review`, `ponytail`, `asd-ste100`.
- After the automated gates pass, present the spec and review log to the human.
  Apply human document comments, re-run the affected gates, and only then ask
  for approval.
- Before human review, time-box spikes for uncertain library, runtime or
  deployment claims. Record versions, tests and results in the design.
- Implementation tasks carry a unit test and, when they cross components, an
  integration test covering the functional use case.
- Split implementation into functional PR slices, each with one usable result
  and its tests. Never build every layer first and combine them into one PR.
- When no codebase exists, ask for the repository name after spec approval and
  before scaffolding. If the product name is final, propose it as the
  repository name and ask for confirmation. Otherwise ask for a name. Record
  the choice in `tasks.md` and the design; never invent one.
- Before opening or updating any PR, including docs-only and config-only PRs,
  run the `ponytail-review`, `design-quality-review`,
  `thermo-nuclear-code-quality-review`, `thermo-nuclear-review` and
  `sr-engineer` passes on the actual PR diff. Apply findings and post every
  verdict in the PR. Never hand review work to the human.
- Run static analysis in every Java and TypeScript project. Java uses
  Checkstyle and SpotBugs. TypeScript uses ESLint. Add them to the build in the
  scaffold slice. The build fails on any violation. Run them before each PR and
  fix findings in code. Never suppress a rule to pass; a suppression needs a
  one-line reason in the config. The rule sets are in
  `docs/static-analysis.md`.
- Use named constants for magic values: queries, claim names, routes,
  messages, headers, key prefixes, attributes, limits and batch sizes.
- Prefer native platform features. Use a custom abstraction only when the
  native API has a documented limitation.
- Use plain, unambiguous wording (asd-ste100): one reading per sentence.

### Delivery through pull requests
- Never push directly to `main`, `master` or `mainline`.
- Create a feature branch, commit there, and open a pull request with
  `gh pr create --base main`. Verify `baseRefName` after opening. Every PR
  targets the protected default branch, never another feature branch.
- Start each slice from the latest default branch. After any merge, rebase the
  remaining work and verify the PR diff contains only its own slice. Never open
  a chain of unmerged slices.
- Keep one commit per pull request. Before opening the PR, squash local commits
  into one commit. After review changes, amend or squash again so the same PR
  still has one commit.
- Target 200 changed lines per PR and never exceed 300. Count additions plus
  deletions, including unit and integration tests. Run
  `python3 <superbuilder-repo>/scripts/pr_budget.py main` before
  opening the PR. Exclude only named reproducible generated files with
  `--exclude PATH`, never tests. If the total exceeds 300, split the work and
  do not open the oversized PR.
- Update the PR branch with `git push --force-with-lease origin <feature-branch>`
  after squashing. Never force-push a protected branch.
- Do not merge until review and required checks pass.

### Memory
- Save durable user corrections, preferences and important lessons immediately
  with `learn_add`. Save what to do and what to avoid.
- Do not save secrets, credentials or one-off task details as lessons.
- Record project-specific decisions in the spec or an ADR as well as memory.

## 4. Planning and validation
Before a non-trivial change: read the relevant docs, inspect the code, list
affected files and tests. After it: run `pytest`, review the diff, update docs
when behavior changes. A task is complete only when its tests pass and the
spec's acceptance criteria are met.
