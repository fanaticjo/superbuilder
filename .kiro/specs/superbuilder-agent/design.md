# Design — superbuilder spec-writing agent

## 1. System overview
superbuilder is a repo-local autonomous agent that writes specs and implements
them. Given a project idea or an existing codebase, it runs research, asks only
material follow-up questions, understands the code through a generated graph,
writes requirements/design/tasks from templates, passes multi-lens review gates,
and then implements with tests. Repo-local means every artifact (templates,
skills, reviewer agents, scripts, tests, specs) lives inside the cloned
repository, so the owner and collaborators share one context.

## 2. Pipeline (state machine)

The superbuilder agent first determines whether the work is a bug fix or a new
feature by reading the user's request (bug signals: fix, bug, broken, crashes;
feature signals: add, build, create, new). If unclear, it asks. Then it loads
the appropriate skill.

### Feature spec pipeline (spec-writer skill):
```
idea/codebase
  -> research (kirocrew-research agent or local/web research; sources recorded)
  -> follow-up questions (material decisions only, with defaults)
  -> graphify (scripts/graphify_runner.py shells out to graphify CLI over a codebase, when one exists)
  -> spec write from templates/ (requirements -> design -> tasks)
  -> review gates (grill-with-docs, sr-engineer, ponytail, asd-ste100)
  -> apply review comments, re-check tradeoffs and simpler designs
  -> approval
  -> implementation (skills/codebase-creation for new codebases)
  -> unit + integration tests per functional use case
  -> ponytail + thermo-nuclear code-quality passes
```

### Bugfix pipeline (dev-bugfix-workflow skill):
```
reproduce defect (run code, capture error; ask for context if cannot reproduce, max 3 attempts)
  -> write bugfix.md from template (current/expected/unchanged behavior, constraints)
  -> graphify (find root cause via code graph, when codebase exists)
  -> root cause analysis (cite graph)
  -> implement fix (smallest change)
  -> 3 test types (reproduction, fix validation, regression)
  -> review gates (same as features)
  -> approval
  -> post-fix passes (ponytail, thermo-nuclear)
  -> document (commit hash, blast radius, follow-up)
```

**Note:** The bugfix workflow may invoke spec-writer during the "write bugfix.md"
stage if the bug requires a full spec (requirements/design/tasks) rather than
just bugfix.md.

Markdown artifacts are the contract between stages; each stage reads and writes
files under `.kiro/specs/<spec-name>/` plus repo-level `templates/`, `skills/`,
`agents/`, `scripts/`, `docs/`, `tests/`.

## 3. Components
| Component | Responsibility |
|---|---|
| `templates/*.tpl` | the fixed artifact shape: requirements (EARS), design (with `## Tradeoffs`), tasks, bugfix (defect, fix, unchanged behavior) |
| `skills/spec-writer/SKILL.md` | Feature spec pipeline instructions: research, graphify, write requirements/design/tasks, review gates, implement. 8 stages. |
| `skills/dev-bugfix-workflow/SKILL.md` | Bugfix pipeline instructions: reproduce defect, write bugfix.md, find root cause via graph, implement fix with 3 test types (reproduction, fix validation, regression), run review gates, document blast radius. 10 stages. May invoke spec-writer if the bug needs a full spec. |
| `skills/codebase-creation/SKILL.md` | scaffolding rules for new codebases created from approved tasks |
| `agents/superbuilder.json` | main agent definition: determines bug vs feature by reading user's words, then loads dev-bugfix-workflow or spec-writer |
| `agents/sr-engineer.json` | senior-engineer reviewer agent definition for the review gate |
| `scripts/graphify_runner.py` | thin runner: locates and invokes the graphify CLI (`graphify update <root> --force`) and returns the graph.json path |
| `.deps/` (gitignored) | clones of every external source named in `scripts/fetch-deps.sh`: graphify, the ponytail suite, the thermo-nuclear skills, the Matt Pocock skills used here, asd-ste100, and the AWS Agent Toolkit context |
| `scripts/fetch-deps.sh` | one command that clones or `git pull`s every external source into gitignored `.deps/`, syncs used skills into the crew skills store, and installs the graphify CLI (PyPI `graphifyy`) |
| `docs/aws-context.md` | AWS Agent Toolkit MCP context and prescriptive-guidance links |
| `docs/adr/` | decision records backing the design's tradeoff entries |
| `GLOSSARY.md`, `AGENTS.md` | shared vocabulary and agent operating rules |
| `tests/` | unit and integration coverage for `graphify_runner.py` |

## 4. Data flow
1. Research output lands in the spec session context with source URLs/paths.
2. `graphify_runner.py` emits `graphify-out/graph.json` (plus graph.html and
   GRAPH_REPORT.md) inside the mapped root; specs cite the report and query the
   graph instead of grepping.
3. Templates are instantiated into `.kiro/specs/<name>/{requirements,design,tasks}.md`.
4. Review comments are appended to the design's `## Review log` before approval.
5. Approved tasks drive implementation; test commands live in each task.

## 5. Error and edge behavior
- Missing codebase path: graphify stage is skipped and the design records that.
- Unanswered follow-up: the recorded default is used and named in the spec.
- Review disagreement: the human's ruling wins; the design records it as an ADR.

## 6. Testing strategy
- Unit: the runner helpers (command build, output path, binary location fallback)
  tested in tests/unit/test_graphify_runner.py.
- Integration: run the graphify CLI through the runner over a fixture tree,
  asserting graph.json exists and carries nodes (tests/integration).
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
| T7 | Separate bugfix workflow skill (dev-bugfix-workflow) | bugfix steps embedded in spec-writer skill | bugfix has its own 10-stage process (reproduce with retry limit, root cause, 3 test types, blast radius documentation); keeping it in spec-writer would mix two workflows; agent routes to the appropriate skill by reading user's words for bug vs feature signals |

Simpler-design check (thermo-nuclear style, applied at design time): no layer,
queue or abstraction exists in this design that the pipeline does not already
need; stages are plain files, one installed engine behind a thin runner, and
one fetch script for external sources.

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
