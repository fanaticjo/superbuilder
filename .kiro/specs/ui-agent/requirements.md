# Requirements — ui-agent

## 0. Task context
- Task: Add a UI agent to superbuilder. It uses named design skills for looks,
  ease, standing out and review. The dev-bugfix-workflow calls it for every UI
  task, including the clickable mockup before spec approval.
- Task type: development task
- Existing codebase: `/Users/biswajit/.kiro/crew/workspace/superbuilder`
  (origin `fanaticjo/superbuilder`)
- Repository name: superbuilder (existing)
- Fresh clone: `/Users/biswajit/.kiro/crew/workspace/clones/superbuilder-ui-agent`
- Knowledge base/reference documents: none. Research sources are the skill
  repositories named by the user, read on 2026-12-24:
  - https://github.com/jaywilburn/refactoring-ui-skill
  - https://github.com/wondelai/skills (web-typography, ux-heuristics,
    design-everyday-things, microinteractions, top-design, lean-ux,
    steve-jobs-design-review)
  - https://github.com/dickwu/apple-design-skill
  - https://github.com/nextlevelbuilder/ui-ux-pro-max-skill
  - https://github.com/pbakaus/impeccable

## 1. User stories and acceptance criteria (EARS)

### US-1 Install the design skills
- Story: As the owner, I want one command to install every UI skill so that
  the UI agent never needs hand-copied folders.
- WHEN `sh scripts/fetch-deps.sh` runs THEN the system SHALL install these 12
  skills into the skills store: `refactoring-ui`, `web-typography`,
  `ux-heuristics`, `design-everyday-things`, `apple-design`, `microinteractions`,
  `top-design`, `lean-ux`, `steve-jobs-design-review`, `ui-ux-pro-max`,
  `impeccable` and the repo-authored `ui-design`.
- WHEN a source repository is already cloned THEN the system SHALL update it
  with a fast-forward pull.
- The system SHALL NOT copy third-party skill files into this repository.

### US-2 One lens per design goal
- Story: As a user, I want each design goal to use fixed skills so that UI work
  is consistent.
- The `ui-design` skill SHALL map four goals to skills:
  - Looks: `refactoring-ui`, `web-typography`.
  - Ease of use: `ux-heuristics`, `design-everyday-things`, `apple-design`.
  - Stand out: `microinteractions`, `top-design`.
  - Review: `lean-ux`, `steve-jobs-design-review`, `ui-ux-pro-max`, `impeccable`.
- The system SHALL apply `top-design` only to a surface the spec names as a
  showpiece. The system SHALL apply `microinteractions` to every screen.

### US-3 UI agent
- Story: As the owner, I want a separate UI agent so that design work has its
  own instructions and skill set.
- WHEN `sh scripts/install.sh` runs THEN the system SHALL install the agent
  `ui-agent` next to `superbuilder`, with a backup of any changed file.
- WHEN the superbuilder agent reaches a UI stage THEN it SHALL start `ui-agent`
  with the task, the spec path and the stage name. IF no sub-agent can start
  THEN it SHALL run the same stage in its own session and record
  `run in-session`.

### US-4 UI work inside the workflow
- Story: As a user, I want the mockup and UI reviews in the normal flow so that
  I approve the look before any build.
- WHEN a task changes what a person sees or does on a screen THEN the workflow
  SHALL mark it a UI task after research.
- WHEN a UI task has a written spec THEN the workflow SHALL produce a clickable
  mockup and a UI design section in `design.md`, and SHALL run the UI review
  gate, before human approval.
- WHEN the human comments on the mockup THEN the workflow SHALL change the
  mockup, re-run the UI review gate and re-run every gate the change affects.
- WHEN the human approves THEN the UI agent SHALL implement UI slices using the
  approved mockup and the lens skills in `ui-design`.
- WHEN a UI slice is implemented THEN the workflow SHALL run the UI review on
  the running screen before the post-implementation passes.
- A UI bug fix SHALL use the same UI review on the changed screen and carry the
  three bug test types.

### US-5 Component framework choice
- Story: As the owner, I want one default component framework, changed only for
  a stated reason.
- WHEN a project has a UI THEN the design SHALL name the component framework.
  The default SHALL be the framework recorded in ADR-0017.
- WHEN the design picks another framework THEN it SHALL add a `## Tradeoffs`
  row that names the default as an alternative and gives the project reasons.
  The UI review gate SHALL check that row.

### US-6 Impeccable review
- Story: As a user, I want an independent design critique so that review is not
  only the author's opinion.
- WHEN the UI review gate runs on a mockup or screen THEN the system SHALL run
  the impeccable `critique` and `audit` commands, and SHALL run `polish` last.
- IF impeccable cannot run THEN the report SHALL start with a degraded-run line
  that names the reason.

## 2. Non-goals
- Writing the product UI for any specific project.
- Replacing `design-quality-review`, which checks code structure.
- Vendoring third-party skill files.
- Using impeccable to author new designs. Authoring uses the lens skills.

## 3. Open questions
- Name of the agent. Default: `ui-agent`.
- Mockup format. Default: a static, clickable page the user opens in a browser,
  built with the project's chosen component framework, kept outside the product
  source tree until approval.
