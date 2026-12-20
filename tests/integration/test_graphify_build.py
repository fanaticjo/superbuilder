import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))

from graphify_runner import build_graph, find_graphify_bin, graph_output


@pytest.fixture()
def fixture_tree(tmp_path):
    pkg = tmp_path / "pkg"
    pkg.mkdir()
    (pkg / "mod.py").write_text("def one():\n    return 1\n")
    (tmp_path / "main.py").write_text("from pkg.mod import one\nprint(one())\n")
    return tmp_path


def test_build_graph_writes_graph_json(fixture_tree):
    if find_graphify_bin() is None:
        pytest.skip("graphify CLI not installed")
    out = build_graph(fixture_tree)
    assert out == graph_output(fixture_tree)
    assert out.is_file()
    assert b"nodes" in out.read_bytes()
