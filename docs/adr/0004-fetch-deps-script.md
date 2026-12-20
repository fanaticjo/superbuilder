# ADR 0004 — External sources come from git clones via fetch-deps.sh

- **Status**: accepted (amends ADR 0003; supersedes vendoring)
- **Context**: vendoring graphify (and hand-copying skill folders each time they
  change) duplicates upstream content in this repo and makes refreshes manual.
- **Decision**: `scripts/fetch-deps.sh` clones every external source once into
  the gitignored `.deps/` directory and refreshes each with
  `git pull --ff-only`; it syncs the skills superbuilder uses from those clones
  into the KiroCrew skills store, and installs the graphify engine from PyPI
  (`graphifyy`) as the `graphify` console script. The repo keeps only what it
  authors: specs, templates, its own skills, the reviewer agent, the runner and
  tests.
- **Consequences**: one command refreshes all third-party content; upstream
  commits are the changelog; the clone itself stays out of git history; the
  runner keeps working because the CLI install is unchanged. Losing the network
  means no refresh, but the installed skills and CLI keep working.
