---
name: ui-design
description: Run UI work for a task that changes what a person sees or does on a screen. Maps four design goals (looks, ease of use, standing out, review) to named skills, and gives the procedure for four stages: mockup, UI review gate, implement and screen review. Sets the default component framework and the rule for changing it. Used by ui-agent and by dev-bugfix-workflow for every UI task.
triggers: ui task, screen, page, component, layout, mockup, frontend, design review, typography, accessibility, responsive
inject_on_trigger: false
---

# UI design (superbuilder)

This skill holds the lens map and the stage procedures for UI work.
`dev-bugfix-workflow` decides when a stage runs. `ui-agent` runs the stage.
The third-party skills below are installed by `scripts/fetch-deps.sh`. If one
is missing, run `sh scripts/fetch-deps.sh --skills-only`, retry once, then name
the missing skill in the report and continue with the others.

## Lens map

| Goal | Skills | Stages |
|---|---|---|
| Looks | `refactoring-ui`, `web-typography` | mockup, implement |
| Ease of use | `ux-heuristics`, `design-everyday-things`, `apple-design` | mockup, implement |
| Stand out | `microinteractions` (every screen), `top-design` (only a surface the spec names as a showpiece) | mockup, implement |
| Review | `lean-ux`, `steve-jobs-design-review`, `ui-ux-pro-max`, `impeccable` | review gate, screen review |

Read each skill before you apply it. Apply every skill of the goal to the
screen. When two lenses disagree, ease of use wins on operate screens
(dashboards, forms, tables). Name the conflict in the report.

`apple-design` applies to Apple platforms and to any screen that follows Apple
guidelines. On other platforms, use it only for its accessibility, typography
and layout checks.

## Component framework

- Default: Cloudscape for React. Use its components and design tokens.
- Keep the framework's tokens. Do not restyle its components. Show personality
  through layout, copy, empty states and motion.
- Change the default only with a `## Tradeoffs` row in `design.md` that names
  Cloudscape as an alternative and gives the project reasons.
- Cloudscape fits data-dense apps, consoles and admin screens in React.
  It fits poorly for marketing sites, consumer brand work and non-React stacks.
  Compare alternatives on those merits for the current product.

## Stage: mockup

Input: the written spec, the task and the research notes.

1. Write `## UI design` in `design.md`: users, tasks, screen list, states
   (empty, loading, error, full), component framework, type scale and spacing.
2. Build a clickable mockup in `.kiro/specs/<name>/mockup/`. It runs in a
   browser from static files, uses the chosen framework and has fake data.
   Cover each flow in the spec and every state in the screen list.
3. Apply the Looks, Ease of use and Stand out lenses. Record which skill drove
   each decision in one line.
4. Return the mockup path and the open questions. Do not ask for approval.

## Stage: review gate

Run on the mockup before human review. Run once more after each change.

1. Read `lean-ux`, `steve-jobs-design-review` and `ui-ux-pro-max`. Write a
   finding list: problem, screen, skill, smallest fix.
2. Check the framework row in `design.md` (see Component framework).
3. Run impeccable (see below) on the mockup.
4. Apply accepted findings. Append every verdict to the spec's `## Review log`.

## Stage: implement

Input: the approved spec and mockup. Build one UI slice per PR. Use the same
lenses as the mockup stage. Keep each PR at 300 changed lines or fewer,
including tests. Every screen state in the slice has a test. Check that the
slice matches the mockup.

## Stage: screen review

Run on the running screen after a slice or a UI bug fix.

1. Start the app in the background. Record how to stop it. Open it with the
   Playwright MCP. If it is not available, use the Playwright library with the
   installed Chrome and say so.
2. Check at 390 px and 1280 px wide: keyboard path, focus, contrast, empty and
   error states.
3. Run impeccable (see below), then the review gate lenses.
4. Stop the app before you report.

## Impeccable

Use it for review only, not to author a design. Its skill folder is
`~/.kiro/crew/skills/impeccable`.

1. Run `"<skill-folder>/scripts/impeccable" context` once per session, from
   the project root.
2. Read `reference/critique.md`, then run `critique` on the target. It runs
   two isolated assessments: a design review and a detector run. It needs a
   sub-agent tool. Without one, the report opens with
   `⚠ DEGRADED: single-context (<reason>)`.
3. Read `reference/audit.md`, then run `audit` (accessibility, performance,
   responsive checks).
4. Run `polish` last, on the findings you accept.
5. Single-quote every target path or URL in a command. The launcher downloads a
   checksummed binary on first use. If it fails once after a retry, record the failure and
   go on without it.

## Review rules: the agent does the review, not the user

- Run every review step yourself: the lens review, impeccable `critique`, `audit`
  and `polish`, and the browser checks. If no sub-agent tool exists, run
  `critique` in one session and mark it `⚠ DEGRADED`. A degraded run is still a
  run. Never leave a review for the user.
- Skip impeccable's "Ask the User" and "Recommended Actions" steps. You own the
  fix list.
- Apply every accepted finding. Re-run the checks that failed. Repeat until
  they pass or a finding is accepted with a reason.
- Test every state and viewport the screens have before you report: desktop and
  phone width (390 px), the navigation drawer, list, board, task panel, empty
  and error states. List what you did not test and why. Do not offer it as a
  choice.
- The only human step is approval of the mockup. Report done work as a
  statement. Ask a question only when you need a decision that you cannot read,
  run or infer.

## Report

End each stage with: stage name, skills read, findings with their fix,
conflicts between lenses, and any skipped step with its reason. Use one
reading per sentence.
