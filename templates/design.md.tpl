# Design — {{SPEC_NAME}}

## 1. System overview
{{one paragraph: what the thing is and who drives it}}

## 2. Pipeline / architecture
{{stages in order, as a fenced diagram or numbered list}}
{{C4: context -> containers -> components -> one detailed flow}}
{{mark in-process calls, queues and transaction boundaries}}

## 3. Components
| Component | Responsibility |
|---|---|
| {{path}} | {{one-line job}} |

## 4. Data flow
{{ER diagram with keys and relationships}}
{{name the identity-verification, membership, role and session sources of truth}}
{{name the API contract source for generated server types, clients and SDKs}}
1. {{step}}

## 5. Error and edge behavior
- {{case}}: {{expected behavior}}

## 6. Testing strategy
- Unit: {{what is unit-tested}}
- Integration: {{what crosses components}}
- Functional use case: {{the end-to-end case that proves the spec}}

## 7. Tradeoffs
| # | Choice | Alternatives considered | Why this wins here |
|---|---|---|---|
| T1 | {{choice}} | {{alternatives}} | {{reason}} |

Simpler-design check: {{name any simpler design considered and why it was kept or rejected}}
Deployment-fit check: {{runtime cost, scale, support, cold starts and connection limits}}

## 8. Review log
- {{review lens}}: {{date, verdict, changes made}}
