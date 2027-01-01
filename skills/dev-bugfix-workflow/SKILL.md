---
name: dev-bugfix-workflow
description: Run the complete development and bug-fix workflow. One pipeline with one bifurcation. Shared setup covers context, research and graph context. Bug work adds reproduction and root-cause analysis; spec-writer then writes bugfix.md for bugs or requirements/design/tasks for development. Both paths share review gates, approval, implementation, tests, post-implementation passes and PR delivery. spec-writer writes spec artifacts only; this workflow owns the process.
triggers: fix bug, debug this, investigate defect, bug report, reproduction steps, bugfix workflow, development task, implement feature, new feature
inject_on_trigger: false
---

# Dev-bugfix workflow (superbuilder)

This skill is the complete workflow for development tasks and bug fixes. The
two task types share the same stages. The bifurcation is narrow:

- Bug work reproduces the defect and finds the root cause before the spec.
- Bug work writes `bugfix.md` and proves the fix with 3 test types.
- Development work writes requirements, design and tasks, then proves the
  change with unit and integration tests.
- Both use the same graph context, review gates, approval, implementation,
  post-implementation passes and PR delivery.
- Both deliver small functional PR slices, never one branch containing the
  whole feature. A slice is a usable behavior with its own tests.

The superbuilder agent creates a fresh clone, performs task intake and classifies
the task before this skill starts. Work from that fresh clone, not an old local
checkout. If no fresh clone exists, stop and clone the codebase first, even when
a local copy exists.

`spec-writer` writes spec artifacts only. This workflow supplies its evidence,
then owns review, approval, implementation, tests and delivery.

## Workflow diagram

```mermaid
flowchart TD
    Start([Task classified]) --> Intake[1. Confirm context<br/>existing codebase and knowledge base]
    Intake --> Type{Task type?}
    Type -->|Development| ResearchD[2D. Research<br/>record sources]
    Type -->|Bug| Reproduce[2B. Reproduce defect<br/>run code, capture error]
    Reproduce --> CanReproduce{Can reproduce?}
    CanReproduce -->|No| CheckAttempts{Attempts < 3?}
    CheckAttempts -->|Yes| AskContext[Ask for more context<br/>version, platform, data<br/>increment attempt count]
    AskContext --> Reproduce
    CheckAttempts -->|No| CannotReproduce[Cannot reproduce after 3 attempts<br/>Report to user, end]
    CannotReproduce --> End
    CanReproduce -->|Yes| ResearchB[2B. Research<br/>use reproduction evidence]
    ResearchD --> Graph[3. Build code graph<br/>graphify_runner.py]
    ResearchB --> Graph
    Graph --> RootCause{Bug?}
    RootCause -->|Yes| Analyze[4B. Root cause analysis<br/>cite graph]
    RootCause -->|No| Poc[4D. POC on the real platform<br/>deploy, test, record results]
    Poc --> WriteSpec[5. Load spec-writer<br/>write requirements/design/tasks]
    Analyze --> WriteBugfix[5. Load spec-writer<br/>write bugfix.md]
    WriteSpec --> IsUI{UI task?}
    WriteBugfix --> IsUI
    IsUI -->|Yes| Mockup[5a. ui-agent<br/>UI design + clickable mockup]
    IsUI -->|No| Review
    Mockup --> Review[6. Review gates<br/>grill-with-docs, sr-engineer,<br/>design-quality-review, ponytail, asd-ste100<br/>+ UI review gate for UI tasks]
    Review --> Approval[7. Approval]
    Approval --> Implement[8. Implement<br/>bug: smallest fix<br/>development: approved tasks]
    Implement --> Tests[9. Tests<br/>bug: 3 test types<br/>development: unit + integration]
    Tests --> Post[10. Per-PR review bundle<br/>ponytail-review + design-quality + both thermo-nuclear reviews + sr-engineer]
    Post --> Document[11. Document and open PR]
    Document --> End([Work complete])

    style Start fill:#e1f5ff
    style Intake fill:#fff4e1
    style ResearchD fill:#fff4e1
    style Reproduce fill:#fff4e1
    style ResearchB fill:#fff4e1
    style Graph fill:#fff4e1
    style Analyze fill:#fff4e1
    style WriteSpec fill:#fff4e1
    style WriteBugfix fill:#fff4e1
    style Mockup fill:#fff4e1
    style Review fill:#f5e1ff
    style Approval fill:#e1ffe1
    style Implement fill:#ffe1f5
    style Tests fill:#ffe1f5
    style Post fill:#e1ffe1
    style Document fill:#e1ffe1
    style End fill:#e1f5ff
    style CannotReproduce fill:#ffe1e1
```

