# ADR 0010 — One workflow with one bifurcation; spec-writer writes artifacts only

- **Status**: accepted (user steering, 2026-12-21)
- **Context**: `spec-writer` had grown into a full development pipeline, while
  `dev-bugfix-workflow` was bug-only. Development and bug work share most
  stages: context, research, graph context, review, approval, implementation,
  post-implementation passes and PR delivery. Keeping separate workflows would
  duplicate those stages.
- **Decision**: `dev-bugfix-workflow` runs both development tasks and bug fixes
  through one workflow. The bifurcation contains only bug reproduction and
  root-cause analysis, the spec artifact type, and the test types. `spec-writer`
  writes spec artifacts only: requirements/design/tasks for development and
  bugfix.md for bugs. It does not research, graphify, review, approve, implement
  or test. The workflow supplies evidence and owns the process.
- **Consequences**: One workflow covers both task types, and the shared stages
  stay consistent. Bug-specific behavior remains explicit without a separate
  development pipeline. Spec-writing rules live in one skill, while process
  rules live in `dev-bugfix-workflow`.
