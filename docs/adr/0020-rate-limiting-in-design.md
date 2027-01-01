# ADR 0020 — Rate limiting is a design section

- **Status**: accepted
- **Context**: User lesson, 2027-01-01. mdquip shipped with one limit for the whole API (API Gateway,
  50 a second, burst 100). One signed-in person could use all of it. The
  rate-limit spec came after the build. Its first draft used a fixed window,
  which lets a person send twice the limit across a window edge. A later
  feature (p1-collab) polls every 2 seconds per open document, so one
  browser tab made the most requests of any operation and no limit named it.
  Nothing in the design stage asked about limits, inbound or outbound.
- **Decision**: Every design has section 2c, Rate limiting. It covers four
  things.
  1. **Layers, outside in.** The order follows the request path. The design
     names its API type first, because it decides which layers exist.
     - *Edge (optional):* a WAF with rate-based rules that
       can be customized (IP, header, cookie, query argument, path, label, up
       to five keys together). It blocks floods before the code runs. It
       cannot verify identity. It attaches to CloudFront, an ALB or a REST API
       stage. It does not attach to an API Gateway HTTP API, so put it on
       CloudFront there. Its rules use a 60, 120, 300 or 600 second window, the
       minimum limit is 10, enforcement is approximate, and a block answers
       403 unless the rule sets a custom 429 response. It is exempt from the
       token bucket default in item 2. Skip it when callers are other services on a private
       network or with IAM or mTLS identity, and record that in the tradeoffs.
       Calls with no verified caller (sign-in, OAuth callback) cannot skip it.
     - *Gateway:* API Gateway stage or route throttling.
       It is a token bucket per stage or route and is best-effort. It protects
       the service and the account quota behind it (shared by all APIs in the
       Region). It sends no `Retry-After`. Usage plans with API keys give
       per-client limits on REST APIs. They fit partner and service callers,
       not signed-in end users, so the design says if it uses them.
     - *Application:* one limiter per API operation, keyed by the
       verified caller (person or service identity), and one cap for all of a
       caller's operations together. Operations with no verified caller use an
       IP or client key instead. It is the only layer that knows who the
       caller is.
  2. **Algorithm.** Token bucket by default (gateway and application). It allows a
     planned burst and then a steady rate. Each limiter has a capacity and a
     refill rate. A request costs one token, or more for a heavy operation,
     and cost never exceeds capacity. A fixed window at the application layer needs a
     tradeoff row. The design says where the bucket state lives (memory,
     Redis, DynamoDB), which atomic update protects it, which clock it uses,
     and the risk of one very busy key. With many copies of the service, a
     `poc.md` result proves the atomic update.
  3. **Configuration.** Every API operation has its own limiter, set in
     configuration (capacity, refill rate, cost), never in code. A per-caller
     override raises or lowers it for one person, one plan or one service.
     The override lives in a source that running copies reload (AppConfig, a
     DynamoDB item or a parameter). The design says who may write it, how fast
     a change reaches the copies, and that changes are logged. The tasks have
     a test that fails when an operation has no limiter. Polling and other
     background traffic get their own limiter.
  4. **Outbound.** For every call to another service or third party, the
     design lists the provider's published limit. The caller keeps its own
     token bucket below that limit. With N copies of the caller, the bucket is
     shared, or each copy takes limit / N. Retries apply only to idempotent
     calls, or calls with an idempotency key, on 429 and 5xx. They use backoff
     with jitter, obey `Retry-After`, and stop at a retry budget. Every call
     has a timeout and a circuit breaker. When two of our services call each
     other, the callee's limit per caller is part of the contract, and the
     caller's outbound limiter is set from it.
  Application refusals answer 429 with `Retry-After`. Clients also back off on a
  429 or 403 from the gateway and edge. When the limiter fails, cheap reads go
  through and the failure is logged. Sign-in, expensive writes and uploads are
  refused. The design states the choice per operation and why.
- **Consequences**: Limits are decided at design time, with numbers.
  `design-quality-review` check 15 applies this ADR and fails a design that
  breaks it. Shared-store bucket state costs at least one conditional write
  per request, and the design states that cost. This ADR sets design rules
  only. Each project builds its own no-limiter test.
- **Sources**: [WAF rate-based rules](https://docs.aws.amazon.com/waf/latest/developerguide/waf-rule-statement-type-rate-based.html),
  [WAF AssociateWebACL](https://docs.aws.amazon.com/waf/latest/APIReference/API_AssociateWebACL.html),
  [API Gateway REST throttling](https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-request-throttling.html).
  Usage plans and the token bucket wording come from the REST page. Check
  HTTP API stage and route throttling against its own page before use.
