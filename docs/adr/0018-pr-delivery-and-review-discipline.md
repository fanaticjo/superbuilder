# ADR 0018 — Main-branch PRs, isolated slices and per-PR review evidence

- **Status**: accepted (user lessons, 2026-12-26)
- **Context**: [mdquip PR #39](https://github.com/fanaticjo/mdquip/pull/39)
  showed 12,629 additions because its branch also carried earlier stack
  slices. [Onward PR #15](https://github.com/fanaticjo/onward/pull/15) showed
  #14's changes again after a squash merge because the next branch was not
  rebased. [Onward PR #16](https://github.com/fanaticjo/onward/pull/16) also
  targeted another feature branch. Human comments then repeated the same
  magic-value and abstraction findings. mdquip needed
  [PR #43](https://github.com/fanaticjo/mdquip/pull/43) to replace the custom
  page-token format from [PR #11](https://github.com/fanaticjo/mdquip/pull/11)
  with DynamoDB's native paging and the SDK's JSON.
- **Decision**: Every PR targets the protected default branch and contains
  only its own slice against the latest default branch. Start each slice from
  that branch, and rebase remaining work after every merge. Never open a
  chain of unmerged slices. Before a PR opens or updates, run
  `ponytail-review`, `design-quality-review`, both thermo-nuclear reviews and
  `sr-engineer` on the actual PR diff. Apply findings and post the verdicts
  and fixes in the PR. Use named constants for magic values. Use native
  platform features, including DynamoDB paging, before a custom abstraction.
- **Consequences**: A PR's GitHub diff is now the unit of review and budget.
  Earlier slices cannot hide inside a later PR. Reviews happen before human
  review and leave evidence in the PR. Native APIs remove custom pagination
  and key-format code. A feature branch is never a PR base.
