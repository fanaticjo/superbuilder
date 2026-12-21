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
AGENT_SRC="$ROOT/agents/superbuilder.json"
AGENT_DIR="${KIRO_AGENTS_DIR:-$HOME/.kiro/agents}"
AGENT_DEST="$AGENT_DIR/superbuilder.json"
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

if [ ! -f "$AGENT_SRC" ]; then
  echo "agent definition not found: $AGENT_SRC" >&2
  exit 1
fi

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

echo "agent superbuilder -> $AGENT_DEST"
echo "done. Open Customize -> Custom agents, or run: kiro-cli chat --agent superbuilder"
