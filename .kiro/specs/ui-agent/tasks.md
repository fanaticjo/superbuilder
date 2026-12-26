# Tasks — ui-agent

- Repository name: superbuilder (existing)

Each slice is one PR from a fresh clone, one squashed commit, at most 300
changed lines including tests. Order matters: each slice works alone.

- [x] T1. Spec
  - Functional result: the approved spec is on `main`.
  - Changed-line estimate: 290
  - [x] T1.1 Add `.kiro/specs/ui-agent/{requirements,design,tasks}.md`
- [x] T2. Install the UI skills (US-1)
  - Functional result: `sh scripts/fetch-deps.sh --skills-only` installs the 11
    third-party UI skills.
  - Changed-line estimate: 70
  - [x] T2.1 Add five repo rows and sync paths to `scripts/fetch-deps.sh`;
    install `apple-design`, `impeccable`, `ui-ux-pro-max` from their plugin
    folders (unit: `bash tests/test_ui_agent_contract.sh`)
  - [x] T2.2 Network integration test, 11 folders exist
    (integration: `RUN_NETWORK=1 bash tests/test_ui_skills_install.sh`)
- [x] T3. The `ui-design` skill (US-2, US-6, US-5)
  - Functional result: loading `ui-design` gives the lens map, stage
    procedures, impeccable recipe and framework rule.
  - Changed-line estimate: 190
  - [x] T3.1 Add `skills/ui-design/SKILL.md`; add `ui-design` to
    `sync_repo_skills` (unit: contract test names all 11 skills)
  - [x] T3.2 Integration: `fetch-deps.sh --repo-skills-only` with temp store
    installs `ui-design`
- [x] T4. The `ui-agent` (US-3)
  - Functional result: `sh scripts/install.sh` installs both agents.
  - Changed-line estimate: 120
  - [x] T4.1 Add `agents/ui-agent.json` with `skill://` resources for all 12
    skills (unit: JSON valid, every resource name matches a skill)
  - [x] T4.2 Install both agents from `scripts/install.sh`
    (integration: temp `KIRO_AGENTS_DIR`, both files exist)
- [x] T5. Plug into the workflow (US-4)
  - Functional result: a UI task routes through mockup, UI review gate, human
    approval, UI implement and screen review.
  - Changed-line estimate: 220 including the ADR and glossary
  - [x] T5.1 Add the UI branch to `skills/dev-bugfix-workflow/SKILL.md`
    (diagram, stage text, rules) and the routing sentence to
    `agents/superbuilder.json`
    (unit: contract test checks mockup stage comes before approval stage)
  - [x] T5.2 Add `docs/adr/0017-ui-agent-and-framework-default.md` (US-5)
  - [x] T5.3 Add glossary terms: UI task, lens, mockup, UI review gate
  - [x] T5.4 Update `README.md` and `INSTALL.md` file tables
- [ ] T6. Review passes after implementation
  - [ ] T6.1 ponytail pass recorded
  - [ ] T6.2 design-quality-review pass recorded
  - [ ] T6.3 thermo-nuclear code-quality pass recorded
- [ ] T7. Delivery, per slice
  - [x] T7.1 Fresh clone per PR, feature branch, no push to a mainline
  - [x] T7.2 `python3 scripts/pr_budget.py <base>` passes. Counts: #9 287, #10 33, #11 124, #12 115, #13 about 100
  - [ ] T7.3 PRs: #9 spec, #10 skills, #11 ui-design, #12 ui-agent, #13 workflow (stacked, in that order). Checks recorded after review.
- [ ] T8. Later: run the UI flow once on a real project (the next Onward UI task)
