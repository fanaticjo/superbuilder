# Installing and Using Superbuilder in Kiro Crew

## Quick Start

```bash
# 1. Clone the repo
git clone https://github.com/fanaticjo/superbuilder.git
cd superbuilder

# 2. Fetch dependencies (external skills + graphify engine)
sh scripts/fetch-deps.sh

# 3. Install the Kiro agent (copy the definition into Kiro's agent directory)
mkdir -p ~/.kiro/agents
cp agents/superbuilder.json ~/.kiro/agents/superbuilder.json

# 4. Start a chat with the superbuilder agent
kiro-cli chat --agent superbuilder
```

## Detailed Installation Steps

### 1. Clone and Set Up

```bash
# Clone to anywhere on your machine
git clone https://github.com/fanaticjo/superbuilder.git
cd superbuilder

# Fetch all external dependencies
sh scripts/fetch-deps.sh
```

The fetch script:
- Clones external skill repositories into `.deps/` (gitignored)
- Syncs repo-authored skills (`spec-writer`, `dev-bugfix-workflow`,
  `codebase-creation`) into `~/.kiro/crew/skills/`
- Syncs external skills into the same store
- Installs the graphify CLI (`graphifyy` package)

### 2. Install the Agent in Kiro

Copy the agent definition into Kiro's global agent directory:

```bash
mkdir -p ~/.kiro/agents
cp agents/superbuilder.json ~/.kiro/agents/superbuilder.json
```

For a project-local install, copy it to `.kiro/agents/superbuilder.json` inside
the project instead.

If your operating system blocks the copy, import `agents/superbuilder.json`
through Kiro's agent UI instead.

### 3. Verify Installation

```bash
# List agents
kirocrew agent list

# Check skills are installed
ls ~/.kiro/crew/skills/ | grep -E "spec-writer|dev-bugfix-workflow|codebase-creation|ponytail|thermo"

# Verify graphify CLI
which graphify
# or
python3 -c "import graphifyy; print('OK')"
```

## Using Superbuilder

### Start a Session

```bash
# Start from a fresh workspace. The agent clones the target codebase for each
# new task or PR, even when a local copy exists.
mkdir -p ~/superbuilder-work
cd ~/superbuilder-work
kiro-cli chat --agent superbuilder
```

### In the Chat

Give superbuilder a development task or a bug:

```
Add user authentication with JWT to this project.
```

```
Bug: the login form crashes on an empty email.
```

The agent asks whether an existing codebase and a knowledge base exist, then
classifies the task. Both development tasks and bugs use
`dev-bugfix-workflow`. The workflow calls `spec-writer` only to write specs.
You do not need to name a skill.

### The Pipeline Runs Automatically

The agent will:
1. Clone the codebase into a fresh workspace, even when a local copy exists
2. Ask for missing task details, codebase path and knowledge-base paths
3. Classify the task as a bug fix or a development task
4. Load `dev-bugfix-workflow` for both task types
5. For a bug: reproduce the defect before graph context
6. Research the task and build graph context
7. For a bug: find the root cause
8. Call `spec-writer` only to write the spec artifacts
9. Run review gates (grill-with-docs, sr-engineer, ponytail, asd-ste100)
10. Get approval, then implement
11. Run unit + integration tests, or 3 bug-fix test types
12. Run post-implementation quality passes
13. Open a pull request with one squashed commit

### Delivery and memory

- Clone the codebase into a fresh workspace for every new task and every new
  PR, even when it already exists locally. Do not reuse an old checkout.
- Never push directly to `main`, `master` or `mainline`.
- Squash PR review revisions into the PR's single commit.
- The agent saves durable corrections and important lessons with `learn_add`.

### Example Commands

```bash
# Spec a new feature (the agent asks for codebase and knowledge-base context)
"Add user authentication with JWT"

# Fix a bug through the pipeline (graph context comes before bugfix.md)
"Bug: login form crashes on empty email."

# Implement from an existing spec
"Implement the tasks in .kiro/specs/auth-feature/"

# Update dependencies
cd ~/superbuilder
sh scripts/fetch-deps.sh
```

## Updating Superbuilder

```bash
cd ~/superbuilder
git pull origin main
sh scripts/fetch-deps.sh  # refresh external skills
```

## For Collaborators

Everyone on the team:

1. Clones the same `superbuilder` repo
2. Runs `sh scripts/fetch-deps.sh` once
3. Installs the agent: copy `agents/superbuilder.json` to
   `~/.kiro/agents/superbuilder.json`
4. Uses the same templates, skills, and pipeline

The repo is the shared context — same templates, same review gates, same workflow.

## Troubleshooting

**Agent not found:**
```bash
ls ~/.kiro/agents/superbuilder.json  # check the file exists
kiro-cli agent list                  # check Kiro sees it
```

**Skills missing:**
```bash
cd ~/superbuilder
sh scripts/fetch-deps.sh --repo-skills-only
ls ~/.kiro/crew/skills/
```

This installs `spec-writer`, `dev-bugfix-workflow` and `codebase-creation`
without fetching external sources. Use `sh scripts/fetch-deps.sh` to refresh
both repo-authored and external skills.

**Graphify not found:**
```bash
pip3 install graphifyy
# or
cd ~/superbuilder && sh scripts/fetch-deps.sh
```

**Permission denied on `~/.kiro/agents/`:**

Copy the file from a terminal outside the Kiro Crew sandbox, or import
`agents/superbuilder.json` through Kiro's agent UI:

```bash
cp ~/superbuilder/agents/superbuilder.json ~/.kiro/agents/superbuilder.json
```

## Next Steps

- Read `AGENTS.md` for agent operating rules
- Read `GLOSSARY.md` for vocabulary
- Browse `templates/` to see the artifact shapes
- Check `.kiro/specs/superbuilder-agent/` to see this agent's own spec
