#!/bin/bash
# Test: superbuilder agent can access skills and follow the workflow contract

set -e

echo "=== Testing superbuilder agent definition ==="
echo

AGENT_FILE="agents/superbuilder.json"
SKILLS_DIR="skills"

# 1. Check agent file exists
if [ ! -f "$AGENT_FILE" ]; then
    echo "✗ Agent file not found: $AGENT_FILE"
    exit 1
fi
echo "✓ Agent file exists: $AGENT_FILE"

# 2. Validate JSON
if ! jq empty "$AGENT_FILE" 2>/dev/null; then
    echo "✗ Invalid JSON in $AGENT_FILE"
    exit 1
fi
echo "✓ Agent JSON is valid"

# 3. Check resources point to existing directories
echo
echo "Checking resources paths..."
RESOURCES=$(jq -r '.resources[]' "$AGENT_FILE")
for resource in $RESOURCES; do
    path="${resource#file://}"
    base_path="${path%%/*}"

    if [[ "$base_path" == ".kiro" ]] || [[ "$base_path" == "templates" ]] || \
       [[ "$base_path" == "skills" ]] || [[ "$base_path" == "docs" ]] || \
       [[ "$base_path" == "scripts" ]] || [[ "$base_path" == "tests" ]]; then
        if [ -d "$base_path" ]; then
            echo "  ✓ $base_path/ exists"
        else
            echo "  ✗ $base_path/ not found"
            exit 1
        fi
    fi
done

# 4. Check required skills and frontmatter
echo
echo "Checking skills..."
if [ ! -d "$SKILLS_DIR" ]; then
    echo "✗ Skills directory not found: $SKILLS_DIR"
    exit 1
fi

REQUIRED_SKILLS=("spec-writer" "dev-bugfix-workflow" "codebase-creation" "design-quality-review")
for skill in "${REQUIRED_SKILLS[@]}"; do
    skill_path="$SKILLS_DIR/$skill/SKILL.md"
    if [ ! -f "$skill_path" ]; then
        echo "  ✗ Required skill not found: $skill_path"
        exit 1
    fi

    if ! grep -q "^name: $skill" "$skill_path"; then
        echo "  ✗ Skill $skill_path missing 'name' in frontmatter"
        exit 1
    fi

    if ! grep -q "^description:" "$skill_path"; then
        echo "  ✗ Skill $skill_path missing 'description' in frontmatter"
        exit 1
    fi
    echo "  ✓ $skill has valid frontmatter"
done

# 5. Check the agent prompt has intake, routing and safety rules
echo
echo "Checking prompt references..."
PROMPT=$(jq -r '.prompt' "$AGENT_FILE")

PROMPT_TERMS=(
    "fresh clone"
    "existing codebase"
    "knowledge base"
    "development task"
    "dev-bugfix-workflow"
    "spec-writer"
    "skill_search"
    "one bifurcation"
    "automated review"
    "repository name"
    "Never push directly"
    "one commit per PR"
    "learn_add"
    "functional PR"
    "300"
    "pr_budget.py"
    "design-quality-review"
    "vision gaps"
    "ER and C4"
    "ponytail-review"
    "thermo-nuclear-review"
    "baseRefName"
)
for term in "${PROMPT_TERMS[@]}"; do
    if ! echo "$PROMPT" | grep -qi "$term"; then
        echo "✗ Prompt missing reference to: $term"
        exit 1
    fi
    echo "  ✓ Prompt mentions: $term"
done

# 6. Check prompt has the pipeline steps
echo
echo "Checking prompt has pipeline instructions..."
STEPS=("Research" "graphify_runner.py" "templates" "Review gates" "ponytail" "asd-ste100")
for step in "${STEPS[@]}"; do
    if ! echo "$PROMPT" | grep -qi "$step"; then
        echo "  ✗ Prompt missing reference to: $step"
        exit 1
    fi
    echo "  ✓ Prompt mentions: $step"
done

# 7. Check tools include necessary ones
echo
echo "Checking tools list..."
REQUIRED_TOOLS=("fs_read" "fs_write" "execute_bash" "skill_search")
TOOLS=$(jq -r '(.tools + .allowedTools) | join(" ")' "$AGENT_FILE")

