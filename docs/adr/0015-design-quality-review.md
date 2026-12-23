# ADR 0015 — Add a design-quality review gate

- **Status**: accepted (user lesson, 2026-12-23)
- **Context**: mdquip PR #1 passed `ponytail` and
  `thermo-nuclear-code-quality-review`, but human review then found duplicate
  API models, mixed configuration responsibilities, low-level persistence
  mapping, magic values, unbounded folder reads and missing method contracts.
  Ponytail optimizes for less code. Thermo-nuclear checks generic structural
  regressions and large files. Neither requires a design-pattern and
  refactoring pass or checks the platform's canonical abstractions.
- **Decision**: Add the model-invoked `design-quality-review` skill and run it
  at the spec gate and on the implementation diff. It checks class
  responsibility, duplicated contracts, refactoring smells, pattern fit,
  canonical platform APIs, pagination, atomicity, public contracts and tests.
  It cites refactoring.guru and platform documentation. Patterns are optional
  tools: a pattern must remove more complexity than it adds.
- **Consequences**: Design findings become explicit review evidence instead of
  relying on a reviewer's taste or file-size heuristics. The extra gate costs
  review time and can reject simple code when a canonical abstraction is
  clearer. Pattern-for-pattern's-sake remains a finding.
