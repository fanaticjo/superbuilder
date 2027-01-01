# Design — {{SPEC_NAME}}

## 1. System overview
{{one paragraph: what the thing is and who drives it}}

## 2. Pipeline / architecture
{{stages in order, as a fenced diagram or numbered list}}
{{C4: context -> containers -> components -> one detailed flow}}
{{mark in-process calls, queues and transaction boundaries}}

### 2a. Deployment and technology diagram
{{C4 deployment view: every selected service, runtime, library and data store, drawn where it runs}}
{{label each box with its exact product and version, and each arrow with its protocol}}
{{every box here needs a row in 2b and a row in Tradeoffs}}

### 2b. Runtime fit matrix
{{one row per framework feature the design relies on, checked against the chosen runtime}}
| Feature | Needs from runtime | Runtime behavior | POC result and fix |
|---|---|---|---|
| {{health check}} | {{what it probes}} | {{what the runtime allows}} | {{ok / change, see poc.md}} |
| {{cookies, headers}} | {{format in and out}} | {{event format}} | {{ok / change, see poc.md}} |
| {{IAM calls}} | {{every API the code calls}} | {{role policy}} | {{ok / change, see poc.md}} |
| {{names, limits, timeouts}} | {{generated names, size, time}} | {{service limits}} | {{ok / change, see poc.md}} |
| {{account prerequisites}} | {{services, quotas, verification}} | {{account state}} | {{ok / change, see poc.md}} |
| {{data store behavior}} | {{waits, conflicts, consistency}} | {{real vs local or emulated}} | {{ok / change, see poc.md}} |
| {{failure visibility}} | {{logs for sign-in and startup errors}} | {{log output}} | {{ok / change, see poc.md}} |

### 2c. Rate limiting (ADR-0020)
{{API type: REST, HTTP or other. One diagram: caller -> edge -> gateway -> application -> operation, and operation -> outbound limiter -> dependency}}
| Layer | Tool | Key | Algorithm | Config source | Why chosen, or why skipped |
|---|---|---|---|---|---|
| edge | {{WAF rate rules, or none}} | {{IP, header, path}} | {{window seconds, minimum 10}} | {{rule set}} | {{optional: skipped for service-to-service calls}} |
| gateway | {{gateway throttle}} | {{whole API or route}} | token bucket | {{stack config}} | {{protects quotas}} |
| application | {{limiter class}} | {{person or service id + operation; IP for no-login routes}} | token bucket | {{reloadable source}} | {{only layer that knows the caller}} |

| Operation | Capacity (burst) | Refill per second | Cost | Per-caller override | If limiter fails: allow or deny, why |
|---|---|---|---|---|---|
| {{operation}} | {{n}} | {{n}} | {{1}} | {{who can raise it, where it is set}} | {{allow or deny, reason}} |

- State store and cost per request: {{memory, Redis, DynamoDB; reads and writes per request}}
- Caps: {{one cap per caller across all operations}}
- Override source: {{where, who writes it, reload delay, audit log}}
- Refused request: {{429, Retry-After, error body}}
- Polling and background traffic: {{own limiter, or none and why}}

| Outbound dependency | Provider limit | Our limit (shared, or limit / N) | Retry rule | Timeout and breaker |
|---|---|---|---|---|
| {{service or third party}} | {{published limit}} | {{token bucket below it}} | {{idempotent calls, 429 and 5xx, backoff with jitter, Retry-After, budget}} | {{values}} |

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