for tool in "${REQUIRED_TOOLS[@]}"; do
    if ! echo "$TOOLS" | grep -q "$tool"; then
        echo "  ✗ Required tool not found: $tool"
        exit 1
    fi
    echo "  ✓ Has tool: $tool"
done

if ! jq -e '.allowedTools | index("@kirocrew-core/learn_add") != null' "$AGENT_FILE" >/dev/null; then
    echo "  ✗ learn_add is not allowed"
    exit 1
fi
echo "  ✓ learn_add is allowed"

# 7b. Check the agent maps the skills its workflow uses
echo
echo "Checking skill mappings..."
MAPPED_SKILLS=("dev-bugfix-workflow" "spec-writer" "codebase-creation" "aws-emulator-testing" "design-quality-review" "research" "grill-with-docs" "grill-me" "grilling" "domain-modeling" "ponytail" "ponytail-review" "asd-ste100" "thermo-nuclear-code-quality-review" "thermo-nuclear-review")
for skill in "${MAPPED_SKILLS[@]}"; do
    if ! jq -e --arg uri "skill://~/.kiro/crew/skills/$skill/SKILL.md" '.resources | index($uri) != null' "$AGENT_FILE" >/dev/null; then
        echo "  ✗ Missing skill mapping: $skill"
        exit 1
    fi
    echo "  ✓ Mapped skill: $skill"
done

# 8. Check graph context precedes the bugfix spec
echo
echo "Checking bugfix stage order..."
BUGFIX_SKILL="$SKILLS_DIR/dev-bugfix-workflow/SKILL.md"
GRAPH_LINE=$(grep -nF '3. **Build the code graph before the spec.**' "$BUGFIX_SKILL" | cut -d: -f1)
SPEC_LINE=$(grep -nF '5. **Write the spec with spec-writer.**' "$BUGFIX_SKILL" | cut -d: -f1)

if [ -z "$GRAPH_LINE" ] || [ -z "$SPEC_LINE" ]; then
    echo "  ✗ Bugfix graph or spec-writer stage heading is missing"
    exit 1
fi
if [ "$GRAPH_LINE" -ge "$SPEC_LINE" ]; then
    echo "  ✗ Bugfix spec is not after the graph stage"
    exit 1
fi
echo "  ✓ Graph stage (line $GRAPH_LINE) precedes bugfix spec stage (line $SPEC_LINE)"

# 9. Check both skills and repo rules carry the new contract
echo
echo "Checking workflow rules..."
RULE_FILES=("AGENTS.md" "$SKILLS_DIR/spec-writer/SKILL.md" "$SKILLS_DIR/dev-bugfix-workflow/SKILL.md")
for file in "${RULE_FILES[@]}"; do
    for term in "fresh clone" "Never push directly" "one commit per" "learn_add"; do
        if ! grep -q "$term" "$file"; then
            echo "  ✗ $file missing rule: $term"
            exit 1
        fi
    done
    echo "  ✓ $file has fresh-clone, PR and memory rules"
done

if ! grep -q "Bugfix spec" "$SKILLS_DIR/spec-writer/SKILL.md"; then
    echo "  ✗ spec-writer has no bugfix spec mode"
    exit 1
fi
if ! grep -q "Write spec artifacts only" "$SKILLS_DIR/spec-writer/SKILL.md"; then
    echo "  ✗ spec-writer is not artifact-only"
    exit 1
fi
if grep -q "Implementation (development mode)" "$SKILLS_DIR/spec-writer/SKILL.md"; then
    echo "  ✗ spec-writer still owns implementation"
    exit 1
fi
if ! grep -q "skill_search" "$BUGFIX_SKILL"; then
    echo "  ✗ Bugfix workflow does not load spec-writer through skill_search"
    exit 1
fi
echo "  ✓ Bugfix workflow loads spec-writer through skill_search"

if ! grep -q "Graph context" "$SKILLS_DIR/spec-writer/SKILL.md"; then
    echo "  ✗ spec-writer does not require graph context"
    exit 1
