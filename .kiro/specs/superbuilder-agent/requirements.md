# Requirements — superbuilder autonomous development agent

## 0. Product intent
superbuilder is a shared-context agent: the repository carries the templates,
skills, reviewer definition, graph engine fetcher and specs that let the owner
and any collaborator run autonomous feature development and bug fixing the same
documented way. Cloning the repo and running `scripts/fetch-deps.sh` is the
whole onboarding.

## 1. User stories and acceptance criteria (EARS)

### US-1 Task intake and research
- Story: As a developer, I want superbuilder to understand my task and its
  context before choosing a workflow, so that a bug and a development task do
  not start from the same assumptions.
- WHEN the user supplies a task THEN the agent SHALL ask whether an existing
  codebase and a knowledge base or reference documents exist, and record their
  paths or record that neither exists.
- WHEN the context answers are recorded THEN the agent SHALL classify the work
  as a bug fix or a development task by reading the task and its context.
- WHEN the task type is unclear THEN the agent SHALL ask: "Is this a bug fix or
  a development task?"
- WHEN the task type is known THEN the workflow SHALL run a research pass (the
  `kirocrew-research` agent when available, otherwise local/web research) and
  record the sources it used.
- WHEN the research pass ends THEN the agent SHALL ask only the follow-up
  questions that materially change the spec, each with a recommended default.

### US-2 Development and bugfix workflow skill
- Story: As a developer, I want one complete workflow for development tasks and
  bug fixes, so that both use the same research, graph, review, implementation
  and delivery process.
- WHEN the task is a development task or a bug fix THEN the agent SHALL load
  the installed `dev-bugfix-workflow` skill with `skill_search` and follow it.
- WHEN the workflow starts THEN it SHALL ask for codebase and knowledge-base
  context, research the task, and build graph context before any spec when a
  codebase exists.
- WHEN the task is a bug fix THEN the workflow SHALL reproduce the defect
  before graph context, with at most 3 requests for more reproduction context,
  and SHALL find the root cause before `bugfix.md`.
- WHEN the task is a bug fix THEN the workflow SHALL invoke `spec-writer` to
  write `.kiro/specs/<bug-name>/bugfix.md` with current behavior, expected
  behavior, unchanged behavior, constraints, context sources and root cause.
- WHEN the task is a development task THEN the workflow SHALL invoke
  `spec-writer` to write `requirements.md`, `design.md` and `tasks.md`.
- WHEN the spec exists THEN both task types SHALL use the same review gates,
  approval, implementation, post-implementation passes and PR delivery.
- WHEN the fix is implemented THEN it SHALL carry three test types: (1) a
  reproduction test proving the defect exists, (2) a fix validation test proving
  the expected behavior works, (3) regression tests proving unchanged behavior
  survives.
- WHEN a development task is implemented THEN it SHALL carry unit tests and,
  where it crosses components or runs as a process, an integration test
  covering the functional use case.
- WHEN a quick one-line bug fix suffices THEN the agent MAY fix it in chat
  without a spec, and say so.

### US-3 Templates folder
- WHEN the agent writes a development spec THEN it SHALL copy
  `templates/requirements.md.tpl`, `templates/design.md.tpl` and
  `templates/tasks.md.tpl` as the starting artifacts.
- WHEN the agent writes a bugfix spec THEN it SHALL copy
  `templates/bugfix.md.tpl` after the graph and root-cause stages.
- WHEN a template is updated THEN subsequent specs SHALL use the updated shape;
  in-flight specs keep the copied templates unless manually refreshed.

### US-4 Tradeoffs in design
- WHEN the design artifact is written THEN it SHALL contain a `## Tradeoffs`
  section listing, for every significant choice: the choice, the alternatives
  considered, and why the choice wins here.
- WHEN a simpler design could solve the same requirement THEN the tradeoff entry
  SHALL name it and say why it was accepted or rejected.

### US-5 Automated review before human review
- WHEN the required spec artifacts exist THEN the system SHALL immediately run
  all automated review gates without waiting for human review: `grill-with-docs`,
  an `sr-engineer` reviewer, `design-quality-review`, `ponytail` and `asd-ste100`.
- WHEN a review produces comments THEN the system SHALL apply them to the spec
  artifacts before human review, record what changed, and re-run the affected
  gates.
- WHEN a reviewer skill or agent is unavailable THEN the system SHALL perform
  the same review in-session and record it as `run in-session` rather than
  skipping the gate.
- WHEN all automated gates pass THEN the system SHALL present the spec and its
  review log to the human for review and approval.
- WHEN the human adds document comments THEN the system SHALL apply them,
  re-run the affected automated gates, update the review log, and present the
  spec again before implementation.
- WHEN the review checks tradeoffs THEN it SHALL verify each tradeoff names real
  alternatives and that no simpler design was missed.

### US-6 Implementation with tests
- WHEN the spec is approved THEN the system SHALL implement the codebase tasks,
  scaffolding new codebases with the `skills/codebase-creation` skill.
