# ADR 0005 — Agent routes bug vs feature by reading user's words

- **Status**: accepted; extended by ADR-0006 (shared task intake and spec-writer)
- **Context**: The superbuilder agent has two workflows: spec-writer for
  development tasks, dev-bugfix-workflow for bugs. We need a way to pick the
  right one.
- **Decision**: The agent reads the user's request and looks for signals:
  - Bug signals: "fix", "bug", "broken", "crashes", "error", "defect", "not working"
  - Development signals: "add", "build", "create", "implement", "new", "improve"

  If unclear, the agent asks: "Is this a bug fix or a development task?"

  Once determined, the agent loads the appropriate skill:
  - Bug → `skills/dev-bugfix-workflow/SKILL.md`
  - Development task → `skills/spec-writer/SKILL.md`

  The bugfix workflow always invokes spec-writer for `bugfix.md` (ADR-0006).
  For a complex bug, spec-writer may also add a full requirements/design/tasks
  spec after the bugfix artifact.
- **Alternatives considered**:
  1. User explicitly chooses via CLI flag (`--bug` or `--feature`) — rejected
     because it adds friction; the agent can figure it out from natural language.
  2. Separate agent definitions (superbuilder-bug, superbuilder-feature) —
     rejected because it splits one agent into two; the routing logic is simple
     enough to live in the prompt.
  3. Skills auto-trigger based on frontmatter triggers — rejected because both
     skills have overlapping trigger phrases and the agent needs context to
     decide, not just keyword matching.
- **Consequences**: The agent's prompt now includes routing logic (read user's
  words, detect signals, ask if unclear, load skill). The two skills remain
  separate, but one agent can dispatch to either. ADR-0006 extends this with
  shared intake and mandatory spec-writer use for every spec artifact.
