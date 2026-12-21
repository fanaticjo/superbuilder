# ADR 0006 — Shared task intake and one spec-writer

- **Status**: accepted (user ruling, 2026-12-21); amended by ADR-0010
- **Context**: The first workflow draft started as though every request was a
  bug. Bugfix also wrote `bugfix.md` before graph context and did not require the
  spec-writer skill. That mixed task classification, investigation and spec
  writing.
- **Decision**: Every request starts with shared task intake in the superbuilder
  agent. Intake asks for an existing codebase and knowledge base, records the
  answers, and classifies the task as a bug fix or development task from the
  task and supplied context. It asks the user only when the type is unclear.
  The selected workflow then runs research.

  Bug investigation runs reproduce, graphify and root-cause analysis before the
  bugfix spec. ADR-0010 later made `spec-writer` artifact-only and made
  `dev-bugfix-workflow` the complete workflow for both task types.
- **Consequences**: Both task types start with the same context. Bug specs have
  graph evidence. Spec-writing rules exist in one place. The workflow keeps
  ownership of reproduction, root cause, tests and approval.
