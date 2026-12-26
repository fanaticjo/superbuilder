# Design — superbuilder autonomous development agent

## 1. System overview
superbuilder is a repo-local autonomous agent that writes specs and implements
them. Every request starts as a task. Every new task and every new PR starts
from a fresh clone, even when the codebase already exists locally. The agent
asks for existing codebase and knowledge-base context, classifies the work as a
bug fix or a development task, and loads `dev-bugfix-workflow`. That single
workflow shares research, graph context, review, approval, implementation,
post-implementation passes and PR delivery. The bifurcation contains only
bug-specific reproduction and root-cause analysis, the spec artifact type, and
the test types. `spec-writer` writes spec artifacts only and does not own the
process. Repo-local means every artifact (templates, skills, reviewer agents,
scripts, tests, specs) lives inside the cloned repository, so the owner and
collaborators share one context.

## 2. Pipeline (state machine)

### Shared task intake (superbuilder agent):
```
user task or new PR
  -> clone the target codebase into a fresh workspace, even if a local copy exists
  -> record the source path and fresh clone path
  -> ask for missing task description
  -> ask for existing codebase path and knowledge base/reference paths
  -> record the paths or record that neither exists
  -> classify as bug fix or development task from the task and supplied context
  -> ask the user only if the type is still unclear
  -> load dev-bugfix-workflow; it runs shared research and the matching branch
```

### Development and bugfix pipeline (dev-bugfix-workflow skill):
```
shared: task intake -> fresh clone -> classify
  -> bug only: reproduce
  -> shared: research -> graph context
  -> new product: vision gap review
  -> UI-heavy product: clickable mockup review
  -> bug only: root cause
  -> spec-writer writes artifacts (bugfix.md or requirements/design/tasks)
  -> shared: automated review gates, including design-quality-review
     -> apply findings
  -> shared: human review and approval
  -> shared: implement one functional slice -> tests
  -> shared: post-implementation passes, including design-quality-review
     -> PR budget check -> PR
```

`spec-writer` writes spec artifacts only. `dev-bugfix-workflow` owns the process
for both task types and supplies the evidence spec-writer needs. As soon as
spec-writer returns, the workflow runs every automated review gate and applies
accepted findings. Only after all gates pass does it present the spec and review
log to the human. Human comments trigger another automated review pass before
implementation. The workflow shares review gates, approval, implementation
passes and delivery. The only bifurcation is bug reproduction/root cause, the
spec artifact type and the test types.

Durable corrections and important lessons go to `learn_add`. Project-specific
decisions also land in the spec or an ADR. All repository changes travel
through a feature branch and a pull request; a PR keeps one commit after every
revision.

Markdown artifacts are the contract between stages; each stage reads and writes
files under `.kiro/specs/<spec-name>/` plus repo-level `templates/`, `skills/`,
`agents/`, `scripts/`, `docs/`, `tests/`.

