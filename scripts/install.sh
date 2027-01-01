#!/bin/sh
# Install superbuilder: fetch dependencies, sync skills, install the agent.
#
# Usage: sh scripts/install.sh [--skills-only|--repo-skills-only]
#
# Environment:
#   KIRO_AGENTS_DIR  agent destination (default: ~/.kiro/agents)
#   KIROCREW_SKILLS  skills destination (passed to fetch-deps.sh)

set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
AGENTS="superbuilder ui-agent sr-engineer"
AGENT_DIR="${KIRO_AGENTS_DIR:-$HOME/.kiro/agents}"
MODE=${1:-}

case "$MODE" in
  ""|--skills-only|--repo-skills-only) ;;
  -h|--help)
    echo "Usage: sh scripts/install.sh [--skills-only|--repo-skills-only]"
    echo "Environment: KIRO_AGENTS_DIR (default: ~/.kiro/agents)"
    echo "             KIROCREW_SKILLS (passed to fetch-deps.sh)"
    exit 0
    ;;
  *)
    echo "Unknown option: $MODE" >&2
    echo "Usage: sh scripts/install.sh [--skills-only|--repo-skills-only]" >&2
    exit 2
    ;;
esac

for agent in $AGENTS; do
  if [ ! -f "$ROOT/agents/$agent.json" ]; then
    echo "agent definition not found: $ROOT/agents/$agent.json" >&2
    exit 1
  fi
done

echo "== install dependencies and skills"
if [ -n "$MODE" ]; then
  sh "$ROOT/scripts/fetch-deps.sh" "$MODE"
else
  sh "$ROOT/scripts/fetch-deps.sh"
fi

echo "== install agent"
if ! mkdir -p "$AGENT_DIR" 2>/dev/null; then
  echo "cannot create agent directory: $AGENT_DIR" >&2
  echo "Set KIRO_AGENTS_DIR to a writable directory, or run from a terminal outside the sandbox." >&2
  exit 1
fi

for agent in $AGENTS; do
  AGENT_SRC="$ROOT/agents/$agent.json"
  AGENT_DEST="$AGENT_DIR/$agent.json"
  if [ -f "$AGENT_DEST" ] && ! cmp -s "$AGENT_SRC" "$AGENT_DEST"; then
    backup="$AGENT_DEST.bak.$(date +%Y%m%d%H%M%S).$$"
    cp "$AGENT_DEST" "$backup"
    echo "backup $backup"
  fi

  if ! cp "$AGENT_SRC" "$AGENT_DEST" 2>/dev/null; then
    echo "cannot write $AGENT_DEST" >&2
    echo "Set KIRO_AGENTS_DIR to a writable directory, or run from a terminal outside the sandbox." >&2
    exit 1
  fi
  echo "agent $agent -> $AGENT_DEST"
done
echo "done. Open Customize -> Custom agents, or run: kiro-cli chat --agent superbuilder"
