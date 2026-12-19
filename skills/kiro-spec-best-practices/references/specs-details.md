# Kiro specs: distilled reference

Distilled from:
- https://kiro.dev/docs/specs/
- https://kiro.dev/docs/specs/best-practices/
- https://kiro.dev/docs/specs/feature-specs/
- https://kiro.dev/docs/specs/bugfix-specs/
- https://kiro.dev/docs/specs/quick-spec/

## Capability matrix

Feature Specs, Bugfix Specs, Quick Spec and parallel task execution work on
IDE, CLI, Web and Mobile. Analyze Requirements is IDE and CLI only. Property-based
testing (Correctness) is IDE only. Mobile's spec view shows requirements.md,
design.md and tasks.md; bugfix.md is read via Web or by asking the agent.

## Requirements-First vs Design-First

Requirements-First starts from system behavior captured as requirements, then
generates design and tasks. Suits product-driven development, flexible
architecture, customer-feedback features, greenfield work.

Design-First starts from technical design (high-level architecture or
low-level pseudocode/algorithms), derives feasible requirements, then tasks.
Suits strict non-functional requirements, ported design documents, and
feasibility exploration before committing scope.

## EARS benefits

Clarity (unambiguous), testability (each requirement maps to test cases),
traceability (tracked through implementation), completeness (forces thinking
through all conditions).

## Bugfix Spec details

bugfix.md carries current/expected/unchanged behavior blocks. Kiro root-causes
in the codebase and writes design.md with root cause analysis, fix approach,
and three test properties: bug exists, fix works, unchanged behavior survives.
Tasks include property-based tests for reproducibility, the fix, and absence of
regressions. If root cause analysis shows substantial new functionality is
needed, split it into a separate Feature Spec.

## Quick Spec details

Quick Spec asks clarifying questions up front (scope, constraints, edge cases),
then auto-generates requirements.md, design.md and tasks.md with no approval
gates, landing on the task list. Artifacts are identical in format to a standard
Feature Spec and live in .kiro/specs/, so any later Spec workflow can refine
them. Vibe mode saves no artifacts; Quick Spec does.

## Task execution

Run all Tasks runs only incomplete required tasks. Kiro groups independent
tasks into waves; waves run sequentially, tasks inside a wave run
concurrently. Optional sub-tasks (marked *) don't gate the parent.

## Review flow

Each phase has a floating Review button opening Markdown Review, where
comments on exact passages are sent to Kiro at once. A default workflow can be
set in Kiro settings to skip the selection step.