## 3. Components
| Component | Responsibility |
|---|---|
| `templates/*.tpl` | the fixed artifact shape: requirements (EARS), design (with `## Tradeoffs`), tasks, bugfix (defect, fix, unchanged behavior, graph context) |
| `skills/spec-writer/SKILL.md` | Artifact-only writer. Development mode writes `requirements.md`, `design.md` and `tasks.md`; bugfix mode writes `bugfix.md`. It does not research, graphify, review, approve, implement or test. |
| `skills/dev-bugfix-workflow/SKILL.md` | Complete workflow for development and bug fixes with one bifurcation: shared context/research/graph, review, approval, implementation passes and PR; bug-specific reproduction/root cause, artifact type and test types. Includes a mermaid flow diagram. |
| `skills/design-quality-review/SKILL.md` | Design and implementation review for refactoring smells, pattern fit, class responsibility, duplicated contracts, canonical platform APIs, pagination, atomicity, public contracts, deployment fit, access models, diagrams and API contract sources. Includes Java/AWS checks without making patterns mandatory. |
| `skills/codebase-creation/SKILL.md` | scaffolding rules for new codebases created from approved tasks; asks for the repository name first, proposing the product name when final |
| `agents/superbuilder.json` | main agent definition: fresh clone per task/PR, shared task intake, codebase/knowledge-base questions, bug/development classification, loads `dev-bugfix-workflow` for both task types, uses spec-writer only for artifacts, PR-only delivery and memory rules |
| `agents/sr-engineer.json` | senior-engineer reviewer agent definition for the review gate; if it is not installed, the workflow runs the same review in-session and records it |
| `scripts/graphify_runner.py` | thin runner: locates and invokes the graphify CLI (`graphify update <root> --force`) and returns the graph.json path |
| `scripts/pr_budget.py` | counts additions and deletions against a base branch, including tests; allows named generated-file exclusions and fails above the 300-line hard cap |
| `.deps/` (gitignored) | clones of every external source named in `scripts/fetch-deps.sh`: graphify, the ponytail suite, the thermo-nuclear skills, the Matt Pocock skills used here, asd-ste100, and the AWS Agent Toolkit context |
| `scripts/install.sh` | one-command installer: runs `fetch-deps.sh`, installs the agent definition into `~/.kiro/agents/` (or `KIRO_AGENTS_DIR`), and backs up a different existing agent file |
| `scripts/fetch-deps.sh` | one command that clones or `git pull`s every external source into gitignored `.deps/`, syncs repo-authored pipeline skills (`spec-writer`, `dev-bugfix-workflow`, `design-quality-review`, `codebase-creation`) and external skills into the crew skills store, and installs the graphify CLI (PyPI `graphifyy`) |
| `docs/aws-context.md` | AWS Agent Toolkit MCP context and prescriptive-guidance links |
| `docs/adr/` | decision records backing the design's tradeoff entries |
| `GLOSSARY.md`, `AGENTS.md` | shared vocabulary and agent operating rules |
| `tests/` | unit and integration coverage for `graphify_runner.py`; contract checks for agent intake, skill routing, PR and memory rules |

## 4. Data flow
1. `scripts/install.sh` runs `fetch-deps.sh`, installs the repo-authored
   pipeline skills into the crew skills store, and copies the agent definition
   into `~/.kiro/agents/` (or `KIRO_AGENTS_DIR`). The agent loads skills by key
   with `skill_search`, not by assuming a repo-relative path exists in the
   user's project.
2. A new task or PR starts with a fresh clone of the target codebase, even
   when a local copy exists. The agent records the source path and clone path.
   Task intake then records the task, codebase path and knowledge-base paths.
   The agent classifies the task and loads `dev-bugfix-workflow` for both types.
3. Research output lands in the spec session context with source URLs/paths.
4. `graphify_runner.py` emits `graphify-out/graph.json` (plus graph.html and
   GRAPH_REPORT.md) inside the mapped root. Development specs use it as input.
   Bugfixes must build it before `bugfix.md` when a codebase exists.
5. `spec-writer` instantiates feature templates into
   `.kiro/specs/<name>/{requirements,design,tasks}.md`, or the bugfix template
   into `.kiro/specs/<bug-name>/bugfix.md`. It writes artifacts only.
6. The workflow immediately runs all automated review gates and applies
   accepted findings. `design-quality-review` checks significant design choices
   at this gate and checks the full implementation diff after coding. Only
   after every gate passes does it present the spec and review log to the human.
   Human comments trigger another automated review pass before implementation.
7. Approved tasks drive implementation; test commands live in each task. For a
   new codebase, the workflow asks for the repository name before scaffolding,
   proposing the product name when it is final, and records the choice.
8. Approved tasks drive implementation one functional slice at a time. Each
   slice has its own tests and opens its own PR before the next slice starts.
   For a new codebase, the workflow asks for the repository name before
   scaffolding, proposing the product name when it is final, and records the
   choice.
9. Before each PR, `scripts/pr_budget.py` counts additions plus deletions,
   including tests. The target is 200 changed lines and the hard cap is 300.
   Only named reproducible generated files can be excluded. An oversized PR is
   split, not opened. The finished slice lands on a feature branch with one
   squashed commit and a pull request. Durable lessons go to `learn_add`;
   project decisions also go to the spec or an ADR.

## 5. Error and edge behavior
- Missing task description: ask for the task before classification.
- Missing codebase path: graphify stage is skipped and the spec records that.
- Existing local checkout: clone it into a fresh workspace; do not reuse it for
  a new task or PR.
- No codebase and no repository name: ask before scaffolding. If the product
  name is final, propose it and ask for confirmation; never invent a name.
- Missing knowledge base: record that none was supplied; do not invent one.
- Unclear task type: ask whether it is a bug fix or a development task.
- Unanswered follow-up: the recorded default is used and named in the spec.
- Review disagreement: the human's ruling wins after the automated gates; the
  design records it as an ADR.
