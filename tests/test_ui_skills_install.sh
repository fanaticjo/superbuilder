#!/bin/bash
# Integration (network): fetch-deps.sh installs the 11 UI skills.
# Run: RUN_NETWORK=1 bash tests/test_ui_skills_install.sh
set -e
[ "${RUN_NETWORK:-}" = "1" ] || { echo "skip: set RUN_NETWORK=1"; exit 0; }
STORE=$(mktemp -d)
KIROCREW_SKILLS="$STORE" sh scripts/fetch-deps.sh --skills-only >/dev/null
for skill in refactoring-ui web-typography ux-heuristics design-everyday-things apple-design microinteractions top-design lean-ux steve-jobs-design-review ui-ux-pro-max impeccable; do
  [ -f "$STORE/$skill/SKILL.md" ] || { echo "✗ $skill not installed"; exit 1; }
done
echo "✓ 11 UI skills installed in $STORE"
