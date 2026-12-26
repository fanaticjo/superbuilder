# Installing and Using Superbuilder in Kiro Crew

## Quick Start

```bash
# 1. Clone the repo
git clone https://github.com/fanaticjo/superbuilder.git
cd superbuilder

# 2. Install dependencies, skills and the agent
sh scripts/install.sh

# 3. Start a chat with the superbuilder agent
kiro-cli chat --agent superbuilder
```

## Detailed Installation Steps

### 1. Clone and Set Up

```bash
# Clone to anywhere on your machine
git clone https://github.com/fanaticjo/superbuilder.git
cd superbuilder

# Install dependencies, repo-authored skills and the agent definition
sh scripts/install.sh
```

The install script:
- Clones external skill repositories into `.deps/` (gitignored)
- Syncs repo-authored skills (`spec-writer`, `dev-bugfix-workflow`,
  `codebase-creation`) into `~/.kiro/crew/skills/`
- Syncs external skills into the same store
- Installs the graphify CLI (`graphifyy` package)
- Installs `agents/superbuilder.json` into `~/.kiro/agents/`
- Installs `agents/ui-agent.json` into `~/.kiro/agents/` and the UI skills (`ui-design` plus 11 third-party skills) into the skills store
- Backs up an existing agent file before replacing it

Set `KIRO_AGENTS_DIR` to install the agent somewhere else, or `KIROCREW_SKILLS`
to change the skills directory. Use `--repo-skills-only` to skip external
clones and the graphify install:

```bash
sh scripts/install.sh --repo-skills-only
```

For a project-local agent, run:

```bash
KIRO_AGENTS_DIR="$PWD/.kiro/agents" sh scripts/install.sh --repo-skills-only
```

### 2. Verify Installation

```bash
# Check the agent file and Kiro's agent list
ls ~/.kiro/agents/superbuilder.json
kiro-cli agent list

# Check skills are installed
ls ~/.kiro/crew/skills/ | grep -E "spec-writer|dev-bugfix-workflow|design-quality-review|codebase-creation|ponytail|thermo"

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
9. Run all automated review gates and apply their findings
10. Present the spec and review log for human approval
11. Apply human comments, then re-run the affected automated gates
12. For a new codebase, ask for the repository name; propose the product name if final
13. Implement with unit + integration tests, or 3 bug-fix test types
14. Run post-implementation quality passes, including `design-quality-review`
15. Open a pull request with one squashed commit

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

# Update dependencies, skills and the agent
cd ~/superbuilder
sh scripts/install.sh
```

## Updating Superbuilder

```bash
cd ~/superbuilder
git pull origin main
sh scripts/install.sh  # refresh dependencies, skills and the agent
```

## For Collaborators

Everyone on the team:

1. Clones the same `superbuilder` repo
2. Runs `sh scripts/install.sh` once
3. Uses the same templates, skills, and pipeline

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

This installs `spec-writer`, `dev-bugfix-workflow`, `design-quality-review` and
`codebase-creation` without fetching external sources. Use `sh scripts/fetch-deps.sh` to refresh
both repo-authored and external skills.

**Graphify not found:**
```bash
pip3 install graphifyy
# or
cd ~/superbuilder && sh scripts/fetch-deps.sh
```

**Permission denied on `~/.kiro/agents/`:**

Install the agent into a writable directory and point Kiro at it:

```bash
KIRO_AGENTS_DIR="$PWD/.kiro/agents" sh scripts/install.sh --repo-skills-only
```

Or run the installer from a terminal outside the Kiro Crew sandbox.

## Next Steps

- Read `AGENTS.md` for agent operating rules
- Read `GLOSSARY.md` for vocabulary
- Browse `templates/` to see the artifact shapes
- Check `.kiro/specs/superbuilder-agent/` to see this agent's own spec
