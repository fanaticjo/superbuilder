---
name: kiro-spec-best-practices
description: How to run Kiro spec-driven development the documented way: choose Feature Spec workflow (Requirements-First vs Design-First vs Quick Spec), Bugfix Spec, EARS requirement notation, bugfix current/expected/unchanged behavior, Analyze Requirements, Sync Files, wave-parallel task runs, #spec references, and per-feature .kiro/specs/ layout. Use when planning or writing specs, requirements.md/design.md/tasks.md or bugfix.md, or when asked to follow Kiro best practices.
triggers: spec best practices, feature spec, requirements first, design first, quick spec, bugfix spec, ears notation, analyze requirements, sync files, run all tasks, kiro specs
inject_on_trigger: false
---

# Kiro Spec Best Practices

Source: https://kiro.dev/docs/specs/best-practices/ (plus the specs, feature-specs,
bugfix-specs and quick-spec pages). Fuller distilled notes live in
`references/specs-details.md` next to this file.

## Pick the spec type first

| Situation | Use |
|---|---|
| New feature, clear behavior wanted | Feature Spec, Requirements-First |
| Existing architecture / strict non-functional needs / feasibility probe | Feature Spec, Design-First |
| Well-understood feature, speed over review, prototyping | Quick Spec |
| Bug needing root-cause analysis, critical path, past regressions, compliance docs | Bugfix Spec |
| Typo, trivial one-line fix | plain chat fix |

The workflow choice is fixed per spec. To switch, create a new spec and copy
content across. To validate feasibility first, run a Design-First spec, then a
Requirements-First spec for the real build.

## Artifacts and phases

Every spec produces, under `.kiro/specs/<feature-name>/`:

- `requirements.md` (or `bugfix.md`) - phase 1
- `design.md` - phase 2
- `tasks.md` - phase 3

Requirements use EARS notation:

```
WHEN [condition/event]
THE SYSTEM SHALL [expected behavior]
```

Bugfix specs replace requirements with three behavior blocks:

```
WHEN [condition] THEN the system [incorrect behavior]        # current (defect)
WHEN [condition] THEN the system SHALL [correct behavior]   # expected
WHEN [condition] THEN the system SHALL CONTINUE TO [behavior] # unchanged
```

Describe a bug with reproduction steps, current behavior, expected behavior, and
constraints (what must not change). The unchanged block drives property-based
tests that prove the fix and the preservation.

## Lifecycle rules

- Requirements-First updates: edit requirements, re-align design.md, then
  Sync Files in tasks.md to spawn mapping tasks.
- Design-First updates: edit design.md, validate/regenerate requirements, then
  Sync Files.
- Analyze Requirements before design when requirements interact heavily, the
  domain is compliance-sensitive, or a Quick Spec auto-generated them. It takes
  minutes; skip it for small well-understood specs.
- Tasks already implemented elsewhere: Sync Files, or ask the session to check
  which tasks are already complete.
- Run all Tasks builds a dependency graph and runs independent tasks in
  concurrent waves; a parent task completes only when its required sub-tasks are
  done (optional ones marked * don't count).
- Reference a spec in any chat with `#spec:<name> ...` for implementation,
  refinement, acceptance-criteria checks, and design questions.
- A vibe conversation can be converted by saying `Generate spec`.
- Import existing material: paste requirement/design files into the repo and
  mention them with `#filename Generate a spec from it`; upload diagrams (PNG,
  JPG, whiteboard photos) into a Design-First spec; use the tool's MCP server
  when one exists.

## Repo layout

One spec per feature, not one per codebase:

```
.kiro/specs/
├── user-authentication/
├── product-catalog/
└── payment-processing/
```

Specs are version-controlled with the code. Across teams, keep a central specs
repo and link it with submodules, package references, or symlinks.