- Unavailable reviewer skill or agent: run the same review in-session and record
  it; never skip the gate.
- Direct push to a protected branch: stop and move the work to a feature branch
  and pull request.

## 6. Testing strategy
- Unit: the runner helpers (command build, output path, binary location fallback)
  tested in tests/unit/test_graphify_runner.py. PR-budget tests cover numstat
  parsing, test lines, binary files, generated-path exclusions and the 300-line
  cap in tests/unit/test_pr_budget.py.
- Integration: run the graphify CLI through the runner over a fixture tree,
  asserting graph.json exists and carries nodes (tests/integration).
- Agent contract: `tests/test_agent_definition.sh` checks fresh-clone rules,
  task intake, codebase and knowledge-base questions, installed-skill loading,
  repo-authored skill installation, the single workflow bifurcation,
  artifact-only spec-writer, automatic review before human approval, PR rules,
  squash-on-revision and `learn_add` access. It also runs `install.sh` against
  an isolated agent/skills directory and verifies the agent and skills land
  there.
- Functional use case: spec-write pipeline exercised on this very repo — its own
  spec and organization are the acceptance artifact.

## 7. Tradeoffs
| # | Choice | Alternatives considered | Why this wins here |
|---|---|---|---|
| T1 | Everything lives inside the superbuilder repo | split content repo + tool repo; Kiro power marketplace | one clone carries templates, skills, agents, scripts, tests and specs; user ruling this turn |
| T2 | Markdown-driven MVP, no daemon/UI | hosted service; superbuilder as a loadable agent definition in Kiro/Claude | the deliverable is artifacts plus small deterministic scripts; smallest complete change |
| T3 | External sources maintained as git clones behind `scripts/fetch-deps.sh` | vendoring trimmed copies into this repo (ADR-0003, amended); hand-copying skill folders on every change | one command refreshes every third-party skill and the engine; upstream commits become the changelog; nothing upstream duplicates into this repo's history (ADR-0004) |
| T4 | Review gates run as skill lenses inside one session in the MVP; `agents/sr-engineer.json` ships for later separate spawning | spawning three isolated reviewer agents now; no automated gates, human review only | keeps MVP single-process; same review questions apply; spawning is additive later; no-gates alternative rejected because it removes the simpler-design check and the multi-lens coverage that caught missing alternatives in this spec's own design |
| T5 | AWS stays documented context plus a later wiring task (T-below) | wire `aws-core` MCP into the crew now | no AWS work is in the MVP path; context doc keeps the integration one task away |
| T6 | One spec for the agent itself; per-project specs later | mega-spec covering future phases | one spec per feature, per Kiro best practice; keeps review focused |
| T7 | One `dev-bugfix-workflow` skill runs both development tasks and bug fixes | a separate development workflow and bug workflow; bugfix steps embedded in spec-writer | one workflow with one bifurcation: shared research/graph/review/approval/implementation/delivery, with only reproduction/root cause, spec type and test types differing |
| T8 | Shared task intake before either workflow | let each skill ask its own opening questions; assume every request is a bug | one place gathers codebase and knowledge-base context and classifies the work; prevents bug-first assumptions and repeated questions (ADR-0006) |
| T9 | One artifact-only spec-writer writes both feature and bugfix specs | let spec-writer run the full development pipeline; duplicate spec-writing rules inside dev-bugfix-workflow | the workflow owns the process; spec-writer only turns supplied evidence into requirements/design/tasks or bugfix.md (ADR-0006) |
| T10 | Feature branch, PR, and one squashed commit per PR | direct pushes to mainline; leave every review revision as a separate commit | protects mainline and leaves one reviewable change; force-with-lease only updates our feature branch (ADR-0007) |
| T11 | Save durable lessons with `learn_add`, plus project decisions in specs/ADRs | rely on chat history; store everything in memory | memory carries user corrections across sessions while the repo keeps project decisions reviewable; one-off details and secrets stay out (ADR-0008) |
| T12 | Fresh clone for every new task and PR, even with a local codebase | reuse the existing local checkout; clone only when no local copy exists | a fresh clone removes stale branches, uncommitted state and hidden local changes; it also prevents the merge conflicts that a reused checkout can carry (ADR-0009) |
| T13 | Install repo-authored pipeline skills into the crew store, map them with `skill://` resources, and load them by key with `skill_search` | rely only on repo-relative `skills/<skill-key>/SKILL.md` paths or no skill mapping | Kiro Crew gives a custom agent no skills by default; the mappings make the workflow skills visible, and `fetch-deps.sh` owns the sync |
| T14 | One workflow with one bifurcation | separate development and bug workflows; spec-writer runs the development pipeline | development and bug work share research, graph, review, approval, implementation passes and delivery; only reproduction/root cause, spec type and test types differ (ADR-0010) |
| T15 | One `scripts/install.sh` wraps `fetch-deps.sh` and installs the agent definition | separate manual dependency steps and agent copy; a bespoke installer per harness | one command sets up dependencies, skills and the agent; `KIRO_AGENTS_DIR` supports project-local installs and a backup protects an existing agent file (ADR-0011) |
| T16 | Run all automated review gates before human review | ask for human approval first; treat human review as the review gate | matches Quip-style collaboration: reviewers comment first, the agent applies findings, then the human reviews a clean spec; human comments trigger another automated pass (ADR-0012) |
| T17 | Ask for the repository name before scaffolding a new codebase | infer the name from the product/spec without asking | a confirmed name avoids renaming the repo later; when the product name is final, it is the proposed default (ADR-0013) |
| T18 | Split work into functional slices with a 200-line target and a 300-line hard cap, including tests | one PR per feature/layer; no measured limit; a larger reviewer-chosen limit | small functional slices fit human review and still deliver usable behavior; the script makes the limit measurable and excludes only named generated files (ADR-0014) |
| T19 | Add design-quality review at the spec gate and on the implementation diff | rely on ponytail and thermo-nuclear alone; review only the final diff; require patterns everywhere | the mdquip review showed that size and generic maintainability checks miss contract duplication, class responsibility and canonical SDK choices; a dedicated gate makes those checks explicit without forcing patterns (ADR-0015) |
| T20 | Add product-vision and design-evidence checks before approval | write the spec first; rely on verbal architecture; commit to unverified compatibility or deployment claims | the Onward vision review exposed scope gaps, missing diagrams, unclear access storage, deployment-cost questions and unverified generator compatibility; early mockups, diagrams and spikes make those decisions reviewable (ADR-0016) |
| T21 | Require every PR to target the default branch and pass the per-PR review bundle | stacked PRs against feature branches; review only the spec; rely on human review to find code issues | mdquip and Onward showed cumulative diffs, duplicate review work and repeated findings; a main-branch base, a fresh slice branch and five reviews on the actual PR diff catch them before human review (ADR-0018) |
| T22 | Require named values and native platform features | magic values; custom pagination, key formats and wrappers without a platform limitation | Onward repeated SQL/claim constants, and mdquip built a custom page-token format despite native DynamoDB paging; named values and native APIs keep the code smaller and clearer (ADR-0018) |

