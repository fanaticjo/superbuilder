# Manual Test: Invoking Superbuilder Agent

This document shows how to manually test that the superbuilder agent can invoke skills.

## Test 1: Agent Installation and Availability

```bash
# Install dependencies, skills and the agent
sh scripts/install.sh

# Verify the agent file exists
ls ~/.kiro/agents/superbuilder.json
```

**Expected:** Agent appears in the list.

## Test 2: Start a Session with the Agent

```bash
cd /path/to/superbuilder
kiro-cli chat --agent superbuilder
```

**Expected:** Chat starts with superbuilder agent context.

## Test 3: Verify Skill Access

In the chat session, run:

```
skill_search(query="spec-writer")
```

**Expected:** Returns the installed `spec-writer` skill from the crew store.

## Test 4: Load and Invoke Spec-Writer Skill

In the chat session:

```
Load the spec-writer skill and show me the pipeline stages.
```

**Expected:** Agent reads the installed `spec-writer` skill and shows that it
writes spec artifacts only: requirements/design/tasks for development and
`bugfix.md` for bugs. It does not research, graphify, review, approve, implement
or test.

## Test 5: Verify Resource Access

In the chat session:

```
Read the templates directory and list all template files.
```

**Expected:** Agent can access `templates/` via its `file://templates/**` resource and lists:
- requirements.md.tpl
- design.md.tpl
- tasks.md.tpl
- bugfix.md.tpl

## Test 6: Run Graphify Script

In the chat session:

```
Run the graphify_runner.py script on this repo and show me the output path.
```

**Expected:** Agent executes `python3 scripts/graphify_runner.py .` and reports the `graphify-out/graph.json` path.

## Test 7: Create a Minimal Spec

In the chat session:

```
Create a minimal spec for a "hello world" feature using the templates.
```

**Expected:** Agent first asks for codebase and knowledge-base context, then:
1. Classifies the work as a development task
2. Loads `dev-bugfix-workflow` and follows its development path
3. Researches and builds graph context
4. Loads `spec-writer` only to write requirements, design and tasks
5. Runs all automated review gates and applies their findings
6. Presents the spec and review log for human approval
7. Implements only after human approval, with unit and integration tests

## Test 8: Invoke Review Gate

In the chat session:

```
Review the hello-world spec using the ponytail lens.
```

**Expected:** Agent applies ponytail skill review principles (smallest complete change) to the spec.

## Test 9: Task Intake and Routing

In the chat session, give a development task:

```
Add a health-check endpoint to this service.
```

**Expected:** Agent asks for existing codebase and knowledge-base paths, reads
them, classifies the work as a development task, and loads the installed
`dev-bugfix-workflow` skill with `skill_search`.

Then give a bug:

```
The login form crashes when the email is empty.
```

**Expected:** Agent asks any missing context questions, classifies the work as a
bug fix, and loads the installed `dev-bugfix-workflow` skill with `skill_search`.
It does not write `bugfix.md` yet.

## Test 10: Graph Context Before the Bugfix Spec

Continue the bug session with an existing codebase.

**Expected:** The agent:
1. Reproduces the defect
2. Runs `python3 scripts/graphify_runner.py <project-root>`
3. Reads `graphify-out/GRAPH_REPORT.md`
4. Finds and cites the root cause
5. Loads `spec-writer` in bugfix mode to write `bugfix.md`

The bugfix spec must not appear before step 2 finishes.

## Test 11: PR and Memory Rules

Ask the agent:

```
How will you deliver this change, and what will you do with an important correction?
```

**Expected:** Agent says it will use a feature branch and PR, never push
directly to a protected mainline, keep one squashed commit after PR revisions,
and save durable corrections or important lessons with `learn_add`.

## Test 12: Fresh Clone for Every Task and PR

Give the agent a task for a codebase that already exists locally.

**Expected:** The agent:
1. Clones the codebase into a fresh workspace instead of reusing the local copy
2. Records the source path and fresh clone path
3. Uses that clone for all task work, tests and PR revisions
4. Does not reuse a previous task's checkout

