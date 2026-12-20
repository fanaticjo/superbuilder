# Installing and Using Superbuilder in Kiro Crew

## Quick Start

```bash
# 1. Clone the repo
git clone https://github.com/fanaticjo/superbuilder.git
cd superbuilder

# 2. Fetch dependencies (external skills + graphify engine)
sh scripts/fetch-deps.sh

# 3. Create a superbuilder agent in Kiro Crew
kirocrew agent create superbuilder --from agents/superbuilder.json

# 4. Start a chat with the superbuilder agent
kirocrew chat --agent superbuilder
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
- Syncs skills to `~/.kiro/crew/skills/`
- Installs the graphify CLI (`graphifyy` package)

### 2. Install the Agent in Kiro Crew

**Option A: CLI (recommended)**

```bash
kirocrew agent create superbuilder --from agents/superbuilder.json
```

**Option B: Manual copy**

```bash
cp agents/superbuilder.json ~/.kiro/agents/
```

**Option C: Dashboard**

1. Open Kiro Crew Dashboard
2. Go to **Agents** (or **Customize → Agents**)
3. Click **Add Agent** or **Import Agent**
4. Select `agents/superbuilder.json`

### 3. Verify Installation

```bash
# List agents
kirocrew agent list

# Check skills are installed
ls ~/.kiro/crew/skills/ | grep -E "spec-writer|codebase-creation|ponytail|thermo"

# Verify graphify CLI
which graphify
# or
python3 -c "import graphifyy; print('OK')"
```

## Using Superbuilder

### Start a Session

```bash
# Start a chat with superbuilder agent
kirocrew chat --agent superbuilder

# Or start in a specific project directory
cd ~/your-project
kirocrew chat --agent superbuilder
```

### In the Chat

Once in the superbuilder session, tell it to run:

```
Load the spec-writer skill and write a spec for this project.
```

Or for a specific feature:

```
Load spec-writer and create a spec for [feature description].
```

### The Pipeline Runs Automatically

The agent will:
1. Research your project (reads code, searches docs)
2. Ask you material questions (with defaults)
3. Build a code graph if codebase exists (`graphify_runner.py`)
4. Write requirements, design, tasks from templates
5. Run review gates (grill-with-docs, sr-engineer, ponytail, asd-ste100)
6. Implement with unit + integration tests
7. Run post-implementation quality passes

### Example Commands

```bash
# Spec a new feature
"Write a spec for user authentication with JWT"

# Fix a bug through the pipeline
"Bug: login form crashes on empty email. Write a bugfix spec."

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
3. Installs the agent: `kirocrew agent create superbuilder --from agents/superbuilder.json`
4. Uses the same templates, skills, and pipeline

The repo is the shared context — same templates, same review gates, same workflow.

## Troubleshooting

**Agent not found:**
```bash
kirocrew agent list  # check it's installed
kirocrew agent create superbuilder --from ~/superbuilder/agents/superbuilder.json
```

**Skills missing:**
```bash
cd ~/superbuilder
sh scripts/fetch-deps.sh
ls ~/.kiro/crew/skills/
```

**Graphify not found:**
```bash
pip3 install graphifyy
# or
cd ~/superbuilder && sh scripts/fetch-deps.sh
```

**Permission denied on `~/.kiro/agents/`:**

Use the CLI command instead of manual copy:
```bash
kirocrew agent create superbuilder --from agents/superbuilder.json
```

## Next Steps

- Read `AGENTS.md` for agent operating rules
- Read `GLOSSARY.md` for vocabulary
- Browse `templates/` to see the artifact shapes
- Check `.kiro/specs/superbuilder-agent/` to see this agent's own spec