Simpler-design check (thermo-nuclear style, applied at design time): shared
intake and one spec-writer remove duplicated rules instead of adding a new
service or router. PR branches and memory use existing tools. No extra layer is
needed.

## 8. Review log
- `grill-with-docs` (grilling + domain-modeling lenses), 2026-12-19: frontier
  questions asked as a dashboard card; the repo-local ruling and the AWS-scope
  default settled the open branches; vocabulary captured in `GLOSSARY.md`;
  settled decisions recorded as ADRs 0001–0003.
- `sr-engineer` (per `agents/sr-engineer.json`), 2026-12-19: CHANGES issued and
  applied — (1) every EARS story now names its artifact path or command;
  (2) tradeoff T3 rewritten from strawman "no tool present" to real alternatives
  after the Graphify ruling; (3) tasks.md task↔requirement mapping completed,
  with T7/T8 marked later-phase rather than silently dropped; (4) test claims
  now name the pytest command that proves them; (5) ambiguous phrase "the
  system understands the codebase" replaced by the runner-and-report contract.
  Verdict after fixes: APPROVE.
- `ponytail`, 2026-12-19: smallest complete change kept — templates plus two
  skills, one reviewer agent, one thin runner over the vendored engine, and
  tests for exactly the runner contract; skipped: a daemon, UI, packaging and
  any AWS wiring in the MVP (named here, not hidden).
- `asd-ste100`, 2026-12-19: artifact wording pass applied; each rule sentence
  in AGENTS.md and the spec has one reading; abbreviation "PBT" expanded where
  it appears; "graphify" names the engine behind the fetch script, not a script
  of ours.
