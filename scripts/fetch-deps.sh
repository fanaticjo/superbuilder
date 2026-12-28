#!/bin/sh
# Fetch and refresh every dependency superbuilder uses.
#
# Maintenance model: each external repo is cloned once under .deps/ and updated
# with `git pull --ff-only`. External skills and the repo-authored pipeline
# skills are synced into the KiroCrew skills store, so a re-run refreshes
# installed skills without anyone hand-copying folders. The graphify engine is
# installed as the `graphify` console script (PyPI package `graphifyy`).
#
# Usage: sh scripts/fetch-deps.sh [--skills-only|--repo-skills-only]

set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
DEPS="$ROOT/.deps"
SKILLS_STORE="${KIROCREW_SKILLS:-$HOME/.kiro/crew/skills}"
MODE=${1:-all}

mkdir -p "$DEPS"

clone_or_pull() {
  c_url=$1
  c_dir=$2
  if [ -d "$c_dir/.git" ]; then
    echo "pull  $c_url"
    git -C "$c_dir" pull --ff-only --quiet
  else
    echo "clone $c_url"
    git clone --depth 1 --quiet "$c_url" "$c_dir"
  fi
}

# repo URL|clone dir|skill subpaths (space-separated, relative to clone root)
REPOS='
https://github.com/Graphify-Labs/graphify|graphify|
https://github.com/dietrichgebert/ponytail|ponytail|skills/ponytail skills/ponytail-review skills/ponytail-audit skills/ponytail-debt skills/ponytail-gain skills/ponytail-help skills/ponytail-task-to-pr
https://github.com/cursor/plugins|cursor-plugins|thermos/skills/thermos thermos/skills/thermo-nuclear-review thermos/skills/thermo-nuclear-code-quality-review
https://github.com/mattpocock/skills|mattpocock-skills|skills/engineering/tdd skills/engineering/pr skills/engineering/research skills/engineering/triage skills/engineering/grill-with-docs skills/engineering/domain-modeling skills/productivity/grill-me skills/productivity/grilling
https://github.com/danyuchn/asd-ste100-skill|asd-ste100-skill|
https://github.com/aws/agent-toolkit-for-aws|aws-agent-toolkit|
https://github.com/jaywilburn/refactoring-ui-skill|refactoring-ui-skill|skills/refactoring-ui
https://github.com/wondelai/skills|wondelai-skills|web-typography ux-heuristics design-everyday-things microinteractions top-design lean-ux steve-jobs-design-review
https://github.com/dickwu/apple-design-skill|apple-design-skill|plugin/skills/apple-design
https://github.com/nextlevelbuilder/ui-ux-pro-max-skill|ui-ux-pro-max-skill|.claude/skills/ui-ux-pro-max
https://github.com/pbakaus/impeccable|impeccable|plugin/skills/impeccable
'

sync_skill() {
  s_src=$1
  s_name=$(basename "$s_src")
  echo "skill $s_name"
  mkdir -p "$SKILLS_STORE"
  rm -rf "$SKILLS_STORE/$s_name"
  cp -R "$s_src" "$SKILLS_STORE/$s_name"
}

sync_repo_skills() {
  echo "== sync repo-authored skills into $SKILLS_STORE"
  for s_name in spec-writer dev-bugfix-workflow design-quality-review aws-emulator-testing codebase-creation ui-design; do
    sync_skill "$ROOT/skills/$s_name"
  done
}

if [ "$MODE" = "--repo-skills-only" ]; then
  sync_repo_skills
  echo "done (repo skills only)"
  exit 0
fi

echo "== fetch external repos into $DEPS"
echo "$REPOS" | while IFS='|' read -r url dir skills; do
  [ -n "$url" ] || continue
  clone_or_pull "$url" "$DEPS/$dir"
  [ -n "$skills" ] || continue
  for sub in $skills; do
    sync_skill "$DEPS/$dir/$sub"
  done
done

# root-layout repos whose SKILL.md sits at the clone root: "clone-dir|skill-key"
ROOT_SKILLS='
asd-ste100-skill|asd-ste100
'

echo "$ROOT_SKILLS" | while IFS='|' read -r rdir rkey; do
  [ -n "$rdir" ] || continue
  [ -f "$DEPS/$rdir/SKILL.md" ] || continue
  echo "skill $rkey"
  mkdir -p "$SKILLS_STORE"
  rm -rf "$SKILLS_STORE/$rkey"
  cp -R "$DEPS/$rdir" "$SKILLS_STORE/$rkey"
done

sync_repo_skills

if [ "$MODE" = "--skills-only" ]; then
  echo "done (skills only)"
  exit 0
fi

echo "== install graphify CLI (PyPI: graphifyy)"
python3 -m pip install --user --quiet graphifyy || {
  echo "pip install failed; the vendored-fallback path is gone, install graphifyy manually" >&2
  exit 1
}

echo "done"
