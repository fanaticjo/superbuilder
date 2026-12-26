# Design — ui-agent

## 1. System overview
`ui-agent` is a second custom agent. The superbuilder agent starts it at UI
stages of `dev-bugfix-workflow`. The agent reads one repo-authored skill,
`ui-design`, which holds the lens map, the stage procedures and the framework
rule. The 11 third-party skills are fetched by `scripts/fetch-deps.sh` and are
never copied into this repository (ADR-0003, ADR-0004).

## 2. Pipeline / architecture

```mermaid
flowchart TD
    R[Research: UI task?] -->|yes| G[Graph and spec-writer]
    G --> M[ui-agent: UI design section + clickable mockup]
    M --> RV[UI review gate: lean-ux, steve-jobs-design-review,<br/>ui-ux-pro-max, impeccable critique + audit + polish]
    RV --> A[Other automated gates]
    A --> H{Human reviews spec + mockup}
    H -->|comments| M
    H -->|approved| I[ui-agent implements one UI slice]
    I --> RS[UI review on running screen]
    RS --> P[Post-implementation passes and PR]
```

Lens map (owned by `ui-design`):

| Goal | Skills | Used at |
|---|---|---|
| Looks | `refactoring-ui`, `web-typography` | mockup, implement |
| Ease of use | `ux-heuristics`, `design-everyday-things`, `apple-design` | mockup, implement |
| Stand out | `microinteractions` (all screens), `top-design` (named showpiece surfaces only) | mockup, implement |
| Review | `lean-ux`, `steve-jobs-design-review`, `ui-ux-pro-max`, `impeccable` | review gate, screen review |

`top-design` states its own scope: showpiece sites. Its description sends
everyday product UI to `refactoring-ui`. The lens map keeps that boundary.

## 3. Components
| Component | Responsibility |
|---|---|
| `scripts/fetch-deps.sh` | Clone five repos, sync 11 skills, sync `ui-design` |
| `skills/ui-design/SKILL.md` | Lens map, stage procedures, framework rule, impeccable recipe |
| `agents/ui-agent.json` | UI agent prompt, tool list, skill resources |
| `scripts/install.sh` | Install `superbuilder.json` and `ui-agent.json` |
| `skills/dev-bugfix-workflow/SKILL.md` | UI branch: when to call `ui-agent` |
| `agents/superbuilder.json` | Routing sentence and `spawn_run` use for UI stages |
| `docs/adr/0017-ui-agent-and-framework-default.md` | Decision record |

## 4. Data flow
1. Research marks the task UI. Signals: screen, page, component, layout, form,
   style, mockup, accessibility, responsive.
2. After `spec-writer`, the workflow starts `ui-agent` with stage `mockup`. It
   writes `## UI design` in `design.md` (users, flows, states, component
   framework, tokens) and a clickable mockup under `.kiro/specs/<name>/mockup/`.
3. The UI review gate runs. Findings are applied, then the gate re-runs.
4. The human reviews the spec and the mockup. Comments loop to step 2.
5. After approval, `ui-agent` stage `implement` builds one UI slice per PR.
6. Stage `screen-review` opens the running screen with the browser tool, then
   runs impeccable `critique`, `audit`, `polish` and the lens reviews.

Impeccable recipe (from its `critique.md`): `critique` runs two isolated
assessments, a design review and a detector plus browser run, and writes one
report. It needs a sub-agent tool, else the report opens with
`⚠ DEGRADED: single-context (<reason>)`. The launcher downloads its binary on
first use and verifies it against `engine-checksums.txt`. If it fails after one
try, the review proceeds without it and records the failure. The download is a
supply-chain step; ADR-0017 records it.

## 5. Error and edge behavior
- Skill missing from the store: `ui-agent` runs `sh scripts/fetch-deps.sh`,
  retries once, then reports the missing skill and continues with the others.
- Source repo unreachable: `fetch-deps.sh` already stops on a failed clone. A
  stale clone stays usable.
- Two lenses disagree (for example `top-design` against `ux-heuristics`):
  ease of use wins on operate screens. The report names the conflict.