- Clone-refresh amendment (ADR-0004), 2026-12-19: vendored upstream tree removed
  from the repo; `scripts/fetch-deps.sh` becomes the single maintenance path for
  external skills and the engine, so nothing third-party duplicates into this
  repo's history.
- `thermo-nuclear-code-quality-review`, 2026-12-19: 8 changes applied — (1)
  requirements.md US-1: removed stale `vendor/graphify` reference, now says
  "SHALL run `scripts/graphify_runner.py`"; (2) requirements.md US-2: completed
  bugfix workflow with graphify run when codebase exists, 3 test types
  (reproduction, fix validation, regression), and review gates; (3) requirements.md
  US-3: clarified in-flight specs keep copied templates unless manually refreshed;
  (4) design.md § 2 pipeline: replaced `scripts/graphify.py` with
  `graphify_runner.py (shells out to graphify CLI)`; (5) design.md § 3 tests/
  row: replaced `graphify.py` with `graphify_runner.py`; (6) design.md § 6:
  tightened unit test claim to "runner helpers (command build, output path,
  binary location fallback)"; (7) design.md § 7 T4: added simpler alternative
  "no automated gates, human review only" with rejection reason; (8) docs/adr/0002:
  prepended status "superseded by ADR-0003 before implementation; retained for
  commit trail". Verdict: APPROVE.
