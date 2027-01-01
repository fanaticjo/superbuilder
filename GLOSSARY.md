# Glossary — superbuilder

- **fresh clone**: a new clone of the target codebase made for each new task or
  PR, even when the codebase already exists locally. Record its path and use it
  for that task or PR and its revisions; do not reuse an old checkout.
- **task intake**: the first stage of every request. The agent asks for the
  task, an existing codebase path, and any knowledge base or reference
  documents, then records the answers before classification.
- **development task**: work to add, build, create, implement or improve
  behavior. The agent loads `dev-bugfix-workflow` for this work; `spec-writer`
  writes the requirements, design and tasks.
- **bug fix**: work to restore expected behavior after a defect. The agent
  loads `dev-bugfix-workflow` for this work; `spec-writer` writes `bugfix.md`.
- **spec-writer**: the artifact-only skill. It writes requirements, design,
  tasks and bugfix specs. It does not research, graphify, review, approve,
  implement or test.
- **dev-bugfix-workflow**: the complete workflow for development tasks and bug
  fixes. It shares context, research, graph, review, approval, implementation,
  post-implementation passes and PR delivery. The bifurcation contains only
  bug reproduction/root cause, the spec type and the test types.
- **spec artifact**: one of `requirements.md`, `design.md`, `tasks.md` or
  `bugfix.md` under `.kiro/specs/<spec-name>/`; the contract between pipeline
  stages. Every spec artifact is written through `spec-writer`.
- **research pass**: fact-finding before spec writing; sources are recorded in
  the spec session, not left implicit.
- **product vision review**: the pre-spec check for a new product's release
  gaps, role definitions, business rules and non-goals. UI-heavy products also
  get a clickable mockup review before final spec approval.
- **design evidence**: the mockups, spikes, diagrams and source-of-truth notes
  that make a design reviewable before code exists.
- **follow-up question**: a question asked only when its answer materially
  changes the spec; otherwise a recorded default is used.
- **graphify**: the Graphify-Labs/graphify engine, installed as the `graphify`
  console script by `scripts/fetch-deps.sh` (source clone in `.deps/graphify`)
  and driven by `scripts/graphify_runner.py`; it turns a codebase into a
  queryable graph (`graphify-out/graph.json`) with tree-sitter parsing and
  EXTRACTED/INFERRED edge tags. Bugfixes build this graph before `bugfix.md`.
- **fetch-deps**: `scripts/fetch-deps.sh`, the single maintenance path for
  external sources and repo-authored skills: clone external sources once into
  gitignored `.deps/`, refresh with `git pull --ff-only`, sync repo-authored and
  external skills into the crew skills store.
- **review gate**: one of `grill-with-docs`, `sr-engineer`,
  `design-quality-review`, `ponytail` or `asd-ste100`. Every gate runs
  automatically as soon as the spec is written. Findings are applied before
  the human sees the spec. `design-quality-review` also runs on the
  implementation diff.
- **per-PR review bundle**: the five checks on every PR's actual diff:
  `ponytail-review`, `design-quality-review`,
  `thermo-nuclear-code-quality-review`, `thermo-nuclear-review` and
  `sr-engineer`. The agent applies findings and posts the verdicts.
- **slice isolation**: a PR branch starts from the latest default branch and
  its diff contains only that slice. Earlier slices are merged first, never
  stacked into the next PR.
- **design-quality review**: the explicit check for refactoring smells, pattern
  fit, class responsibility, duplicated contracts and canonical platform
  abstractions. It uses refactoring.guru and platform documentation. Patterns
  are optional tools, not required layers.
- **human review**: the approval step after all automated gates pass. Human
  comments trigger another automated review pass before implementation.
- **repository name**: the name chosen for a new codebase after spec approval
  and before scaffolding. If the product name is final, the agent proposes it
  and asks for confirmation; otherwise the agent asks for a name. The choice is
  recorded in `tasks.md` and the design.
- **codebase-creation**: scaffolding a new codebase from approved tasks using
  `skills/codebase-creation/SKILL.md`.
- **sr-engineer**: the senior-engineer reviewer defined in
  `agents/sr-engineer.json`.
- **pull request (PR)**: the only delivery path to a protected mainline branch.
  A PR comes from a feature branch and keeps one squashed commit after review
  revisions.
- **functional slice**: one small, usable result delivered with its own tests
  in one PR. It is not a technical layer such as all DTOs or all repositories.
- **PR budget**: additions plus deletions against the base branch, including
  unit and integration tests. The target is 200 changed lines and the hard cap
  is 300. Only named reproducible generated files can be excluded.
- **durable lesson**: a user correction, preference or important reusable
  lesson saved with `learn_add`. Secrets and one-off task details are excluded.
- **AWS context**: `docs/aws-context.md`, the AWS Agent Toolkit for AWS MCP
  servers and skills plus AWS prescriptive-guidance links.
- **UI task**: a task that changes what a person sees or does on a screen. A UI
  bug fix is a UI task. It adds the stages in `skills/ui-design/SKILL.md`.
- **lens**: the set of skills for one design goal (looks, ease of use, standing
  out, review), listed in `skills/ui-design/SKILL.md`.
- **mockup**: a clickable, static version of the screens, written before spec
  approval in `.kiro/specs/<name>/mockup/`.
- **UI review gate**: the `ui-design` review stage on the mockup: `lean-ux`,
  `steve-jobs-design-review`, `ui-ux-pro-max`, `impeccable` and the framework
  tradeoff check.
- **token bucket**: a rate limiter with a capacity (burst) and a refill rate.
  A request takes tokens. An empty bucket refuses the request (ADR-0020).
- **per-caller override**: a configured limit for one person, plan or service
  that replaces the operation default without a deploy.
- **outbound limiter**: a token bucket on calls to another service, set below
  that service's published limit.
