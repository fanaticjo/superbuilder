---
name: spec-writer
description: Write spec artifacts from templates and nothing else. Development mode writes requirements.md, design.md and tasks.md. Bugfix mode writes bugfix.md. The calling workflow supplies research, codebase and knowledge-base context, graph context, and for bugs reproduction and root-cause evidence. This skill does not classify tasks, research, run graphify, review, approve, implement or test.
triggers: write a spec, bugfix spec, spec this project, superbuilder spec, requirements design tasks, new feature spec
inject_on_trigger: false
---

# Spec-writer (superbuilder)

Write spec artifacts only. The calling workflow owns the process before and
after this skill. Work from the fresh clone created for the task or PR.

## Required inputs

The calling workflow must supply:

- The fresh clone path and task type.
- The existing codebase path and knowledge-base paths, or a record that none
  exist.
- Research sources (URLs or paths) and the notes they support.
- For a new product: the vision, target users, release scope and any available
  mockup feedback.
- Graph context (`graphify-out/GRAPH_REPORT.md` and `graph.json`) when a
  codebase exists.
- For a bug: reproduction evidence, root-cause analysis, current behavior,
  expected behavior, unchanged behavior and constraints.

If a required input is missing, ask for it or return to the calling workflow.
Do not research, run graphify, reproduce the bug, or invent the missing facts.

## Modes

- **Development spec:** write `requirements.md`, `design.md` and `tasks.md`.
- **Bugfix spec:** write `bugfix.md`.

## Steps

1. **Confirm inputs.** Check the required inputs for the selected mode. In
   bugfix mode, the graph and root-cause analysis must already exist when a
   codebase exists.
2. **Copy templates.** For a development spec, copy
   `templates/requirements.md.tpl`, `templates/design.md.tpl` and
   `templates/tasks.md.tpl` into `.kiro/specs/<spec-name>/`. For a bugfix spec,
   copy `templates/bugfix.md.tpl` into `.kiro/specs/<bug-name>/bugfix.md`.
3. **Write the artifacts.**
   - Development: requirements use EARS (`WHEN ... THEN the system SHALL ...`).
     The design must contain a `## Tradeoffs` table with choice, alternatives
     and why the choice wins here, plus a simpler-design check. Include an ER
     diagram and C4 context, container, component and detailed-flow diagrams.
     Name the API contract source, the access-control source of truth, and the
     runtime and transaction boundaries. Compare deployment choices on product
     needs and measured evidence. Take every matrix verdict from `poc.md`.
     Draw the deployment and technology diagram (design 2a) and fill the
     runtime fit matrix (2b). Fill the rate limiting section (2c, ADR-0020):
     layers, token bucket limits per operation, per-caller overrides and
     outbound limits. Tasks map back to requirements and include
     test commands. Split tasks into functional PR slices, each with one usable
     result, its unit and integration tests, and a changed-line estimate.
     Target 200 changed lines and never exceed 300, including tests.
   - Bugfix: fill current behavior, expected behavior, unchanged behavior,
     constraints, context sources and root cause. Cite the reproduction and
     graph evidence.
4. **Check the shape.** Confirm every requirement has an acceptance criterion,
   every design choice has a real tradeoff, every task has a test, and the
   bugfix spec cites its evidence. For a new product, confirm the supplied
   vision gaps and mockup feedback are resolved in the artifacts. Do not run
   review gates or approve the spec.
5. **Return control.** Give the artifacts back to the calling workflow. That
   workflow immediately runs the automated review gates. Do not ask for human
   review or approval from this skill.

## Delivery and memory rules

- Start every new task or PR from a fresh clone, even when a local copy exists.
  Record the source and clone paths. Do not reuse an old checkout.
- Never push directly to `main`, `master` or `mainline`. Open a pull request
  from a feature branch.
- Keep one commit per PR. Squash review revisions into that commit and update
  the PR branch with `git push --force-with-lease origin <feature-branch>`.
- Save durable user corrections, preferences and important lessons with
  `learn_add` as soon as they occur. Record project decisions in the spec or an
  ADR as well.

## Rules

- Write spec artifacts only. Do not classify, research, run graphify, review,
  approve, implement or test.
- Never ask for human review or approval. The calling workflow runs the
  automated review gates immediately after this skill returns.
- One spec per feature under `.kiro/specs/`, never one spec for a whole codebase.
- Never invent requirements; unresolved items sit in Open Questions with a default.
- AWS work consults `docs/aws-context.md` (Agent Toolkit for AWS MCP context and
  prescriptive-guidance links).
- Plain wording throughout: one reading per sentence.
