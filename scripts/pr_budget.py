#!/usr/bin/env python3
"""Count a PR's changed lines and fail above the 300-line hard cap."""

from __future__ import annotations

import argparse
import subprocess

TARGET_LINES = 200
HARD_CAP = 300


def parse_numstat(text: str) -> list[tuple[str, int, int]]:
    """Return (path, additions, deletions); binary files contribute zero."""
    rows = []
    for line in text.splitlines():
        added, deleted, path = line.split("\t", 2)
        if added == "-" or deleted == "-":
            rows.append((path, 0, 0))
        else:
            rows.append((path, int(added), int(deleted)))
    return rows


def diff_args(base: str, excludes: list[str]) -> list[str]:
    """Build a diff command; excludes are for reproducible generated files."""
    return [
        "git", "diff", "--numstat", f"{base}...HEAD", "--", ".",
        *(f":(exclude){path}" for path in excludes),
    ]


def within_budget(total: int, limit: int = HARD_CAP) -> bool:
    return total <= limit


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base", help="base branch or commit, for example origin/main")
    parser.add_argument(
        "--exclude", action="append", default=[], metavar="PATH",
        help="generated path to exclude; repeat as needed; never exclude tests",
    )
    args = parser.parse_args(argv)

    result = subprocess.run(
        diff_args(args.base, args.exclude), check=True, capture_output=True, text=True
    )
    rows = parse_numstat(result.stdout)
    total = sum(added + deleted for _, added, deleted in rows)
    for path, added, deleted in rows:
        print(f"{added + deleted:5} {path} (+{added}/-{deleted})")
    if args.exclude:
        print("Excluded generated paths: " + ", ".join(args.exclude))
    print(f"PR size: {total} changed lines (target {TARGET_LINES}, hard cap {HARD_CAP})")
    if not within_budget(total):
        print("Split this into functional PRs of at most 300 changed lines, including tests.")
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
