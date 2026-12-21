# Requirements — superbuilder spec-writing agent

## 0. Product intent
superbuilder is a shared-context agent: the repository carries the templates,
skills, reviewer definition, graph engine fetcher and specs that let the owner
and any collaborator run autonomous feature development and bug fixing the same
documented way. Cloning the repo and running `scripts/fetch-deps.sh` is the
whole onboarding.

## 1. User stories and acceptance criteria (EARS)

### US-1 Research before spec
- Story: As a developer, I want superbuilder to research a target project before
  writing any spec artifact, so that the spec reflects facts, not guesses.
- WHEN the user asks superbuilder to spec a project THEN the system SHALL run a
  research pass first (the `kirocrew-research` agent when available, otherwise
  web/local-source research) and record the sources it used.
- WHEN the research pass ends THEN the system SHALL ask the user only the
  follow-up questions that materially change the spec (existing codebase,
  knowledge base, stack, scope), each with a recommended default.
- WHEN the user supplies an existing codebase path THEN the system SHALL run
  `scripts/graphify_runner.py` over it and use the emitted code graph as spec
  input.

### US-2 Bugfix workflow skill
- Story: As a developer, I want a separate bugfix workflow skill, so that bug
  fixing follows its own process distinct from feature specs.
- WHEN the user describes work to the superbuilder agent THEN the agent SHALL
  determine whether the work is a bug fix or a new feature by reading the user's
  words for bug signals (fix, bug, broken, crashes, error, defect, not working)
  or feature signals (add, build, create, implement, new, spec this project).
- WHEN the signals are unclear THEN the agent SHALL ask the user: "Is this a
  bug fix or a new feature?"
- WHEN the work is a bug fix THEN the agent SHALL load and follow
  `skills/dev-bugfix-workflow/SKILL.md`.
- WHEN the agent runs the bugfix workflow THEN it SHALL write
  `.kiro/specs/<bug-name>/bugfix.md` from `templates/bugfix.md.tpl` with current
  behavior (defect), expected behavior, unchanged behavior and constraints before
  any code changes.
- WHEN a codebase exists THEN the agent SHALL run `scripts/graphify_runner.py`
  over it and cite the graph when identifying root cause.
- WHEN the fix is implemented THEN it SHALL carry three test types: (1) a
  reproduction test proving the defect exists, (2) a fix validation test proving
  the expected behavior now works, (3) regression tests proving unchanged
  behavior survives.
- WHEN the fix is ready THEN the agent SHALL run the same review gates as a
  feature spec (`grill-with-docs`, `sr-engineer`, `ponytail`, `asd-ste100`)
  before approval.
- WHEN a quick one-line fix suffices THEN the agent MAY fix it in chat without
  a spec, and say so.

### US-3 Templates folder
- WHEN the agent determines the work is a new feature THEN it SHALL copy
  `templates/requirements.md.tpl`, `templates/design.md.tpl` and
  `templates/tasks.md.tpl` as the starting artifacts.
- WHEN the agent determines the work is a bug fix THEN it SHALL copy
  `templates/bugfix.md.tpl`.
- WHEN a template is updated THEN subsequent specs SHALL use the updated shape;
  in-flight specs keep the copied templates unless manually refreshed.

### US-4 Tradeoffs in design
- WHEN the design artifact is written THEN it SHALL contain a `## Tradeoffs`
  section listing, for every significant choice: the choice, the alternatives
  considered, and why the choice wins here.
- WHEN a simpler design could solve the same requirement THEN the tradeoff entry
  SHALL name it and say why it was accepted or rejected.

### US-5 Review gates before approval
- WHEN requirements, design and tasks exist THEN the system SHALL run a review
  pass using the `grill-with-docs` skill (grilling + domain-modeling lenses), an
  `sr-engineer` reviewer (repo file `agents/sr-engineer.json`), the `ponytail`
  lens (smallest complete change) and the `asd-ste100` lens (unambiguous text).
- WHEN a review produces comments THEN the system SHALL apply them to the spec
  artifacts before approval, and record what changed.
- WHEN the review checks tradeoffs THEN it SHALL verify each tradeoff names real
  alternatives and that no simpler design was missed.

### US-6 Implementation with tests
- WHEN the spec is approved THEN the system SHALL implement the codebase tasks,
  scaffolding new codebases with the `skills/codebase-creation` skill.
- WHEN any implementation unit lands THEN it SHALL carry a unit test and, where
  it crosses components or runs as a process, an integration test covering the
  functional use case.
- WHEN implementation completes THEN the system SHALL run the `ponytail` and
  `thermo-nuclear-code-quality-review` passes and record their findings.

### US-7 AWS context
- WHEN the project touches AWS THEN the system SHALL consult
  `docs/aws-context.md`, which points at the AWS Agent Toolkit for AWS
  (`aws/agent-toolkit-for-aws`) for MCP servers/skills and at the AWS
  prescriptive-guidance migration-operations best practices for methodology.
- WHEN AWS work becomes in scope THEN the system SHALL wire the Agent Toolkit
  MCP context and cite the prescriptive-guidance pages used.

### US-8 Repo organization
- WHEN anything is produced for superbuilder THEN it SHALL live inside the
  superbuilder repository, organized under `.kiro/specs/`, `templates/`,
  `skills/`, `agents/`, `scripts/`, `docs/` and `tests/`.

## 2. Out of scope (non-goals)
- No hosted service, UI or packaging pipeline in the MVP.
- No automatic AWS deployment; AWS remains documented context plus a later
  wiring task.
- No replacement of KiroCrew's runtime; superbuilder is repo-local content plus
  small deterministic scripts.

## 3. Open questions
- None blocking; defaults recorded in `design.md` `## Tradeoffs`.
