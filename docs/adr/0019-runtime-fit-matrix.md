# ADR 0019 — Runtime fit matrix and POC before the design

- **Status**: accepted (user lesson, 2026-12-30)
- **Context**: The first real AWS deploy of mdquip needed PRs #57 to #60.
  Local tests and the AWS Emulator passed. Real Lambda failed on: a missing
  `secretsmanager:ListSecrets` permission (the emulator skips IAM), alarm
  names built from a deploy-time token, three causes of `/health` DOWN
  (discovery client, disk check, no probe fit), and payload 2.0 cookies in
  both directions (`Set-Cookie` must go in the `cookies` field, request
  cookies must be copied back into the `cookie` header). Other gaps came earlier or
  later: the account could not create CloudFront until verified (two failed
  `cdk deploy` runs), in-memory and local DynamoDB hid a table that was not
  ACTIVE yet and a `TransactionConflict` that returned 500, an embedded
  database failed to open its on-disk file, and sign-in failures logged no
  reason. The design had C4 and
  ER diagrams but never checked the framework against the runtime.
- **Decision**: Every design has a deployment and technology diagram (section 2a) that
  shows each selected service, runtime and library, and a runtime fit matrix
  (section 2b).
  Each framework feature the design relies on gets a row: health check,
  cookies and headers, IAM calls, generated names and limits. For a
  non-server runtime, a POC with the real framework runs on the real platform
  before the design is written, and its results go in `poc.md`. The POC uses a
  throwaway stack, no real secrets and a cost cap. `design-quality-review`
  fails a row without a POC result.
- **Consequences**: Runtime gaps show up in design review, not in deploy
  rounds. The emulator stays for logic tests. It does not prove IAM or event
  formats.
