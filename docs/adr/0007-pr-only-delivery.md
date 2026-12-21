# ADR 0007 — Pull-request delivery with one squashed commit

- **Status**: accepted (user ruling, 2026-12-21)
- **Context**: Direct pushes to a mainline branch bypass review. Leaving every
  review revision as a separate commit also makes the final pull request harder
  to review and revert.
- **Decision**: Never push directly to `main`, `master` or `mainline`. Work on a
  feature branch and open a pull request. Keep one commit per pull request:
  squash before opening it, then amend or squash review revisions into that
  same commit. Update only the feature branch with
  `git push --force-with-lease origin <feature-branch>`. Never force-push a
  protected branch.
- **Consequences**: Mainline changes have a review point and required checks.
  Each PR has one reviewable unit. The feature branch history is intentionally
  rewritten; protected branch history is not.