fi
if ! grep -q "This skill handles both development tasks and bug fixes through one workflow" "$BUGFIX_SKILL"; then
    echo "  ✗ dev-bugfix-workflow does not cover both task types"
    exit 1
fi
if ! grep -q "The only bifurcation" "$BUGFIX_SKILL"; then
    echo "  ✗ dev-bugfix-workflow does not define the single bifurcation"
    exit 1
fi
if ! grep -q "repository name" "$BUGFIX_SKILL"; then
    echo "  ✗ dev-bugfix-workflow does not ask for a repository name"
    exit 1
fi
if ! grep -q "repository name" "$SKILLS_DIR/codebase-creation/SKILL.md"; then
    echo "  ✗ codebase-creation does not confirm the repository name"
    exit 1
fi
if ! grep -q "product name" "$SKILLS_DIR/codebase-creation/SKILL.md"; then
    echo "  ✗ codebase-creation does not propose the product name"
    exit 1
fi
if ! grep -q "Automated review gates — run before human review" "$BUGFIX_SKILL"; then
    echo "  ✗ dev-bugfix-workflow does not run automated reviews before human review"
    exit 1
fi
if ! grep -q "Never offer \"approve and build\" while an automated gate is unrun or failing" "$BUGFIX_SKILL"; then
    echo "  ✗ dev-bugfix-workflow does not block early approval"
    exit 1
fi
if ! grep -q "Never ask for human review or approval" "$SKILLS_DIR/spec-writer/SKILL.md"; then
    echo "  ✗ spec-writer does not return control before human review"
    exit 1
fi
if ! grep -q "human approval request" "AGENTS.md"; then
    echo "  ✗ AGENTS.md does not require automated reviews first"
    exit 1
fi
echo "  ✓ Automated reviews run before human review"

if ! grep -q "sync_repo_skills" "scripts/fetch-deps.sh"; then
    echo "  ✗ fetch-deps.sh does not sync repo-authored skills"
    exit 1
fi
if ! grep -q -- "--repo-skills-only" "scripts/fetch-deps.sh"; then
    echo "  ✗ fetch-deps.sh has no repo-skills-only mode"
    exit 1
fi
if [ ! -f "scripts/install.sh" ]; then
    echo "  ✗ scripts/install.sh is missing"
    exit 1
fi
if ! sh -n "scripts/install.sh"; then
    echo "  ✗ scripts/install.sh has invalid shell syntax"
    exit 1
fi
if ! grep -q "fetch-deps.sh" "scripts/install.sh" || ! grep -q "KIRO_AGENTS_DIR" "scripts/install.sh"; then
    echo "  ✗ install.sh does not install dependencies and the agent"
    exit 1
fi
echo "  ✓ fetch-deps.sh and install.sh are present"

# 10. Run the repo-skills installer and verify the pipeline skills
echo
echo "Checking repo skill installation..."
TEST_SKILLS_DIR="$PWD/.test-skills-$$"
mkdir -p "$TEST_SKILLS_DIR"
trap 'rm -rf "$TEST_SKILLS_DIR"' EXIT
KIROCREW_SKILLS="$TEST_SKILLS_DIR" sh scripts/fetch-deps.sh --repo-skills-only >/dev/null
for skill in spec-writer dev-bugfix-workflow codebase-creation design-quality-review; do
    if [ ! -f "$TEST_SKILLS_DIR/$skill/SKILL.md" ]; then
        echo "  ✗ Installer did not copy $skill"
        exit 1
    fi
    echo "  ✓ Installer copied $skill"
done

# 11. Run install.sh in an isolated agent/skills directory
echo
echo "Checking one-command install..."
TEST_INSTALL_ROOT="$PWD/.test-install-$$"
mkdir -p "$TEST_INSTALL_ROOT/agents" "$TEST_INSTALL_ROOT/skills"
trap 'rm -rf "$TEST_SKILLS_DIR" "$TEST_INSTALL_ROOT"' EXIT
KIRO_AGENTS_DIR="$TEST_INSTALL_ROOT/agents" KIROCREW_SKILLS="$TEST_INSTALL_ROOT/skills" sh scripts/install.sh --repo-skills-only >/dev/null
if [ ! -f "$TEST_INSTALL_ROOT/agents/superbuilder.json" ]; then
    echo "  ✗ install.sh did not install the agent"
    exit 1
