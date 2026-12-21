# ADR 0012 — Automated reviews run before human review

- **Status**: accepted (user correction, 2026-12-21)
- **Context**: In a Quip-style design-document session, the agent wrote the
  spec and asked for approval before it ran the remaining reviewers. That put
  avoidable review work on the human and let an incomplete spec look ready.
- **Decision**: Immediately after `spec-writer` writes the artifacts, run every
  automated review gate: `grill-with-docs`, `sr-engineer`, `ponytail` and
  `asd-ste100`. Apply accepted findings and re-run the affected gates. Only
  after all gates pass, present the spec and review log to the human.
  Human document comments are review input: apply them, re-run the affected
  gates, update the review log, and present the spec again. Never offer
  approve-and-build options while a gate is unrun or failing. If a reviewer is
  unavailable, run the same review in-session and record it.
- **Consequences**: Humans review a spec that has already passed the automated
  lenses, and their comments trigger another automated pass. This matches a
  collaborative document flow without removing the human approval gate. The
  cost is more agent work before the first human review, which is the intended
  tradeoff.
