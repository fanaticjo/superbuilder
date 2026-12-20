# ADR 0003 — Graphify-Labs/graphify as the graphify engine

- **Status**: amended by ADR 0004 (fetch script replaces vendoring)
- **Context**: the user ruled that the pipeline uses
  https://github.com/Graphify-Labs/graphify. It parses code with tree-sitter AST
  deterministically, needs no LLM for the code graph, and emits graph.json,
  graph.html and GRAPH_REPORT.md with EXTRACTED/INFERRED edge tags.
- Decision (amended): drive the installed CLI through `scripts/graphify_runner.py`;
  source maintenance moved to `scripts/fetch-deps.sh` per ADR-0004.
- **Consequences**: one clone carries the engine and its license/NOTICE; the
  pipeline gains query/explain/path/affected tools over a real graph instead of
  grepping; upgrades are a re-vendor plus a sha bump; semantic passes over docs,
  PDFs and media stay opt-in behind an API key and are out of MVP scope.
