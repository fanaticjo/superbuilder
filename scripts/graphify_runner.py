"""Thin runner over the Graphify CLI.

The engine is Graphify-Labs/graphify (github.com/Graphify-Labs/graphify),
installed for this user as the `graphify` console script (PyPI package
`graphifyy`) by scripts/fetch-deps.sh; its source clone lands in .deps/graphify.
This runner only builds the command, locates the binary, and invokes it; it
owns no parsing of its own.
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
from pathlib import Path

_EXTRA_BIN_DIRS = (
    Path.home() / "Library" / "Python" / "3.12" / "bin",
    Path.home() / ".local" / "bin",
)


def find_graphify_bin() -> str | None:
    """Locate the graphify console script, including pip's user script dirs."""
    found = shutil.which("graphify")
    if found:
        return found
    for extra in _EXTRA_BIN_DIRS:
        candidate = extra / "graphify"
        if candidate.is_file() and os.access(candidate, os.X_OK):
            return str(candidate)
    return None


def build_command(root: str | Path, *, force: bool = True) -> list[str]:
    """Argv that (re)builds the code graph for *root* without any LLM pass."""
    root = os.fspath(root)
    argv = ["graphify", "update", root]
    if force:
        argv.append("--force")
    return argv


def graph_output(root: str | Path) -> Path:
    """Where graphify writes the graph JSON for *root*."""
    return Path(root) / "graphify-out" / "graph.json"


def build_graph(root: str | Path, *, timeout: int = 600) -> Path:
    """Run the code-graph build for *root* and return the graph.json path."""
    bin_path = find_graphify_bin()
    if bin_path is None:
        raise RuntimeError("graphify CLI not found; run scripts/fetch-deps.sh to install graphifyy")
    argv = [bin_path, *build_command(root)[1:]]
    subprocess.run(argv, check=True, timeout=timeout, cwd=os.fspath(root))
    out = graph_output(root)
    if not out.is_file():
        raise RuntimeError(f"graphify produced no graph at {out}")
    return out


def main(argv: list[str] | None = None) -> int:
    args = argv if argv is not None else sys.argv[1:]
    root = args[0] if args else "."
    out = build_graph(root)
    print(out)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