- Non-web UI (native, terminal): `ui-design` says which lenses apply
  (`apple-design`, `impeccable` native mode) and skips framework rules.
- Impeccable and Cloudscape conflict on custom styling: keep the component
  framework's tokens. Express personality through layout, copy, empty states
  and motion, not through restyled components.

- Skill lists live in three places: `fetch-deps.sh`, `ui-design` and the agent
  `resources`. A contract test reads all three and fails on any difference.
- Third-party skills follow `main` of each source repo, as the existing
  dependencies do (ADR-0004). A changed upstream skill changes agent behavior.
  ADR-0017 records this as an accepted risk. Pinning by commit is a later task.
- `ui-agent` gets file, shell, web and browser tools. It does not get
  `spawn_run`, so it cannot start more agents.

## 6. Testing strategy
- Unit: `tests/test_ui_agent_contract.sh` checks `fetch-deps.sh` lists the five
  repos and 11 skill paths, `ui-design` names all 11 skills, and the agent JSON
  is valid with matching `skill://` resources.
- Integration (needs network, runs when `RUN_NETWORK=1`): run
  `sh scripts/fetch-deps.sh --skills-only` with `KIROCREW_SKILLS` set to a temp
  dir. Assert all 12 skill folders exist there. A second integration test runs
  `sh scripts/install.sh --repo-skills-only` with temp `KIRO_AGENTS_DIR` and
  asserts both agent files exist.
- Functional use case: in a temp workspace, a task "add a settings page" is
  classified as UI, and the workflow text routes it to the mockup stage before
  the approval stage. Checked by a contract test on the workflow file order.

## 7. Tradeoffs
| # | Choice | Alternatives considered | Why this wins here |
|---|---|---|---|
| T1 | Separate `ui-agent` plus one `ui-design` skill | Add all 11 skills to `superbuilder`; one skill only, no agent | The agent keeps UI prompt text and 11 skill resources out of every non-UI run. A skill alone cannot hold a tool list or run in parallel. |
| T2 | Fetch third-party skills at install | Copy into repo | Repo rule (ADR-0003). Updates come from `git pull`. Licences are MIT and Apache-2.0, so a later copy stays legal. |
| T3 | Use impeccable for review only | Use it to author too | The user asked for review. Its author mode forces a new visual world, which conflicts with a component framework and with approved mockups. |
| T4 | Mockup before spec approval | Mockup after approval | Standing user preference. Changes are cheap before code exists. |
| T5 | Default framework: Cloudscape for React, change by a Tradeoffs row | Material UI, Ant Design, Radix plus Tailwind, no framework | Fits data-dense app and admin UIs. Ships accessibility, a table, form and collection set and design tokens. Apache-2.0. Weak fit: marketing sites, consumer brand work, non-React stacks. Those cases change the default with a stated reason. |
| T6 | `top-design` only on named showpiece surfaces | Apply everywhere | Its own description limits it to showpiece sites. |
| T7 | `install.sh` loops over two named agents | Add a second install script; install every file in `agents/` | One command stays one command (ADR-0011). `sr-engineer` keeps its current install path. |

Simpler-design check: skip the agent and add a UI section to the workflow only.
Rejected: UI stages need a tool list, parallel review and skills that a
non-UI run should not load. The skill-only core (`ui-design`) is the part that
cannot be dropped, and it is kept small.

## 8. Review log
- grill-with-docs (in-session, 2026-12-24): added glossary terms (UI task,
  lens, mockup, UI review gate) to slice T5. Questions answered: why a second
  agent (T1), why not author with impeccable (T3), what if skills disagree (§5).
- sr-engineer (in-session): flagged the binary download in impeccable and
  unpinned upstream skills. Added the checksum note, the accepted-risk note and
  the tool limit for `ui-agent` (§4, §5).
- design-quality-review (in-session): flagged the skill list repeated in three
  files. Kept the three files, added one contract test that compares them (§5).
- ponytail (in-session): kept the agent because of the tool list and context
  cost. Skipped: commit pinning, CI network test, native mockups.
- asd-ste100 (in-session): rewrote the `top-design` criterion in US-2 so it has
  one reading. Replaced "same skills" wording with named skills.