fi
if ! cmp -s "agents/superbuilder.json" "$TEST_INSTALL_ROOT/agents/superbuilder.json"; then
    echo "  ✗ installed agent differs from the source"
    exit 1
fi
if [ ! -f "$TEST_INSTALL_ROOT/skills/dev-bugfix-workflow/SKILL.md" ]; then
    echo "  ✗ install.sh did not install the skills"
    exit 1
fi
echo "  ✓ install.sh installed the agent and skills"

printf 'old agent\n' > "$TEST_INSTALL_ROOT/agents/superbuilder.json"
KIRO_AGENTS_DIR="$TEST_INSTALL_ROOT/agents" KIROCREW_SKILLS="$TEST_INSTALL_ROOT/skills" sh scripts/install.sh --repo-skills-only >/dev/null
if ! ls "$TEST_INSTALL_ROOT/agents/"superbuilder.json.bak.* >/dev/null 2>&1; then
    echo "  ✗ install.sh did not back up an existing agent"
    exit 1
fi
echo "  ✓ install.sh backed up the existing agent"

if ! grep -q "US-1 Task intake and research" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing shared task intake"
    exit 1
fi
if ! grep -q "Shared task intake (superbuilder agent)" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing shared task intake"
    exit 1
fi
if ! grep -q "US-12 Fresh clone for every task and PR" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing fresh-clone story"
    exit 1
fi
if ! grep -q "T12 | Fresh clone for every new task and PR" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing fresh-clone tradeoff"
    exit 1
fi
if ! grep -q "US-13 Repo-authored skill installation" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing repo-skill installation story"
    exit 1
fi
if ! grep -q "T13 | Install repo-authored pipeline skills" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing skill-installation tradeoff"
    exit 1
fi
if ! grep -q "US-14 One workflow with one bifurcation" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing one-workflow story"
    exit 1
fi
if ! grep -q "T14 | One workflow with one bifurcation" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing one-workflow tradeoff"
    exit 1
fi
if ! grep -q "US-15 One-command install" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing one-command install story"
    exit 1
fi
if ! grep -q "T15 | One .*scripts/install.sh" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing install-script tradeoff"
    exit 1
fi
if ! grep -q "US-16 Automated reviews before human approval" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing automated-review ordering"
    exit 1
fi
if ! grep -q "T16 | Run all automated review gates before human review" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing automated-review tradeoff"
    exit 1
fi
if ! grep -q "US-17 Repository name for a new codebase" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing repository-name story"
    exit 1
fi
if ! grep -q "T17 | Ask for the repository name" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing repository-name tradeoff"
    exit 1
fi
if ! grep -q "US-10 Pull-request delivery" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing PR delivery story"
    exit 1
fi
if ! grep -q "US-18 Functional PR budget" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing functional PR budget"
    exit 1
fi
if ! grep -q "US-19 Design-quality review gate" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing design-quality review gate"
    exit 1
fi
if ! grep -q "US-20 Product vision and design evidence" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing product-vision evidence"
    exit 1
fi
if ! grep -q "US-21 Main-branch PR delivery and per-PR reviews" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing main-branch PR discipline"
    exit 1
fi
if ! grep -q "US-22 Named values and native platform features" ".kiro/specs/superbuilder-agent/requirements.md"; then
    echo "  ✗ Requirements missing native-feature checks"
    exit 1
fi
if ! grep -q "T21 | Require every PR to target the default branch" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing PR-delivery tradeoff"
    exit 1
fi
if ! grep -q "T22 | Require named values and native platform features" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing native-feature tradeoff"
    exit 1
fi
if [ ! -f "docs/adr/0018-pr-delivery-and-review-discipline.md" ]; then
    echo "  ✗ ADR-0018 is missing"
    exit 1
