# ADR 0002 — Own stdlib graphify script

- **Status**: superseded by ADR-0003 before implementation; retained for commit trail
- **Context**: the pipeline needs code understanding for existing codebases. No
  `graphify` binary exists on this machine, and a tree-sitter/LSP stack adds
  runtime dependencies for an MVP.
- **Decision**: implement `scripts/graphify.py` with the Python standard library
  only: walk files, extract python imports and markdown references, emit
  `graph.json` and `codebase-graph.md`.
- **Consequences**: deterministic and unit-testable today; semantic depth
  (call graphs, type edges) is a later upgrade, ideally via tree-sitter, if a
  spec needs more than module-level structure.