Repeat with a new PR. The agent must clone again, even if the same codebase
exists locally.

## Test 13: Repo-Authored Skills Are Installed

From the superbuilder repo, run:

```bash
sh scripts/fetch-deps.sh --repo-skills-only
```

Then in a chat session, run:

```text
skill_search(action=read, key=dev-bugfix-workflow)
```

**Expected:** `spec-writer`, `dev-bugfix-workflow`, `design-quality-review` and
`codebase-creation` exist under `~/.kiro/crew/skills/`, and
`dev-bugfix-workflow` loads by key. The agent uses this installed skill for both
development tasks and bug fixes.

## Test 14: One Workflow, One Bifurcation

Give the agent a development task, then a bug.

**Expected:** Both tasks load `dev-bugfix-workflow`. The development task uses
requirements/design/tasks and unit + integration tests. The bug uses
reproduction, root cause, bugfix.md and 3 test types. Both share review gates,
approval, post-implementation passes and PR delivery. `spec-writer` only writes
the spec artifacts.

## Test 15: Automated Reviews Before Human Review

Give the agent a development task with a new spec.

**Expected:** After spec-writer writes the artifacts, the agent immediately runs
all automated review gates and applies their findings, including
`design-quality-review`. It does not ask for approval first. It presents the
spec and review log only after every gate passes. The design-quality gate also
runs on the implementation diff.

Then comment on the spec as a human reviewer.

**Expected:** The agent applies the comments, re-runs the affected automated
gates, updates the review log, and presents the spec again. It does not start
implementation until the human approves.

## Test 16: Repository Name for a New Codebase

Give the agent a new development task with no existing codebase and a final
product name.

**Expected:** After spec approval and before scaffolding, the agent proposes the
product name as the repository name and asks for confirmation. If the product
name is not final, it asks what the repository should be called. It records the
chosen name in `tasks.md` and the design. It does not invent a name.

## Automated Verification

The validation script confirms:

```bash
bash tests/test_agent_definition.sh
```

✓ All checks pass:
1. Agent JSON is valid
2. All resource paths exist
3. All three required skills exist with valid frontmatter
4. Prompt asks for codebase and knowledge-base context
5. Prompt routes both task types to dev-bugfix-workflow
6. Prompt requires spec-writer only for spec artifacts
7. Prompt has PR-only and one-squashed-commit rules
8. `learn_add` is allowed
9. Graph context precedes the bugfix spec
10. Requirements and design record the PR contract
11. Every new task and PR starts from a fresh clone
12. Repo-authored skills install into the crew store
13. Installed skills load by key with `skill_search`
14. One workflow runs both task types with one bifurcation
15. One install script installs dependencies, skills and the agent
16. Automated reviews run before human approval
17. New codebases ask for a repository name before scaffolding

## What Makes It Work

1. **Resources array** gives the agent read access to `file://skills/**`
2. **Tools array** includes `skill_search` for discovering skills
3. **AllowedTools** includes `skill_search` and `learn_add`
4. **Prompt** starts with a fresh clone and task intake
5. **Prompt** loads `dev-bugfix-workflow` for both task types
6. **Prompt** uses `spec-writer` only for spec artifacts
7. **Bugfix workflow** builds graph context before `bugfix.md`
8. **Fresh-clone, PR and memory rules** are present in AGENTS.md and both skills
9. **Installer** copies repo-authored skills into the crew store
10. **Automated reviews** run before human approval
11. **Repository name** is confirmed before new codebase scaffolding

## If Skills Don't Load

**Check 1:** Skills in crew store?
```bash
ls ~/.kiro/crew/skills/ | grep -E "spec-writer|dev-bugfix-workflow|design-quality-review|codebase-creation|ponytail|thermo"
```

**Check 2:** Run fetch-deps?
```bash
cd /path/to/superbuilder
sh scripts/fetch-deps.sh
```

**Check 3:** Agent sees resources?
```bash
jq -r '.resources[]' agents/superbuilder.json
```

**Check 4:** Prompt tells agent to load skills?
```bash
jq -r '.prompt' agents/superbuilder.json | grep spec-writer
```