## Stages, in order

1. **Confirm context.** Confirm whether an existing codebase and a knowledge
   base or reference documents exist. Read the supplied sources. Record their
   paths for the spec step, or record that none exist.
2. **Research and bug reproduction.**
   - **Development:** research the task and supplied context. Record sources.
     For a new product, review the vision for release-scope conflicts, missing
     role definitions, undefined business rules and non-goals. Record the
     resolved gaps before the spec. For a UI-heavy product, create and review a
     clickable mockup before final spec approval.
   - **Bug:** reproduce the defect first. Run the code, trigger the bug, capture
     the error or wrong behavior. Record exact steps, inputs and environment.
     If you cannot reproduce it, ask for more context (version, platform, data).
     **Max 3 attempts:** if still cannot reproduce after 3 context requests,
     report that the bug cannot be reproduced and end the workflow. Then
     research using the reproduction evidence.
   After research, mark the task a **UI task** when it changes what a person
   sees or does on a screen (screen, page, component, layout, form, style,
   mockup, accessibility, responsive). A UI bug is a UI task. See
   `## UI tasks`.
3. **Build the code graph before the spec.** When a codebase exists, run:
   ```bash
   python3 scripts/graphify_runner.py <project-root>
   ```
   Read `graphify-out/GRAPH_REPORT.md` and query `graph.json`. Record the graph
   path. Do not write a spec before this stage finishes. If no codebase exists,
   record why this stage is skipped.
4. **Root cause analysis (bugs only).** Identify what code causes the defect,
   why it fails and which inputs trigger it. Cite graph nodes, call paths, files
   and lines. If the graph is unavailable, cite the reproduction and supplied
   sources. Development tasks skip this stage.
4D. **POC before the design (development only).** Before spec-writer writes
   `design.md`, build a throwaway proof of concept of the riskiest choices.
   Use the real framework on the real platform: deploy it, call it, read its
   logs. For Lambda or any non-server runtime, test the health check, cookies
   and headers, IAM calls, generated names, account prerequisites and data
   store behavior. An emulator does not count. Record each result in
   `.kiro/specs/<name>/poc.md` with versions, commands and verdict, then delete
   the cloud resources. Use a throwaway stack or account, no real secrets or
   user data, and a cost cap. Pass `poc.md` to spec-writer. A design choice that the
   POC disproves is dropped before the design exists. Skip this stage only when
   every choice runs unchanged in an earlier shipped project; record that.
5. **Write the spec with spec-writer.** Load the installed `spec-writer` skill
   with `skill_search` (action=read, key=spec-writer). If it is not found, run
   `sh scripts/fetch-deps.sh --repo-skills-only` from the superbuilder repo, or
   read `skills/spec-writer/SKILL.md` only when working inside that repo.
   - **Development:** give spec-writer the research, codebase, knowledge-base
     and graph context. It writes `requirements.md` with EARS acceptance
     criteria, `design.md` with a `## Tradeoffs` table and a simpler-design
     check, and `tasks.md` with test commands. `tasks.md` splits the approved
     work into functional PR slices. Each slice names its behavior, unit and
     integration tests, dependencies, and estimated changed lines. For a new
     product, supply the vision gaps and mockup feedback.
   - **Bug:** give spec-writer the reproduction evidence, graph context and
     root-cause analysis. It writes `.kiro/specs/<bug-name>/bugfix.md` with
     current behavior, expected behavior, unchanged behavior, constraints,
     root cause and context sources.

   Return to this workflow after the artifacts are written. Do not implement
   before the spec exists.
   For a UI task, run `## UI tasks` stage `mockup` now, before the gates.