- WHEN any implementation unit lands THEN it SHALL carry a unit test and, where
  it crosses components or runs as a process, an integration test covering the
  functional use case.
- WHEN implementation completes THEN the system SHALL run the `ponytail`,
  `design-quality-review` and `thermo-nuclear-code-quality-review` passes and
  record their findings.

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

### US-9 Spec-writer writes every spec artifact
- WHEN the agent writes or changes `requirements.md`, `design.md`, `tasks.md` or
  `bugfix.md` THEN it SHALL load the installed `spec-writer` skill with
  `skill_search` and follow it.
- `spec-writer` SHALL only write spec artifacts. It SHALL NOT classify tasks,
  research, run graphify, review, approve, implement or test.
- WHEN the workflow reaches the spec-writing step THEN it SHALL supply
  spec-writer the research, codebase, knowledge-base and graph context, plus
  reproduction and root-cause evidence for a bug. Spec-writer SHALL return
  control to the workflow after writing the artifacts.

### US-10 Pull-request delivery
- WHEN the agent changes a repository THEN it SHALL NOT push directly to `main`,
  `master` or `mainline`; it SHALL commit on a feature branch and open a pull
  request.
- WHEN a pull request needs revision THEN the agent SHALL amend or squash the
  changes so the pull request keeps one commit, and update the feature branch
  with `git push --force-with-lease origin <feature-branch>`.
- WHEN the pull request is ready THEN the agent SHALL leave it unmerged until
  review and required checks pass.

### US-11 Durable memory
- WHEN the user corrects the agent or states a durable preference THEN the agent
  SHALL save the lesson with `learn_add`, including what to do and what to avoid.
- WHEN the agent learns an important reusable lesson THEN it SHALL save that
  lesson with `learn_add`, unless it contains a secret or only one-off details.
- WHEN a project-specific decision is made THEN the agent SHALL record it in the
  spec or an ADR as well as memory.

### US-12 Fresh clone for every task and PR
- WHEN a new task or PR starts THEN the agent SHALL clone the target codebase
  into a fresh workspace, even when the codebase already exists locally.
- WHEN the fresh clone exists THEN the agent SHALL record the source path and
  clone path, and do all task or PR work in that clone, including PR revisions.
- WHEN no codebase exists yet THEN the agent SHALL record that fact and create
  one during implementation.
- WHEN a new task starts THEN the agent SHALL NOT reuse a previous task's
  checkout.

### US-13 Repo-authored skill installation
- WHEN `scripts/fetch-deps.sh` runs THEN it SHALL install the repo-authored
  `spec-writer`, `dev-bugfix-workflow`, `design-quality-review` and
  `codebase-creation` skills into the crew skills store.
- WHEN the agent runs outside the superbuilder repository THEN it SHALL load
  skills by key with `skill_search` and SHALL NOT assume that
  `skills/<skill-key>/SKILL.md` exists in the user's project.
- WHEN the agent is installed in Kiro Crew THEN its `resources` SHALL include
  `skill://` mappings for the skills its workflow names, including
  `dev-bugfix-workflow`, `spec-writer`, `codebase-creation`, `research`,
  `grill-with-docs`, `ponytail`, `asd-ste100`,
  `thermo-nuclear-code-quality-review` and `design-quality-review`, so a custom
  agent can see them.
- WHEN a required skill is missing THEN the agent SHALL run
  `sh scripts/fetch-deps.sh --repo-skills-only` from the superbuilder repo, or
  tell the user to run it, then retry `skill_search`.

### US-14 One workflow with one bifurcation
- WHEN a task is classified THEN the agent SHALL run `dev-bugfix-workflow` for
  both development tasks and bug fixes.
- The workflow SHALL share context, research, graph, review, approval,
  implementation, post-implementation passes and PR delivery.
- The bifurcation SHALL contain only bug reproduction and root-cause analysis,
  the spec artifact type, and the test types.
- `spec-writer` SHALL remain artifact-only; `dev-bugfix-workflow` SHALL own the
  process.

### US-15 One-command install
- WHEN a user runs `sh scripts/install.sh` THEN it SHALL install external
  dependencies, repo-authored skills, the graphify CLI and the superbuilder
  agent definition.
- WHEN the agent destination already contains a different `superbuilder.json`
  THEN the installer SHALL back it up before replacing it.
- WHEN the agent destination is not writable THEN the installer SHALL fail with
  a clear message and SHALL support `KIRO_AGENTS_DIR` as an override.
- WHEN `KIROCREW_SKILLS` is set THEN the installer SHALL pass it to
  `fetch-deps.sh` for the skills destination.

### US-16 Automated reviews before human approval
- WHEN a spec artifact is written THEN the system SHALL immediately run every
  automated review gate and apply accepted findings before presenting the spec
  to the human.
- The system SHALL NOT offer approve-and-build options while an automated gate
  is unrun or failing.
- WHEN the human comments on the spec THEN the system SHALL apply the comments,
  re-run the affected automated gates, update the review log, and present the
  spec again before implementation.
