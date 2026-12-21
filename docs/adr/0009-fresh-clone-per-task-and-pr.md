# ADR 0009 — Fresh clone for every task and PR

- **Status**: accepted (user ruling, 2026-12-21)
- **Context**: A local codebase can carry stale branches, uncommitted changes
  and old remote state. Reusing it for a new task or pull request can hide those
  differences and create avoidable merge conflicts.
- **Decision**: Start every new task and every new PR from a fresh clone of the
  target codebase, even when the codebase already exists locally. Record the
  source path and clone path. Use that clone for the task or PR and its
  revisions. Do not reuse a previous task's checkout. When no codebase exists
  yet, record that fact and create one during implementation.
- **Consequences**: Each task and PR starts from a known repository state. The
  clone is isolated from unrelated local work, and the recorded path makes the
  workspace traceable. The cost is extra clone time and disk use, plus a new
  clone for each task or PR. PR revisions keep their existing clone so review
  context and local test state are not discarded.