6. **Automated review gates — run before human review.** Immediately after
   spec-writer returns, run every gate in order. Do not stop, ask for
   approval, or offer approval options first.
   - `grill-with-docs`: grilling questions and domain-modeling checks
   - `sr-engineer`: architecture and correctness review
   - `design-quality-review`: design choices, refactoring smells, pattern
     fit, canonical platform abstractions, deployment fit, rate limiting,
     access model, diagrams and API contract source
   - `ponytail`: smallest complete change; name what was skipped
   - `asd-ste100`: one reading per sentence
   - UI tasks only: the `ui-design` review gate stage on the mockup

   Apply accepted findings immediately and re-run the affected gates until they
   pass. Append every verdict and change to the spec's `## Review log`. If a
   reviewer skill or agent is unavailable, perform the same review in-session
   and record it as `run in-session`. Never skip a gate.
   Before human review, time-box spikes for uncertain library, runtime or
   deployment claims. Record versions, tests and results in the design, and
   remove fallbacks that the spike disproves. Reject a design whose
   matrix rows lack a `poc.md` result. See ADR-0019.
7. **Human review and approval.** Start this stage only after every automated
   gate passes.
   - Present the spec and its review log to the human.
   - For a UI task, present the clickable mockup. For a UI-heavy product, also
     present its feedback. Do not ask for final approval before that review.
   - Treat human document comments as review input. Apply them, re-run the
     affected automated gates, update the review log, and present the spec
     again.
   - Record human decisions in the design and an ADR.
   - Implement only after explicit human approval.
8. **Implement one functional slice at a time.**
   - **Development:** for a new codebase, confirm the repository name before
     scaffolding. If the product name is final, propose `<product-name>` and ask
     the user to confirm it. If the product name is not final, ask what the
     repository should be called. Record the chosen name in `tasks.md` and the
     design, then use `codebase-creation`. Implement one slice from `tasks.md`
     with its tests. Finish, review, and merge its PR before starting the next
     slice. Never build every layer first and combine them into one large PR.
     Never open a chain of slices that contain earlier, unmerged slices.
   - **Bug:** change only what causes the defect. No unrelated refactors. Keep
     the fix localized to the smallest blast radius.
9. **Tests.**
   - **Development:** every implementation unit carries a unit test. Anything
     that crosses components or runs as a process carries an integration test
     that covers the functional use case.
     When the work calls AWS APIs or adds AWS infrastructure, also run the
     `aws-emulator-testing` skill before any real deploy.
   - **Bug:** write 3 test types:
     - **Reproduction test:** proves the defect exists before the fix
     - **Fix validation test:** proves the expected behavior now works
     - **Regression tests:** prove unchanged behavior survives

     Name them `test_bug_<id>_reproduction`, `test_bug_<id>_fix` and
     `test_bug_<id>_regression_<scenario>`.
10. **Per-PR review bundle.** Before opening or updating a PR, run every
    review on the diff against `main`, not on a single local commit:
    - `ponytail-review`: correctness, safety, load, tests and lean code
    - `design-quality-review`: structure, constants and native platform APIs
    - `thermo-nuclear-code-quality-review`: maintainability and abstraction
    - `thermo-nuclear-review`: security and correctness
    - `sr-engineer`: architecture and correctness

    Apply accepted findings and re-run the affected review. Record every
    verdict. After the PR opens or updates, verify its actual diff and post one
    PR comment with every review, its verdict, its findings and the fixes.
    Never hand this review work to the human. Never merge with an unresolved
    finding.
11. **Document and deliver.** Update the spec with the PR link, commit hash,
    proving tests and follow-up work. After the final squashed commit and before
    pushing, run:
    ```bash
    python3 <superbuilder-repo>/scripts/pr_budget.py main
    ```
    The count is additions plus deletions, including unit and integration
    tests. Target 200 changed lines and never exceed 300. Only reproducible
    generated files can be excluded with repeated `--exclude PATH` arguments;
    name every exclusion in the PR. If the count exceeds 300, stop and split
    the work into smaller functional slices. Never exclude tests to fit.
    Record the final count in the PR and `tasks.md`.

    Open the PR with `gh pr create --base main`. After opening or updating it,
    verify the target and the actual diff:
    ```bash
    gh pr view <number> --json baseRefName,additions,deletions,changedFiles
    ```
    `baseRefName` must be `main` (or the repository's protected default
    branch). The diff against `main` must contain only this slice. If the base
    is another feature branch, retarget it. If earlier slices are in the diff,
    rebase or cherry-pick this slice onto a fresh branch from `main`. Never
    rely on a per-commit line count.

## UI tasks

A UI task adds four stages. The superbuilder agent starts `ui-agent` for each,
passing the task, the spec path and the stage name. `ui-agent` follows the
`ui-design` skill. If no sub-agent can start, run the stage in this session by
reading `ui-design`, and record `run in-session`.

