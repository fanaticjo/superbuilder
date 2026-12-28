<h1 align="center">superbuilder</h1>

<p align="center">
  <b>An autonomous development agent that engineers from a code graph, not from a prompt.</b><br />
  Give it a feature or a bug. It researches, maps your code, writes the spec, designs the UI,
  builds it in small pull requests, and has a panel of reviewers check every step.
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#what-it-does">What it does</a> ·
  <a href="#graph-first-not-prompt-first">Graph first</a> ·
  <a href="#how-a-task-ships">How a task ships</a> ·
  <a href="#ui-work">UI work</a> ·
  <a href="#review-agents">Reviewers</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Kiro%20Crew-agent-blue" alt="Kiro Crew agent" />
  <img src="https://img.shields.io/badge/Agent%20Skills-compatible-2563eb" alt="Agent Skills compatible" />
  <img src="https://img.shields.io/badge/delivery-pull%20requests%20only-brightgreen" alt="Delivery: pull requests only" />
  <img src="https://img.shields.io/badge/license-MIT-yellow" alt="MIT license" />
  <img src="https://img.shields.io/badge/PR%20size-%E2%89%A4300%20lines-orange" alt="PR size at most 300 lines" />
</p>

**superbuilder is an autonomous agent for Kiro Crew.** Hand it a development task or a bug and it runs the whole job: intake, research, a code graph of your repository, a reviewed spec, a clickable UI mockup when the task has a screen, implementation with tests, and a stack of small pull requests. It never pushes to `main`.

What you get:

- **A spec before code.** `requirements.md`, `design.md` and `tasks.md` for features, `bugfix.md` for bugs, all written from templates in this repo.
- **Decisions grounded in a graph.** The agent builds a knowledge graph of your codebase first, then cites graph nodes, call paths and files in the spec and in the root cause.
- **One workflow, two task types.** Bugs and features share the same research, review, implementation and delivery. Bugs add reproduction and root-cause analysis.
- **UI that is designed, then built.** A separate `ui-agent` makes a clickable mockup, reviews it, builds the screens and reviews them again, without waiting for you.
- **Reviewers that run on every PR.** Spec gates run before you read the spec. A review bundle runs on the actual diff of every pull request.
- **Small, reviewable pull requests.** Target 200 changed lines, hard cap 300, tests included. One squashed commit each, always targeting `main`.

## See it in action

![superbuilder demo: task, graph, five review gates, small pull request](assets/demo/superbuilder-pixel.gif)

