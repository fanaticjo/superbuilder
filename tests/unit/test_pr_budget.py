import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))

from pr_budget import diff_args, parse_numstat, within_budget


def test_numstat_counts_additions_deletions_and_tests():
    rows = parse_numstat(
        "120\t20\tsrc/feature.py\n80\t10\ttests/test_feature.py\n"
    )
    assert sum(a + d for _, a, d in rows) == 230


def test_numstat_does_not_count_binary_bytes_as_lines():
    assert parse_numstat("-\t-\tassets/logo.png\n") == [("assets/logo.png", 0, 0)]


def test_budget_accepts_300_and_rejects_301():
    assert within_budget(200)
    assert within_budget(300)
    assert not within_budget(301)


def test_generated_exclusions_use_git_pathspecs():
    args = diff_args("origin/main", ["frontend/src/api/schema.d.ts", "package-lock.json"])
    assert args[-2:] == [
        ":(exclude)frontend/src/api/schema.d.ts",
        ":(exclude)package-lock.json",
    ]
