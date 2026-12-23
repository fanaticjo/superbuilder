# ADR 0014 — Small functional PRs with a measured line budget

- **Status**: accepted (user lesson, 2026-12-23)
- **Context**: mdquip PR #1 carried 15,423 additions across 94 files. The
  reviewers passed it, but human review then found design problems. A delivery
  rule that only requires a branch, a PR and one commit does not make the
  change reviewable. Layer-by-layer or whole-feature PRs also hide design
  problems until the whole system exists.
- **Decision**: Plan implementation as functional slices. Each slice delivers
  one usable behavior with its unit and integration tests and opens its own PR
  before the next slice starts. Target 200 changed lines and cap every PR at
  300, counting additions plus deletions and including tests. Use
  `scripts/pr_budget.py` to measure the diff. Only named, reproducible
  generated files can be excluded; tests never can. Split an oversized PR
  instead of opening it.
- **Consequences**: Reviews stay small and each PR can be tested on its own.
  Planning must happen before implementation, and a large feature needs more
  PRs. Generated files are explicit exclusions rather than invisible bulk.
