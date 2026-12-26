# ADR 0016 — Review product vision and design evidence before approval

- **Status**: accepted (user lessons, 2026-12-25)
- **Context**: The Onward product-vision and spec review found scope conflicts,
  undefined roles, missing diagrams, unclear access storage, deployment-cost
  questions and an unverified API-generator assumption. A written spec alone
  did not make those decisions reviewable. Comparing a framework with an
  earlier project also hid the product's real deployment needs.
- **Decision**: Before requirements, review a new product's vision for release
  gaps, roles, business rules and non-goals. For a UI-heavy product, review a
  clickable mockup before final spec approval. Time-box spikes for uncertain
  library, runtime or deployment claims. Require one API contract source,
  explicit access and runtime boundaries, ER and C4 diagrams, deployment-fit
  tradeoffs and a simple data model. Spec-writer records the supplied evidence;
  the workflow owns research, mockups and spikes.
- **Consequences**: Reviewers see the product and its runtime behavior before
  code exists. Risky assumptions get evidence instead of fallback plans.
  Product-specific choices stay in the product spec, while these checks remain
  reusable. A mockup or spike can change the design before approval.
