---
name: dev-bugfix-workflow
description: Fix bugs through the superbuilder pipeline — reproduce the defect, write bugfix.md from template with current/expected/unchanged behavior, build code graph to find root cause, implement the fix with 3 test types (reproduction, fix validation, regression), pass review gates, verify unchanged behavior survives. Use when asked to fix a bug, debug an issue, or investigate a defect.
triggers: fix bug, debug this, investigate defect, bug report, reproduction steps, bugfix workflow
inject_on_trigger: false
---

# Dev bugfix workflow (superbuilder)

Work from the project root. Every artifact stays inside the repo.

## Workflow diagram

```mermaid
flowchart TD
    Start([Bug reported]) --> Reproduce[1. Reproduce defect<br/>Run code, capture error]
    Reproduce --> CanReproduce{Can reproduce?}
    CanReproduce -->|No| CheckAttempts{Attempts < 3?}
    CheckAttempts -->|Yes| AskContext[Ask for more context<br/>version, platform, data<br/>increment attempt count]
    AskContext --> Reproduce
    CheckAttempts -->|No| CannotReproduce[Cannot reproduce after 3 attempts<br/>Report to user, end]
    CannotReproduce --> End
    CanReproduce -->|Yes| WriteBugfix[2. Write bugfix.md<br/>from template]
    
    WriteBugfix --> HasCodebase{Codebase exists?}
    HasCodebase -->|Yes| Graphify[3. Build code graph<br/>graphify_runner.py]
    HasCodebase -->|No| RootCause
    Graphify --> RootCause[4. Root cause analysis<br/>cite graph, identify broken code]
    
    RootCause --> ImplementFix[5. Implement fix<br/>smallest change, localized]
    
    ImplementFix --> WriteTests[6. Write 3 test types<br/>reproduction, fix validation, regression]
    
    WriteTests --> ReviewGates[7. Review gates<br/>grill-with-docs, sr-engineer,<br/>ponytail, asd-ste100]
    
    ReviewGates --> AllPass{All gates pass?}
    AllPass -->|No| ApplyFeedback[Apply review comments]
    ApplyFeedback --> ReviewGates
    
    AllPass -->|Yes| Approval[8. Approval<br/>3 tests pass + gates pass +<br/>unchanged behavior verified]
    
    Approval --> PostFix[9. Post-fix passes<br/>ponytail + thermo-nuclear<br/>over diff]
    
    PostFix --> Document[10. Document fix<br/>commit hash, blast radius,<br/>follow-up work]
    
    Document --> End([Fix complete])
    
    style Start fill:#e1f5ff
    style Reproduce fill:#fff4e1
    style WriteBugfix fill:#fff4e1
    style Graphify fill:#fff4e1
    style RootCause fill:#fff4e1
    style ImplementFix fill:#ffe1f5
    style WriteTests fill:#ffe1f5
    style ReviewGates fill:#f5e1ff
    style Approval fill:#e1ffe1
    style PostFix fill:#e1ffe1
    style Document fill:#e1ffe1
    style End fill:#e1f5ff
    style CannotReproduce fill:#ffe1e1
```

## Stages, in order

1. **Reproduce the defect.** Run the code, trigger the bug, capture the error
   output or wrong behavior. Record exact steps, inputs, environment. If you
   cannot reproduce it, ask for more context (version, platform, data). **Max 3
   attempts:** if still cannot reproduce after 3 context requests, report to the
   user that the bug cannot be reproduced and end the workflow.

2. **Write bugfix spec.** Copy `templates/bugfix.md.tpl` into
   `.kiro/specs/<bug-name>/bugfix.md` and fill it with:
   - **Current behavior (defect):** what actually happens (error, crash, wrong output)
   - **Expected behavior:** what should happen instead
   - **Unchanged behavior:** what must keep working (regression scope)
   - **Constraints:** no breaking changes to public API, performance bounds, data migration rules

3. **Build code graph.** When a codebase exists, run:
   ```bash
   python3 scripts/graphify_runner.py <project-root>
   ```
   Read `graphify-out/GRAPH_REPORT.md` and query `graph.json` to:
   - Find where the bug lives (which module, function, class)
   - Trace call paths from entry point to the defect
   - Identify what else calls the broken code (blast radius)
   
   Cite the graph in the bugfix spec's root cause section.

4. **Root cause analysis.** Write the root cause in bugfix.md:
   - What code causes the defect (file, line, function)
   - Why it fails (off-by-one, null check missing, wrong condition, race)
   - What inputs trigger it
   - References from the code graph (call paths, dependencies)

5. **Implement the fix.** Change only what causes the defect. No unrelated
   refactors. Keep the fix localized — one function, one module, smallest blast radius.

6. **Write 3 test types:**
   - **Reproduction test:** proves the defect exists before the fix (should fail on the bug, pass after)
   - **Fix validation test:** proves the expected behavior now works
   - **Regression tests:** prove unchanged behavior survives (run existing tests; add new ones if coverage gaps exist)
   
   All 3 go into the test suite with clear names (`test_bug_<id>_reproduction`,
   `test_bug_<id>_fix`, `test_bug_<id>_regression_<scenario>`).

7. **Review gates.** Apply, in order:
   - `grill-with-docs`: does the fix address the root cause? Are edge cases covered?
   - `sr-engineer`: is the blast radius documented? Are regression risks named?
   - `ponytail`: smallest fix that solves it? Any over-engineering?
   - `asd-ste100`: is the bugfix spec clear and unambiguous?
   
   Fold accepted comments into bugfix.md and append passes to a `## Review log` section.

8. **Approval.** Only after:
   - All 3 test types pass
   - Review gates pass
   - Unchanged behavior verified (run full test suite)

9. **Post-fix passes.** Run `ponytail` and `thermo-nuclear-code-quality-review`
   lenses over the diff and record findings in bugfix.md.

10. **Document the fix.** Update bugfix.md with:
    - Commit hash
    - Which tests prove it
    - Blast radius (what files changed, what else depends on them)
    - Any follow-up work deferred (tech debt, hardening, monitoring)

## When bugfix needs spec-writer

If the bug is complex (affects multiple modules, requires design decisions, or
changes public API), invoke the spec-writer skill to write a full
requirements/design/tasks spec instead of just bugfix.md. The dev-bugfix-workflow
skill becomes the router, and spec-writer handles the spec artifacts.

## When to skip the full pipeline

**Quick one-line fix** (typo, missing null check, obvious off-by-one):
- Fix it in chat
- Write one test proving it
- Say you skipped the spec

**Requires spec:** Everything else — logic bugs, race conditions, wrong algorithm,
integration failures, performance regressions.

## Rules

- Reproduce first, never guess. If it cannot be reproduced, it cannot be fixed confidently.
- Root cause cites the code graph when one exists.
- Fix stays local. No refactors, no scope creep.
- 3 test types, always: reproduction, fix validation, regression.
- Review gates before merge, same as features.
- Unchanged behavior verified with the full test suite.

## AWS bugs

Consult `docs/aws-context.md` for AWS-related bugs (SDK calls, IAM, service limits).

## Plain wording

One reading per sentence. No ambiguity in the bugfix spec — others must
reproduce and verify from your words.
