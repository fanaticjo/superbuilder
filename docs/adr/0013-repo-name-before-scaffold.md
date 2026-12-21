# ADR 0013 — Ask for the repository name before scaffolding

- **Status**: accepted (user lesson, 2026-12-21)
- **Context**: A new codebase has no repository name until the agent creates
  one. Inferring a name from the product or spec can produce a repository the
  user did not choose, and renaming it later is avoidable work.
- **Decision**: When no codebase exists, ask for the repository name after spec
  approval and before scaffolding. If the product name is final, propose it as
  the repository name and ask the user to confirm it. If the product name is
  not final, ask what the repository should be called. Do not invent a name.
  Record the chosen name in `tasks.md` and the design, and use it for the local
  directory and remote repository.
- **Consequences**: The user chooses the repository name before any files or
  remotes are created. A finalized product name becomes the default instead of
  a silent choice. The cost is one question at the start of implementation.
