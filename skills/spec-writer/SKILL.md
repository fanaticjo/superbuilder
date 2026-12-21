---
name: spec-writer
description: Run the superbuilder feature spec pipeline end to end — research first, ask only material questions, build the code graph with graphify, write requirements/design/tasks from templates/ with a Tradeoffs section in every design, pass the grill-with-docs, sr-engineer, ponytail and asd-ste100 review gates, then implement with unit and integration tests and finish with ponytail and thermo-nuclear code-quality passes. The superbuilder agent loads this skill when the work is a new feature. For bugs, the agent loads dev-bugfix-workflow instead.
triggers: write a spec, spec this project, superbuilder spec, run the spec pipeline, requirements design tasks, new feature spec
inject_on_trigger: false
---

# Spec-writer pipeline (superbuilder)

Work from the repo root. Every artifact stays inside the repo.

This skill is for new features. The superbuilder agent determines bug vs feature
before loading a skill, so if you are running this skill, the work is a feature.

## Stages, in order

1. **Research.** Gather facts before writing: local sources (the repo, the
   user's knowledge library when reachable) and public web sources. Record every
   source (URL or path) with the notes it supported.
2. **Follow-up questions.** Ask only questions whose answers change the spec,
   each with a recommended default. For anything else, pick the default and
   write it into the design's tradeoff table.
3. **Code understanding.** If a codebase exists, build its code graph:
   `python3 scripts/graphify_runner.py <repo-root>` (engine from PyPI as
   `graphifyy`, tree-sitter AST, no LLM). Read `graphify-out/GRAPH_REPORT.md`
   and query `graph.json` (explain/path/query) instead of grepping when the
   graph exists. If no codebase exists, note that in the design and move on.
4. **Spec write.** Copy `templates/requirements.md.tpl`,
   `templates/design.md.tpl`, `templates/tasks.md.tpl` into
   `.kiro/specs/<spec-name>/` and fill them. Requirements use EARS
   (`WHEN ... THEN the system SHALL ...`). The design MUST contain a
   `## Tradeoffs` table: choice, alternatives considered, why the choice wins
   here; include a simpler-design check line naming any simpler design kept or rejected.
5. **Review gates.** Apply, in order: `grill-with-docs` (grilling questions
   plus domain-modeling: GLOSSARY.md terms and docs/adr/ entries for settled
   decisions), the sr-engineer reviewer (`agents/sr-engineer.json` prompt), the
   `ponytail` lens (smallest complete change; name what was skipped), and the
   `asd-ste100` lens (one reading per sentence). Fold every accepted comment
   into the artifacts and append the pass to the design's `## Review log`.
6. **Approval.** Only after the gates pass. Unresolved disagreements go to the
   human; their ruling is recorded as an ADR.
7. **Implementation.** For a new codebase, scaffold with the
   `codebase-creation` skill. Every task carries a unit test; anything crossing
   components or running as a process carries an integration test that covers
   the functional use case.
8. **Post-implementation passes.** Run the `ponytail` and
   `thermo-nuclear-code-quality-review` lenses over the diff and record their
   findings in the tasks file.

## Rules
- One spec per feature under `.kiro/specs/`, never one spec for a whole codebase.
- Never invent requirements; unresolved items sit in Open Questions with a default.
- AWS work consults `docs/aws-context.md` (Agent Toolkit for AWS MCP context and
  prescriptive-guidance links).
- Plain wording throughout: one reading per sentence.