- Human review SHALL follow automated review; it SHALL NOT replace it.

### US-17 Repository name for a new codebase
- WHEN no codebase exists and the spec is approved THEN the system SHALL ask
  for the repository name before scaffolding.
- WHEN the product name is final THEN the system SHALL propose the product name
  as the repository name and ask the user to confirm it.
- WHEN the product name is not final THEN the system SHALL ask what the
  repository should be called and SHALL NOT invent a name.
- The system SHALL record the chosen repository name in `tasks.md` and the
  design, and use it for the local directory and remote repository.

### US-18 Functional PR budget
- WHEN development work is planned THEN `tasks.md` SHALL split it into
  functional PR slices, each with one usable result, its unit and integration
  tests, and a changed-line estimate. Slices SHALL NOT be technical layers.
- WHEN a PR is prepared THEN it SHALL deliver one functional slice that builds
  and passes its tests on its own.
- WHEN a PR is measured THEN the count SHALL be additions plus deletions from
  `git diff --numstat <base>...HEAD`, including unit and integration tests.
- The target SHALL be 200 changed lines and the hard cap SHALL be 300. A PR
  over 300 changed lines SHALL be split before it is opened.
- Only named, reproducible generated files MAY be excluded with
  `scripts/pr_budget.py --exclude PATH`. Tests SHALL NOT be excluded.

### US-19 Design-quality review gate
- WHEN the design is reviewed THEN `design-quality-review` SHALL check the
  significant design choices before human approval.
- WHEN the implementation is reviewed THEN the same skill SHALL inspect the
  full diff, surrounding code, callers, tests and API contracts.
- The gate SHALL check class responsibility, duplicated contracts, refactoring
  smells, pattern fit, canonical platform abstractions, bounded collections,
  atomicity, public contracts and the tests that prove them.
- A pattern SHALL be accepted only when its forces are present and it removes
  more complexity than it adds.
- Findings SHALL include `file:line`, a concrete failure or change scenario,
  the smallest refactoring, a proving test and a reference.
- Duplicated contracts, mixed responsibilities, bypassed platform abstractions,
  unbounded reads and unprotected multi-write invariants SHALL block approval.

### US-20 Product vision and design evidence
- WHEN a new product vision is supplied THEN the system SHALL reconcile
  release scope, role definitions, core business rules and non-goals before
  writing requirements.
- WHEN a product has a UI THEN the workflow SHALL present a clickable mockup
  for human review before final spec approval.
- WHEN an uncertain library, runtime or deployment claim affects the design
  THEN the system SHALL run a time-boxed spike and record its versions, tests
  and results before committing the claim.
- WHEN the design includes an API THEN it SHALL name one contract source for
  generated server types, clients and SDKs.
- WHEN the design includes access control THEN it SHALL name the
  identity-verification rule, membership and role store, session store and
  workspace-switching behavior.
- WHEN the design includes diagrams THEN it SHALL include an ER diagram and
  C4 context, container, component and detailed-flow diagrams. It SHALL
  distinguish in-process calls, queues and transaction boundaries.
- Technology tradeoffs SHALL use product needs, deployment fit, scale,
  long-term support, team skills and measured evidence. They SHALL NOT use an
  earlier project's architecture as the baseline.
- The data model SHALL NOT add redundant tables or duplicate state without a
  documented reason, and SHALL use clear, standard domain terms.

### US-21 Main-branch PR delivery and per-PR reviews
- Every pull request SHALL target the protected default branch. It SHALL NOT
  target another feature branch.
- Each functional slice SHALL start from the latest default branch and contain
  only its own changes in the diff against that branch.
- After any merge, the agent SHALL rebase remaining work onto the new default
  branch and verify the actual PR diff before opening or updating a PR.
- The agent SHALL run `ponytail-review`, `design-quality-review`,
  `thermo-nuclear-code-quality-review`, `thermo-nuclear-review` and
  `sr-engineer` on every PR's actual diff.
- The agent SHALL apply accepted findings, re-run the affected reviews and post
  every verdict and fix in the PR. It SHALL NOT hand review work to the human.
- A PR with an unresolved finding SHALL NOT merge.

### US-22 Named values and native platform features
- New code SHALL use named constants for magic values, including inline
  queries, claim names, routes, messages, headers, key names, limits and batch
  sizes.
- WHEN a platform provides a native capability THEN the design SHALL use it or
  document the concrete limitation that prevents its use.
- A custom pagination loop, key format, mapping layer or wrapper SHALL have a
  documented native-API limitation. A wrapper that only renames a native call
  SHALL be removed.

## 2. Out of scope (non-goals)
- No hosted service, UI or packaging pipeline in the MVP.
- No automatic AWS deployment; AWS remains documented context plus a later
  wiring task.
- No replacement of KiroCrew's runtime; superbuilder is repo-local content plus
  small deterministic scripts.
- No direct pushes to protected mainline branches.

## 3. Open questions
- None blocking; defaults recorded in `design.md` `## Tradeoffs`.