fi
if ! grep -q "Per-PR review bundle" "$BUGFIX_SKILL"; then
    echo "  ✗ Workflow lacks the per-PR review bundle"
    exit 1
fi
if ! grep -q "Native platform features" "$SKILLS_DIR/design-quality-review/SKILL.md"; then
    echo "  ✗ Design-quality review does not check native features"
    exit 1
fi
if ! grep -q "T20 | Add product-vision and design-evidence checks" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing product-vision evidence tradeoff"
    exit 1
fi
if [ ! -f "docs/adr/0016-product-vision-and-design-evidence.md" ]; then
    echo "  ✗ ADR-0016 is missing"
    exit 1
fi
if ! grep -q "Deployment fit" "$SKILLS_DIR/design-quality-review/SKILL.md"; then
    echo "  ✗ Design-quality review does not check deployment fit"
    exit 1
fi
if ! grep -qi "time-box spikes" "$BUGFIX_SKILL"; then
    echo "  ✗ Workflow does not time-box technical spikes"
    exit 1
fi
if ! grep -q "T19 | Add design-quality review" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing design-quality tradeoff"
    exit 1
fi
if [ ! -f "skills/design-quality-review/SKILL.md" ] || [ ! -f "docs/adr/0015-design-quality-review.md" ]; then
    echo "  ✗ Design-quality skill or ADR-0015 is missing"
    exit 1
fi
if ! grep -q "T18 | Split work into functional slices" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing functional PR budget tradeoff"
    exit 1
fi
if [ ! -x "scripts/pr_budget.py" ] || [ ! -f "tests/unit/test_pr_budget.py" ]; then
    echo "  ✗ PR budget script or its unit tests are missing"
    exit 1
fi
if [ ! -f "docs/adr/0014-functional-pr-budget.md" ]; then
    echo "  ✗ ADR-0014 is missing"
    exit 1
fi
if ! grep -q "T10 | Feature branch, PR" ".kiro/specs/superbuilder-agent/design.md"; then
    echo "  ✗ Design missing PR tradeoff"
    exit 1
fi
echo "  ✓ Spec records the PR delivery contract"

echo
echo "=== All tests passed ==="
echo
echo "Summary:"
echo "  • Agent definition is valid JSON"
echo "  • All resource paths exist"
echo "  • spec-writer, dev-bugfix-workflow, design-quality-review and codebase-creation are present"
echo "  • Prompt asks for codebase and knowledge-base context"
echo "  • Every new task and PR starts from a fresh clone"
echo "  • Repo-authored skills install into the crew store"
echo "  • Installed skills load by key with skill_search"
echo "  • One workflow runs development and bug fixes"
echo "  • spec-writer only writes artifacts"
echo "  • Graph context precedes the bugfix spec"
echo "  • Automated reviews run before human approval"
echo "  • New codebases ask for a repository name before scaffolding"
echo "  • PR-only delivery uses one squashed commit per PR"
echo "  • Functional PR slices include tests and stay within 300 changed lines"
echo "  • Design-quality review checks patterns, refactoring and platform APIs"
echo "  • Product vision, mockups and spikes feed the design before approval"
echo "  • Every PR targets main, contains one slice and passes five reviews"
echo "  • Named constants and native platform features replace custom machinery"
echo "  • learn_add is available for durable lessons"
echo
echo "The agent can:"
echo "  1. Read skills via file://skills/** resource"
echo "  2. Search skills via skill_search tool"
echo "  3. Route bug and development tasks"
echo "  4. Use spec-writer for every spec artifact"
echo "  5. Execute the pipeline with fs_read, fs_write and execute_bash"

# Every agent that lists @kirocrew-core must define that server
for f in agents/*.json; do
    if jq -e '.tools[]? | select(startswith("@kirocrew-core"))' "$f" >/dev/null 2>&1; then
        if ! jq -e '.mcpServers["kirocrew-core"]' "$f" >/dev/null 2>&1; then
            echo "✗ $f lists @kirocrew-core but does not define it in mcpServers"
            exit 1
        fi
    fi
done
echo "✓ Every agent that lists @kirocrew-core defines it"
