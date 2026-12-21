# ADR 0008 — Save durable lessons in memory

- **Status**: accepted (user ruling, 2026-12-21)
- **Context**: A correction or important lesson left only in chat can be lost in
  a later session. Saving every detail, however, creates noise and can expose
  sensitive values.
- **Decision**: Save durable user corrections, preferences and important
  reusable lessons with `learn_add` as soon as they occur. Include what to do
  and what to avoid. Exclude secrets and one-off task details. Record
  project-specific decisions in the spec or an ADR as well as memory.
- **Consequences**: Future sessions can recall user-level lessons. The repo
  remains the reviewable source for project decisions. Memory does not replace
  specs or ADRs.
