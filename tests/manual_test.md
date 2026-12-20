# Manual Test: Invoking Superbuilder Agent

This document shows how to manually test that the superbuilder agent can invoke skills.

## Test 1: Agent Installation and Availability

```bash
# Install the agent
kirocrew agent create superbuilder --from agents/superbuilder.json

# Verify it's installed
kirocrew agent list | grep superbuilder
```

**Expected:** Agent appears in the list.

## Test 2: Start a Session with the Agent

```bash
cd /path/to/superbuilder
kirocrew chat --agent superbuilder
```

**Expected:** Chat starts with superbuilder agent context.

## Test 3: Verify Skill Access

In the chat session, run:

```
skill_search(query="spec-writer")
```

**Expected:** Returns the spec-writer skill from `skills/spec-writer/SKILL.md`.

## Test 4: Load and Invoke Spec-Writer Skill

In the chat session:

```
Load the spec-writer skill and show me the pipeline stages.
```

**Expected:** Agent reads `skills/spec-writer/SKILL.md` and shows the 8 pipeline stages.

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

**Expected:** Agent:
1. Copies templates from `templates/` to `.kiro/specs/hello-world/`
2. Fills in requirements.md with EARS stories
3. Creates design.md with a Tradeoffs section
4. Creates tasks.md

## Test 8: Invoke Review Gate

In the chat session:

```
Review the hello-world spec using the ponytail lens.
```

**Expected:** Agent applies ponytail skill review principles (smallest complete change) to the spec.

## Automated Verification

The validation script confirms:

```bash
bash tests/test_agent_definition.sh
```

✓ All 8 checks pass:
1. Agent JSON is valid
2. All resource paths exist
3. Required skills exist and have valid frontmatter
4. Prompt references both skills
5. Prompt has all pipeline steps
6. All required tools are available

## What Makes It Work

1. **Resources array** gives the agent read access to `file://skills/**`
2. **Tools array** includes `skill_search` for discovering skills
3. **AllowedTools** includes `skill_search` explicitly
4. **Prompt** tells the agent to "Load and follow the spec-writer skill"
5. **Skills have triggers** in frontmatter that match common user phrases

## If Skills Don't Load

**Check 1:** Skills in crew store?
```bash
ls ~/.kiro/crew/skills/ | grep -E "spec-writer|ponytail|thermo"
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
