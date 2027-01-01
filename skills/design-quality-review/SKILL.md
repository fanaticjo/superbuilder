---
name: design-quality-review
description: Review a design or code diff for refactoring smells, design-pattern fit, class responsibility, duplicated contracts and canonical platform abstractions. Use for "design review", "refactoring review", "design patterns", "clean up this design", "best practices", and before approving any non-trivial design or implementation.
triggers: design review, refactoring review, design patterns, refactoring, clean up this design, best practices, class design, code structure
inject_on_trigger: false
---

# Design-quality review

Review the design, not only the diff's local style. Find concrete structural
problems and the smallest refactoring that removes their cause. A pattern is a
tool, not a target.

## Scope

- **Spec gate:** read requirements, design and the existing code or platform
  choices. Check every significant design choice before approval.
- **Post-implementation:** read the full diff, surrounding classes, callers,
  tests and API models. Do not report only line-level issues.
- Trace each contract end to end: source model, API shape, service, persistence
  and client. Report findings with `file:line`.
- Use the project's canonical library before accepting hand-rolled machinery.

## Required checks

1. **Single source of truth.** Flag duplicate request/response models, parallel
   schemas and mappings that must change together. Name the canonical source.
   For APIs, generate server types, clients and SDKs from one contract model.
   Avoid handwritten duplicates.
2. **Class responsibility.** Flag classes that own unrelated configuration,
   orchestration, mapping or persistence. Prefer cohesive classes and direct
   dependencies over nested or pass-through wrappers.
3. **Refactoring smells.** Check long methods, large classes, duplicate code,
   long parameter lists, primitive obsession, data clumps, feature envy,
   divergent change, shotgun surgery and speculative generality.
4. **Pattern fit.** Match a force to a pattern before naming one:
   - repeated policy or algorithm conditionals: Strategy
   - behavior that changes by lifecycle state: State
   - tree operations: Composite or a small tree value
   - an incompatible external API: Adapter
   - genuinely complex construction: Factory or Builder
   Reject a pattern that adds more indirection than it removes.
5. **Refactoring move.** Name the smallest applicable move: Extract Method,
   Extract Class, Move Method, Decompose Conditional, Introduce Parameter
   Object, Replace Conditional with Polymorphism, or Replace Magic Number
   with Symbolic Constant.
6. **Collections and limits.** Check caller-controlled pagination, page-token
   tests, bounded reads and named constants for prefixes, indexes, headers,
   limits and status values.
7. **Atomicity.** Trace related writes and check-then-act sequences. Identify
   the invariant, the concurrent actors and the conditional write, aggregate
   counter or transaction that protects it.
8. **Public contracts.** Require a one-line contract comment for each new
   public method unless its signature is already complete. Record parameters,
   return values, errors and side effects when they are not obvious.
9. **Tests.** Require a test that fails when each reported design rule breaks.
   Cross-component mappings, pagination and concurrency need integration
   tests, not only unit tests with mocks.
10. **Deployment fit.** Compare choices on product needs: runtime cost, scale,
    support, team skills, cold starts, connection limits and distributed state.
    Do not use an earlier project's architecture as the baseline. Require a
    measured spike for an uncertain compatibility or performance claim.
    **Runtime fit.** Require the deployment and technology diagram (design
    2a) and the runtime fit matrix (2b). Every diagram box needs a matrix row.
    Each row says how the chosen runtime treats a framework feature (health
    check, cookies and headers, IAM calls, generated names, limits) and cites a
    `poc.md` result. A blank row, or one without a POC result, is a finding.
    Emulators do not check IAM or event formats, so they do not count.
11. **Access and runtime clarity.** Name the identity-verification rule,
    membership and role store, session store and workspace-switching behavior.
    Link accounts only with provider-verified email. Label in-process calls,
    queues and transaction boundaries in the design.
12. **Data model and diagrams.** Require an ER diagram and C4 context,
    container, component and detailed-flow diagrams. Challenge redundant
    tables, duplicate state and unclear names.
13. **Named values.** Replace magic values with named constants or a dedicated
    SQL/constants class. Check SQL, claim names, routes, messages, header
    names, key prefixes, attribute names, limits and batch sizes. Check tests
    too.
14. **Native platform features.** Before custom pagination, key encoding,
    retries, mapping or a wrapper, check the platform's native API. Use the
    native feature or document the concrete limitation that blocks it. A
    wrapper that only renames a native call is a finding.
15. **Rate limiting.** Require design section 2c and check it against
    ADR-0020, which holds the rules. Fail a design that has no 2c, names no
    API type, skips the WAF without a tradeoff row, leaves an operation
    without a configured limiter and per-caller override, uses a fixed window
    at the application layer without a tradeoff row, leaves polling without a limiter,
    has no limiter-failure rule and reason for an operation, lists an
    outbound call without the provider limit, retry budget and breaker, or
    uses a shared-store bucket without a `poc.md` result.

## Java and AWS checks

- Compare handwritten DTOs with Smithy or other contract models. Keep one
  source of truth or document why a separate boundary type is necessary.
- Give each cohesive `@ConfigurationProperties` prefix its own class.
- Prefer the DynamoDB Enhanced Client for typed item mapping. Justify any
  low-level `AttributeValue` mapping with a concrete limitation.
- Check that every list operation follows the API pagination contract.
- Use native DynamoDB paging: `Limit` with `LastEvaluatedKey` and
  `ExclusiveStartKey`, or the Enhanced Client's `Page` and `Paginated` APIs.
  Serialize the key only for HTTP, using the SDK's own JSON. Do not write a
  custom pagination loop or key format without a documented limitation.
- Check multi-item invariants for transactions or another atomic mechanism.
- Check new public methods for contract comments and magic values for named
  constants.

## Evidence and output

Use [refactoring.guru smells](https://refactoring.guru/refactoring/smells),
[techniques](https://refactoring.guru/refactoring/techniques) and
[patterns](https://refactoring.guru/design-patterns) as references. Cite the
platform's primary documentation for platform choices.

For every finding give:

- `file:line`, severity and the concrete change or failure scenario
- the smell, force or broken invariant
- the smallest refactoring or pattern that removes it
- the test that proves the result
- the reference used

Treat duplicated contracts, mixed responsibilities, bypassed canonical
platform APIs, unbounded list reads and unprotected multi-write invariants as
approval blockers. Do not pad the report with style-only findings.

End with `Verdict: APPROVE` or `Verdict: CHANGES` and one line naming what was
not checked.
