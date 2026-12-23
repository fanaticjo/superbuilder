# Bugfix — {{SPEC_NAME}}

## Task context
- Task: {{user task}}
- Existing codebase: {{path, or none}}
- Fresh clone: {{fresh clone path used for this task/PR}}
- Knowledge base/reference documents: {{paths, or none}}
- Code graph: {{graphify-out/GRAPH_REPORT.md path, or why graphify was skipped}}

## Current behavior (defect)
WHEN {{condition}} THEN the system {{incorrect behavior}}.

## Expected behavior (fix)
WHEN {{condition}} THEN the system SHALL {{correct behavior}}.

## Unchanged behavior (regression prevention)
WHEN {{condition}} THEN the system SHALL CONTINUE TO {{existing behavior}}.

## Constraints
- {{code or behavior that must not change}}

## Root cause
{{spec-writer records the graph-backed analysis here; cite files and lines}}

## Tests that prove it
- Reproduce: {{command}}
- Fix: {{command}}
- No regression: {{command}}

## Review log
- {{gate, date, findings and fixes}}

## Delivery
- Pull request: {{URL}}
- Commit: {{single squashed commit hash}}
- Blast radius: {{files and dependent behavior}}
- Changed lines: {{N}} including tests (target 200, hard cap 300; name any generated exclusions)
- Follow-up work: {{deferred items, or none}}