Full videos with sound: [pixel-art cut](assets/demo/superbuilder-pixel.mp4) · [plain landscape](assets/demo/superbuilder.mp4) · [plain vertical](assets/demo/superbuilder-vertical.mp4). Music: Sascha Ende, [ende.app](https://ende.app) (CC BY 4.0).

## What it does

<table>
<tr>
<td width="50%" valign="top">

### Build a feature

```text
"Add shareable task links to the app"
```

Intake, research, graph, `requirements.md`, `design.md` (with tradeoffs and diagrams), `tasks.md`, review gates, your approval, then one PR per slice with unit and integration tests.

</td>
<td width="50%" valign="top">

### Fix a bug

```text
"Saving a note twice duplicates it"
```

Reproduce first. Build the graph. Find the root cause and cite it. Write `bugfix.md` (current, expected and unchanged behavior). Fix with three kinds of test: reproduction, fix validation and regression.

</td>
</tr>
</table>

## Graph first, not prompt first

A prompt-driven agent reads whatever fits in its context and guesses the rest. superbuilder builds a graph of the repository before it writes a single spec line, with the [graphify](https://github.com/Graphify-Labs/graphify) engine.

```mermaid
flowchart LR
    Repo[(Your repo)] --> G[graphify]
    G --> R[GRAPH_REPORT.md]
    G --> J[graph.json]
    R --> Spec[Spec and root cause]
    J --> Spec
    Spec -->|cites nodes, call paths, files| Review[Review gates]
```

| Prompt-based agent | superbuilder |
|---|---|
| Guesses which files matter | Queries the graph for the files and call paths that matter |
| Root cause is a plausible story | Root cause cites graph nodes and lines |
| Spec rests on the chat | Spec rests on the graph, the research notes and the knowledge base you supplied |

When no graph is available, the agent says so and cites the reproduction and the supplied sources instead.

## How a task ships

```mermaid
flowchart TD
    A[Fresh clone of your repo] --> B[Task intake]
    B --> C[Classify: bug or feature]
    C --> D[Research]
    D --> G{Bug?}
    G -->|yes| H[Reproduce]
    G -->|no| F
    H --> F[Graph context]
    F --> R{Bug?}
    R -->|yes| RC[Root cause]
    R -->|no| I
    RC --> I[spec-writer writes the spec]
    I --> U{UI task?}
    U -->|yes| M[Clickable mockup]
    U -->|no| J
    M --> J[Automated review gates]
    J --> K[Your approval]
    K --> L[Implement one slice at a time]
    L --> N[Per-PR review bundle]
    N --> O[Pull request to main]
```

1. **Fresh clone.** Every task and every PR starts from a new clone. No stale checkout.
2. **Intake.** It asks for the task, the codebase and any knowledge base, then classifies the work.
3. **Research and graph.** Sources are recorded. Bugs are reproduced first. The code graph is built before any spec, and bugs get a root cause.
4. **Spec.** `spec-writer` writes the artifacts and nothing else. Designs carry tradeoffs, an ER diagram and C4 diagrams.
5. **Gates, then you.** Five automated reviews run and their findings are applied before you see the spec. Your comments trigger another pass.
6. **Slices.** Each slice is a PR of at most 300 changed lines with its tests, rebased on the latest `main`.
7. **Delivery.** Feature branch, one squashed commit, PR to `main`. Review fixes are folded into that commit and force-pushed with lease.

## UI work

The `ui-agent` runs four stages for any task that changes what a person sees: **mockup**, **review gate**, **implement**, **screen review**. It applies one set of lenses to every screen.

| Goal | Skills |
|---|---|
| Looks | `refactoring-ui`, `web-typography` |
| Ease of use | `ux-heuristics`, `design-everyday-things`, `apple-design` |
| Stand out | `microinteractions`, `top-design` for named showpiece screens |
| Review | `lean-ux`, `steve-jobs-design-review`, `ui-ux-pro-max`, `impeccable` |

The agent runs the critique, the audit and the fixes itself, tests each viewport and state with Playwright, and reports. You approve the mockup.

## Review agents

| Reviewer | Looks for | Runs on |
|---|---|---|
| `sr-engineer` | Untestable requirements, strawman tradeoffs, tasks without requirements, test claims without a command | Spec, PR diff |
| `grill-with-docs` | Gaps and contradictions in the plan, recorded in ADRs and the glossary | Spec |
| `design-quality-review` | Refactoring smells, pattern fit, duplicated contracts, magic values, missing native platform APIs | Spec, PR diff |
| `ponytail-review` | Correctness, safety, load, untested risk, lines that are not needed | Spec, PR diff |
| `thermo-nuclear-review` | Bugs, breaking changes and security issues on the branch | PR diff |
| `thermo-nuclear-code-quality-review` | Abstraction quality, giant files, growing condition chains | PR diff |
| `asd-ste100` | Ambiguous wording in specs and agent text | Spec |
| `impeccable` and the UI lenses | Design health and accessibility of screens | Mockup, screens |

Reviewers run before you do. Findings are applied, the affected review runs again, and every verdict goes into the spec's `## Review log` or the PR.

## Install

You need Kiro Crew, `git`, `python3` and `gh`.

```bash
git clone https://github.com/fanaticjo/superbuilder.git
cd superbuilder
sh scripts/install.sh
kiro-cli chat --agent superbuilder
```

`install.sh` clones the external skills into `.deps/`, syncs them and the repo's own skills into `~/.kiro/crew/skills/`, installs the graphify CLI, and installs `superbuilder` and `ui-agent` into `~/.kiro/agents/`. An existing agent file is backed up first. See [`INSTALL.md`](INSTALL.md) for dashboard setup, troubleshooting and team onboarding.

**Your first task:** start the agent and say what you want, for example "Fix: sign-out leaves the session cookie behind". You do not need to name a skill.

## Commands

```zsh
sh scripts/install.sh                    # dependencies, skills and agents
sh scripts/fetch-deps.sh                 # refresh dependencies and skills only
python3 scripts/graphify_runner.py .     # build graphify-out/ for this repo
python3 scripts/pr_budget.py main        # check changed lines, tests included
python3 -m pytest                        # unit and integration tests
bash tests/test_agent_definition.sh      # agent and workflow contract checks
```

## Working rules

- Fresh clone per task and per PR. Never push to `main`; PRs target `main`.
- One squashed commit per PR, at most 300 changed lines, tests included.
- Every automated review runs before approval. Human comments trigger another pass.

<details>
<summary><b>Repo map</b></summary>
<br />

| Path | Holds |
|---|---|
| `agents/superbuilder.json` | Main agent: fresh clone, intake, routing, PR delivery, durable memory |
| `agents/ui-agent.json` | UI agent: mockup, review gate, implement, screen review |
| `agents/sr-engineer.json` | Senior-engineer reviewer for specs and diffs |
| `skills/dev-bugfix-workflow/` | The complete workflow for features and bugs |
| `skills/spec-writer/` | Writes spec artifacts from templates, nothing else |
| `skills/ui-design/` | Lens map, UI stage procedures, framework default |
| `skills/design-quality-review/` | Design and refactoring review |
| `skills/codebase-creation/` | Scaffolds a new codebase from approved tasks |
| `skills/aws-emulator-testing/` | Tests AWS code and CDK on AWS Emulator before real AWS |
| `templates/` | Requirements, design, tasks and bugfix templates |
| `scripts/` | `install.sh`, `fetch-deps.sh`, `graphify_runner.py`, `pr_budget.py` |
| `docs/adr/` | Decision records behind each design tradeoff |
| `.kiro/specs/` | The specs of superbuilder and ui-agent themselves |

</details>

<details>
<summary><b>External sources</b></summary>
<br />

Nothing third-party is copied into this repo. `scripts/fetch-deps.sh` clones each source into the gitignored `.deps/`: graphify, ponytail, the thermo-nuclear reviews, Matt Pocock's skills, asd-ste100, the AWS Agent Toolkit and the UI skills (refactoring-ui, wondelai, apple-design, ui-ux-pro-max, impeccable). Re-run it to refresh.


</details>

## License

MIT. See [LICENSE](LICENSE).
