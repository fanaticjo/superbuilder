# ADR 0011 — One install script for dependencies and the agent

- **Status**: accepted (user request, 2026-12-21)
- **Context**: `scripts/fetch-deps.sh` installed external sources and skills, but
  installing the agent still required a separate manual copy into
  `~/.kiro/agents/`. A new collaborator had to know both commands and the
  destination path.
- **Decision**: Add `scripts/install.sh` as the one-command installer. It runs
  `fetch-deps.sh`, then copies `agents/superbuilder.json` into
  `${KIRO_AGENTS_DIR:-$HOME/.kiro/agents}/superbuilder.json`. It backs up a
  different existing agent file before replacing it. `KIRO_AGENTS_DIR` supports
  project-local installs and restricted environments. `KIROCREW_SKILLS` is
  passed through to `fetch-deps.sh`.
- **Consequences**: A new user runs one command to install dependencies, skills
  and the agent. Existing agent files are preserved as backups. The installer
  still depends on `fetch-deps.sh` for external sources and skills, and on the
  user's terminal having permission to write the chosen agent directory.
