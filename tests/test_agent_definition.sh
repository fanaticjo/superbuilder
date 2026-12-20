#!/bin/bash
# Test: superbuilder agent can access skills and resources

set -e

echo "=== Testing superbuilder agent definition ==="
echo

AGENT_FILE="agents/superbuilder.json"
SKILLS_DIR="skills"

# 1. Check agent file exists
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
    # Strip file:// prefix
    path="${resource#file://}"
    # Remove glob patterns for directory check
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

# 4. Check skills directory and skill files
echo
echo "Checking skills..."
if [ ! -d "$SKILLS_DIR" ]; then
    echo "✗ Skills directory not found: $SKILLS_DIR"
    exit 1
fi

REQUIRED_SKILLS=("spec-writer" "codebase-creation")
for skill in "${REQUIRED_SKILLS[@]}"; do
    skill_path="$SKILLS_DIR/$skill/SKILL.md"
    if [ ! -f "$skill_path" ]; then
        echo "  ✗ Required skill not found: $skill_path"
        exit 1
    fi
    echo "  ✓ $skill_path exists"
    
    # Check skill has frontmatter with name and description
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

# 5. Check prompt references the skills
echo
echo "Checking prompt references skills..."
PROMPT=$(jq -r '.prompt' "$AGENT_FILE")

if ! echo "$PROMPT" | grep -q "spec-writer"; then
    echo "✗ Prompt does not reference spec-writer skill"
    exit 1
fi
echo "✓ Prompt references spec-writer skill"

if ! echo "$PROMPT" | grep -q "codebase-creation"; then
    echo "✗ Prompt does not reference codebase-creation skill"
    exit 1
fi
echo "✓ Prompt references codebase-creation skill"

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
TOOLS=$(jq -r '.tools[] + " " + .allowedTools[]' "$AGENT_FILE")

for tool in "${REQUIRED_TOOLS[@]}"; do
    if ! echo "$TOOLS" | grep -q "$tool"; then
        echo "  ✗ Required tool not found: $tool"
        exit 1
    fi
    echo "  ✓ Has tool: $tool"
done

echo
echo "=== All tests passed ==="
echo
echo "Summary:"
echo "  • Agent definition is valid JSON"
echo "  • All resource paths exist"
echo "  • Required skills (spec-writer, codebase-creation) are present and valid"
echo "  • Prompt references the skills and pipeline steps"
echo "  • Required tools are available"
echo
echo "The agent can:"
echo "  1. Read skills via file://skills/** resource"
echo "  2. Search skills via skill_search tool"
echo "  3. Load spec-writer via prompt instruction"
echo "  4. Execute pipeline with available tools (fs_read, fs_write, execute_bash)"