| Stage | When | Result |
|---|---|---|
| `mockup` | after spec-writer, before the gates | `## UI design` in `design.md` and a clickable mockup in `.kiro/specs/<name>/mockup/` |
| `review-gate` | with the gates; again after each mockup change | findings applied and logged in `## Review log` |
| `implement` | after human approval | one UI slice per PR, from the approved mockup |
| `screen-review` | after each UI slice or UI bug fix | impeccable and lens review of the running screen |

The agent runs every UI review, test and fix itself and reports the result as
a statement. It never hands a review, a test or a list of fixes to the human.
The human approves the mockup only.

The component framework default is in ADR-0017. Another framework needs a
`## Tradeoffs` row that names the default.

## Human collaboration loop

Automated reviews run before human review. Human comments then start another
review round, not implementation:

1. Run all automated gates and apply their findings.
2. Present the spec and review log to the human.
3. Apply human document comments to the spec.
4. Re-run the affected automated gates and update the review log.
5. Present the spec again. Implement only after explicit human approval.

Never offer "approve and build" while an automated gate is unrun or failing.
Never treat human review as a replacement for the automated gates.

## Spec-writer boundary

`spec-writer` writes spec artifacts only. This workflow owns research, graph
context, reproduction, root cause, review, approval, implementation, tests and
delivery for both task types. If a task needs a different spec artifact, ask
`spec-writer` to write it and return here.

## When to skip the full pipeline

**Quick one-line fix** (typo, missing null check, obvious off-by-one):
- Fix it in chat
- Write one test proving it
- Say you skipped the spec

**Requires spec:** everything else — logic bugs, race conditions, wrong
algorithms, integration failures, performance regressions and development
tasks.

## Delivery and memory rules

- Start every new task or PR from a fresh clone, even when a local copy exists.
  Record the source and clone paths. Do not reuse an old checkout.
- Never push directly to `main`, `master` or `mainline`. Open a pull request
  from a feature branch. Every PR targets the protected default branch, never
  another feature branch.
- Start each slice from the latest default branch. After any merge, rebase the
  remaining work onto the new default branch and verify the PR diff contains
  only its own slice. Never open a chain of unmerged slices.
- Keep one commit per PR. Squash review revisions into that commit and update
  the PR branch with `git push --force-with-lease origin <feature-branch>`.
- Split work into functional slices with their own tests. Target 200 changed
  lines per PR and never exceed 300. The count includes tests.
- Run `scripts/pr_budget.py` before opening a PR. Exclude only named
  reproducible generated files, never tests.
- Save durable user corrections, preferences and important lessons with
  `learn_add` as soon as they occur. Record project decisions in the spec or an
  ADR as well.

## Rules

- This skill handles both development tasks and bug fixes through one workflow.
- The only bifurcation is bug-specific reproduction/root cause and the spec and
  test artifacts. Review, approval, implementation passes and delivery are shared.
- `spec-writer` writes artifacts only; this workflow owns the process.
- Reproduce bugs first, never guess. If it cannot be reproduced, it cannot be
  fixed confidently.
- Graph context comes before every spec when a codebase exists.
- Root cause cites the code graph when one exists.
- Bug fixes carry 3 test types: reproduction, fix validation, regression.
- Development tasks carry unit tests and integration tests for functional use
  cases.
- A UI task runs the `mockup` stage before the gates and gets human approval of
  the mockup before any UI code.
- Review gates before merge.
- Automated review gates run before human review, never after an approval request.
- Human comments trigger another automated review pass before implementation.
- `design-quality-review` runs at the spec gate and on the implementation diff.
- Every PR runs the per-PR review bundle and posts its verdict.
- Every PR targets `main` and contains only its own functional slice.
- New code uses named constants for magic values and native platform features
  before custom abstractions.
- Static analysis passes before each PR: Checkstyle and SpotBugs for Java,
  ESLint for TypeScript. Fix findings in code; do not suppress rules to pass.
- Unchanged behavior verified with the full test suite.

## AWS work

Consult `docs/aws-context.md` for AWS work (SDK calls, IAM, service limits,
Agent Toolkit MCP context and prescriptive-guidance links).

## Plain wording

One reading per sentence. No ambiguity in the spec — others must reproduce and
verify from your words.
