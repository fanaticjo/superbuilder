#!/bin/bash
# Contract: UI skills are fetched, never vendored.
set -e
FETCH=scripts/fetch-deps.sh
UI_SKILLS="refactoring-ui web-typography ux-heuristics design-everyday-things apple-design microinteractions top-design lean-ux steve-jobs-design-review ui-ux-pro-max impeccable"

for repo in jaywilburn/refactoring-ui-skill wondelai/skills dickwu/apple-design-skill nextlevelbuilder/ui-ux-pro-max-skill pbakaus/impeccable; do
  grep -q "github.com/$repo|" "$FETCH" || { echo "✗ fetch-deps.sh misses repo $repo"; exit 1; }
done
echo "✓ fetch-deps.sh lists 5 UI repos"

for skill in $UI_SKILLS; do
  grep -E '^https://' "$FETCH" | cut -d'|' -f3 | tr ' ' '\n' | grep -qE "(^|[ /])$skill\$" \
    || { echo "✗ fetch-deps.sh misses skill path for $skill"; exit 1; }
  [ ! -e "skills/$skill" ] || { echo "✗ skills/$skill is vendored"; exit 1; }
done
echo "✓ 11 UI skill paths listed, none vendored"

# ui-design names every lens skill and is installed with the repo skills.
DESIGN=skills/ui-design/SKILL.md
[ -f "$DESIGN" ] || { echo "✗ $DESIGN missing"; exit 1; }
head -2 "$DESIGN" | grep -q '^name: ui-design$' || { echo "✗ ui-design frontmatter"; exit 1; }
for skill in $UI_SKILLS; do
  grep -q "\`$skill\`" "$DESIGN" || { echo "✗ ui-design does not name $skill"; exit 1; }
done
echo "✓ ui-design names all 11 skills"
grep -q 'codebase-creation ui-design; do' "$FETCH" || { echo "✗ ui-design not synced"; exit 1; }
STORE=$(mktemp -d)
KIROCREW_SKILLS="$STORE" sh "$FETCH" --repo-skills-only >/dev/null
[ -f "$STORE/ui-design/SKILL.md" ] || { echo "✗ ui-design not installed"; exit 1; }
echo "✓ --repo-skills-only installs ui-design"