- Four-lens review (ponytail, grill-me, thermo-nuclear, asd-ste100), 2026-12-20:
  21 findings applied — routing mechanism added (ADR-0005): agent reads user's
  words for bug vs feature signals, asks if unclear, then loads dev-bugfix-workflow
  or spec-writer; US-2 rewritten with routing logic and agent as subject (not
  "the system"); US-3 clarified agent determines work type; design § 2 added
  routing explanation, max 3 reproduce attempts, note that bugfix may invoke
  spec-writer; design § 3 components table expanded with stage counts (8 for
  features, 10 for bugs), routing description, and "may invoke spec-writer" note;
  design § 7 T7 rewritten to explain agent routes by reading words (not "users
  load only what they need"); bugfix skill mermaid diagram fixed with escape
  condition (CannotReproduce after 3 attempts); bugfix skill stage 1 added max 3
  attempts rule; bugfix skill added "when bugfix needs spec-writer" section;
  spec-writer skill removed confusing "for bugs use..." instruction (agent routes
  before loading); tasks.md T3.1-T3.4 rewritten as sentences (not parenthetical
  lists); agents/superbuilder.json prompt rewritten with routing logic as first
  section. Verdict after fixes: APPROVE.
- Workflow contract review, 2026-12-21: user comments applied — every request
  now starts with shared task intake and codebase/knowledge-base questions; the
  bug graph stage now precedes `bugfix.md`; root cause precedes the bugfix spec;
  spec-writer now owns feature and bugfix specs; PR-only delivery uses one
  squashed commit per PR; durable corrections and important lessons use
  `learn_add`. Updated AGENTS.md, both skills, the agent definition, templates,
  tests and ADRs 0006–0008. Verdict: APPROVE.
- Fresh-clone amendment (ADR-0009), 2026-12-21: user comment applied — every
  new task and every new PR starts with a fresh clone, even when the codebase
  exists locally. The agent records the source and clone paths and keeps that
  clone for the task or PR revisions. Updated AGENTS.md, the agent definition,
  both skills, specs, templates, guides and contract tests. This task used a
  fresh clone under the session scratch directory. Verdict: APPROVE.
- Skill-loading fix, 2026-12-21: the bugfix workflow was missing from the crew
  store because `fetch-deps.sh` only synced external skills. Added
  `sync_repo_skills` and `--repo-skills-only`, installed `spec-writer`,
  `dev-bugfix-workflow` and `codebase-creation`, and changed the agent prompt to
  load installed skills by key with `skill_search`. Verified the skill loads by
  key. Verdict: APPROVE.
- One-command install (ADR-0011), 2026-12-21: added `scripts/install.sh` to run
  `fetch-deps.sh` and install `agents/superbuilder.json` into
  `~/.kiro/agents/` or `KIRO_AGENTS_DIR`. Existing agent files are backed up
  before replacement. The installer is tested in an isolated directory.
  Verdict: APPROVE.
- Workflow bifurcation clarification, 2026-12-21: user steering applied —
  `dev-bugfix-workflow` now runs both development tasks and bug fixes through
  one workflow. `spec-writer` only writes artifacts. Shared stages are context,
  research, graph, review, approval, implementation, post-implementation passes
  and PR. The bifurcation contains only bug reproduction/root cause, spec type
  and test types. Updated AGENTS.md, the agent definition, both skills, specs,
  guides and contract tests. Verdict: APPROVE.
- Kiro Crew skill-scope fix, 2026-12-21: a custom agent with no `skill://`
  mappings sees no skills on Kiro Crew, which explained the missing bugfix
  workflow. Added mappings for dev-bugfix-workflow, spec-writer,
  codebase-creation, research, grill-with-docs, grill-me, grilling,
  domain-modeling, ponytail, asd-ste100 and thermo-nuclear-code-quality-review.
  Verified all 11 mappings resolve and `agent_skill_globs` returns 11 entries.
  Installed the agent into the workspace `.kiro/agents/` for a live test;
  headless chat was blocked by the nested sandbox, so the scope check used
  Kiro Crew's own resolver. Verdict: APPROVE.
- Automatic-review ordering (ADR-0012), 2026-12-21: the Quip-style project
  thread showed the agent asking for approval before running the remaining
  reviewers. The workflow now runs all automated gates immediately after
  spec-writer returns, applies findings, and only then presents the spec to the
  human. Human document comments trigger another automated pass before
  implementation. Updated AGENTS.md, the agent definition, both skills, specs,
  guides and contract tests. Verdict: APPROVE.
- Repository naming for new codebases (ADR-0013), 2026-12-21: after spec
  approval and before scaffolding, the workflow now asks for the repository
  name. If the product name is final, it proposes that name and asks for
  confirmation; otherwise it asks for a name. The choice is recorded in
  `tasks.md` and the design. Updated AGENTS.md, the agent definition,
  codebase-creation, the workflow, specs, guides and contract tests.
  Verdict: APPROVE.
- Functional PR budget (ADR-0014), 2026-12-23: mdquip PR #1 reached 15,423
  additions across 94 files, and the post-implementation reviewers missed
  design problems that human review later found. Added functional PR slices,
  a 200-line target and a 300-line hard cap including tests. The deterministic
  `scripts/pr_budget.py` counts additions plus deletions, allows named
  generated-file exclusions and fails above the cap. Ponytail check: one small
  script and no new service or configuration. Thermo-nuclear check: the budget
  work and the design-review gate are separate PRs, each under the cap.
  Verdict: APPROVE.
- Design-quality review gate (ADR-0015), 2026-12-23: the mdquip post-review
  found that ponytail's smallest-change bias and thermo-nuclear's file-size and
  generic-structure heuristics did not report duplicate API models, nested
  configuration, low-level persistence mapping, magic values, unbounded folder
  reads, atomicity risks or missing method contracts. Added
  `design-quality-review` at the spec gate and on the implementation diff.
  Ponytail check: patterns are conditional tools, not required layers.
  Thermo-nuclear check: the new skill has one job and is installed and mapped
  like the other workflow skills. Verdict: APPROVE.
- Product-vision and design-evidence gate (ADR-0016), 2026-12-25: the Onward
  vision and spec review exposed scope gaps, missing ER/C4 diagrams, unclear
  access storage, deployment-cost questions and unverified generator
  compatibility. Added vision-gap review, mockup review before final spec
  approval, time-boxed spikes, one API contract source, access and runtime
  diagrams, deployment-fit tradeoffs, and simple data-model checks. Ponytail
  check: these are checks in existing skills, not a new service or skill.
  Thermo-nuclear check: spec-writer stays artifact-only and the workflow owns
  research, mockups and spikes. Verdict: APPROVE.
- PR delivery and review discipline (ADR-0018), 2026-12-26: mdquip and Onward
  showed cumulative PR diffs, feature-branch bases and repeated findings.
  Every PR now targets the default branch, starts from its latest version and
  contains only its own slice. Each PR runs `ponytail-review`,
  `design-quality-review`, both thermo-nuclear reviews and `sr-engineer` on
  the actual diff, then posts the verdicts. Named constants and native
  platform features are explicit design checks. Ponytail check: one review
  bundle replaces ad-hoc review requests. Thermo-nuclear check: the rule uses
  existing skills and adds no new service. Verdict: APPROVE.
