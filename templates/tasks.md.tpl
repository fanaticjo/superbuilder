# Tasks — {{SPEC_NAME}}

- Repository name: {{name, or existing codebase}}

- [ ] T0. Product evidence (new products only)
  - [ ] T0.1 Vision gaps resolved: release scope, roles, business rules and non-goals
  - [ ] T0.2 UI mockup reviewed before final spec approval
  - [ ] T0.3 Risky library, runtime and deployment claims spiked; versions and results recorded

- [ ] T1. {{functional slice: one usable behavior, not one technical layer}}
  - Functional result: {{what works when this PR lands}}
  - Changed-line estimate: {{N}} including unit and integration tests (max 300)
  - [ ] T1.1 {{task with its test command}} (unit: {{command}})
  - [ ] T1.2 {{task}} (integration: {{command}})
- [ ] T2. Per-PR review bundle on the actual diff
  - [ ] T2.1 `ponytail-review` verdict recorded
  - [ ] T2.2 `design-quality-review` verdict recorded
  - [ ] T2.3 `thermo-nuclear-code-quality-review` verdict recorded
  - [ ] T2.4 `thermo-nuclear-review` verdict recorded
  - [ ] T2.5 `sr-engineer` verdict recorded
  - [ ] T2.6 Findings fixed and all verdicts posted in the PR
- [ ] T3. Fresh clone and pull-request delivery
  - [ ] T3.1 Fresh clone created and its path recorded, even if a local codebase exists
  - [ ] T3.2 Feature branch created from latest main; PR targets main; diff contains only this slice; earlier slices merged first
  - [ ] T3.3 PR opened with one squashed commit; review revisions squashed into it
  - [ ] T3.4 `python3 <superbuilder-repo>/scripts/pr_budget.py main` passes: changed lines including tests are within 300; generated exclusions are named; count is recorded
  - [ ] T3.5 PR link, commit hash, base branch and checks recorded here
