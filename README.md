# superbuilder

A repo-local autonomous development agent: start with a task, gather codebase
and knowledge-base context, decide whether it is a bug fix or a development
task, research, build a code graph, write the right spec from templates, pass
review gates, then implement with tests and deliver through a pull request.
Everything superbuilder needs lives in this repository.

## Repo map

| Path | Holds |
|---|---|
| `.kiro/specs/superbuilder-agent/` | this agent's own spec: requirements (EARS), design (with `## Tradeoffs` and `## Review log`), tasks |
| `templates/` | artifact shapes every new spec copies: requirements, design, tasks, bugfix |
| `skills/spec-writer/` | artifact-only writer: requirements/design/tasks for development, `bugfix.md` for bugs; no research, graph, review or implementation |
| `skills/dev-bugfix-workflow/` | complete workflow for development and bug fixes: shared research, graph, review, approval, implementation, tests and PR; bug-specific reproduction, root cause and test types |
| `skills/design-quality-review/` | explicit design and refactoring review: pattern fit, class responsibility, duplicated contracts and canonical platform APIs |
| `skills/codebase-creation/` | scaffolding skill for new codebases; asks for the repository name first and proposes the product name when final |
| `skills/example-skill/`, `skills/kiro-spec-best-practices/` | starter skill shape; distilled Kiro spec best practices |
| `agents/superbuilder.json` | main agent definition: fresh clone per task/PR, task intake, bug/development routing, spec-writer rule, PR delivery and durable memory |
| `agents/ui-agent.json` | UI agent: mockup, review gate, implement and screen-review stages for UI tasks |
| `skills/ui-design/` | lens map (looks, ease, stand out, review), UI stage procedures, impeccable recipe, framework default |
| `agents/sr-engineer.json` | senior-engineer reviewer agent definition used by the review gate |
| `scripts/install.sh` | one-command installer: fetches dependencies, syncs skills, installs the agent definition with backup and `KIRO_AGENTS_DIR` override |
| `scripts/fetch-deps.sh` | clones or pulls every external source into gitignored `.deps/`, syncs repo-authored and external skills into the crew store, installs the graphify CLI |
| `scripts/graphify_runner.py` | thin runner over the installed graphify engine |
| `scripts/pr_budget.py` | checks the 200-line target and 300-line hard cap, including tests; generated exclusions must be named |
| `.deps/` (gitignored) | external clones: graphify, ponytail suite, thermo-nuclear skills, Matt Pocock skills used here, AWS Agent Toolkit |
| `docs/aws-context.md` | AWS Agent Toolkit MCP context and prescriptive-guidance links |
| `docs/adr/` | decision records backing the design's tradeoff rows |
| `GLOSSARY.md`, `AGENTS.md` | shared vocabulary; agent operating rules |
| `tests/` | runner tests and the agent workflow contract checks |

## Pipeline

```
fresh clone (even when a local codebase exists)
  -> shared: task intake -> classify -> research (bug: reproduce first)
  -> new product: vision gap review
  -> UI-heavy product: clickable mockup review
  -> graph context
  -> bug only: root cause
  -> spec-writer writes artifacts
     bug: bugfix.md
     development: requirements/design/tasks
  -> shared: automated review gates -> apply findings
  -> shared: human review and approval
  -> shared: implementation, one functional slice at a time
  -> tests: bug 3 types; development unit + integration
  -> shared: per-PR review bundle
  -> ponytail-review + design-quality + both thermo-nuclear reviews + sr-engineer
  -> PR budget: target 200 changed lines, hard cap 300 including tests
  -> feature branch -> one squashed commit -> pull request to main
```

## Commands

```zsh
sh scripts/install.sh                    # install dependencies, skills and the agent
sh scripts/fetch-deps.sh                 # refresh dependencies and skills only
python3 scripts/graphify_runner.py .     # build graphify-out/ for this repo
python3 scripts/pr_budget.py main     # check changed lines including tests
python3 -m pytest                        # unit + integration tests
bash tests/test_agent_definition.sh      # agent and workflow contract checks
```

## Working rules

- Clone the codebase into a fresh workspace for every new task and every new
  PR, even when it already exists locally. Do not reuse an old checkout.
- Never push directly to `main`, `master` or `mainline`. Use a feature branch
  and a pull request that targets the protected default branch, never another
  feature branch.
- Start each slice from the latest default branch. After a merge, rebase the
  remaining work and confirm the PR diff contains only its own slice.
- Keep one commit per pull request. Squash review revisions into that commit
  and update the PR branch with `git push --force-with-lease`.
- Plan functional PR slices with their tests. Target 200 changed lines and never
  exceed 300, including tests. Run `scripts/pr_budget.py` before opening a PR.
  Exclude only named reproducible generated files, never tests.
- Save durable corrections, preferences and important lessons with `learn_add`.
  Keep project decisions in specs and ADRs.
- Run every automated review gate immediately after the spec is written. Apply
  findings before asking for human approval. Human comments trigger another
  automated pass. `design-quality-review` runs at both the spec gate and on the
  implementation diff. Every PR also runs `ponytail-review`, both
  thermo-nuclear reviews and `sr-engineer` on its actual diff, then posts the
  verdicts.
- For a new codebase, ask for the repository name after spec approval and before
  scaffolding. If the product name is final, propose it and ask for confirmation.

## External sources

Nothing third-party is copied into this repository. `scripts/fetch-deps.sh`
maintains them: Graphify-Labs/graphify (engine, installed from PyPI as
`graphifyy`), the ponytail suite, the thermo-nuclear review skills, the Matt
Pocock skills this pipeline uses, asd-ste100, and the AWS Agent Toolkit
context clone. Re-run it to refresh; upstream commits are the changelog.

## Installing and using superbuilder

**Quick start:**

```bash
git clone https://github.com/fanaticjo/superbuilder.git
cd superbuilder
sh scripts/install.sh
kiro-cli chat --agent superbuilder
```

Then give it a development task or a bug. It asks for codebase and
knowledge-base context, classifies the task, and loads `dev-bugfix-workflow` for
both task types. The workflow calls `spec-writer` only to write specs. You do
not need to name either skill.

See `INSTALL.md` for detailed installation steps, dashboard setup, troubleshooting, and team onboarding.

## Installing skills elsewhere

`sh scripts/fetch-deps.sh` installs the repo-authored pipeline skills into the
crew store automatically. Use `--repo-skills-only` to refresh just those skills
without fetching external sources:

```bash
sh scripts/fetch-deps.sh --repo-skills-only
```

To install a skill by hand, copy or link a folder under `skills/` into
`/Users/biswajit/.kiro/crew/skills/`; any skills.sh-style consumer can read this
layout directly.
