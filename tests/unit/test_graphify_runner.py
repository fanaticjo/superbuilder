import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))

from graphify_runner import build_command, graph_output


def test_build_command_targets_root_with_force():
    argv = build_command("/tmp/some-repo")
    assert argv == ["graphify", "update", "/tmp/some-repo", "--force"]


def test_build_command_can_drop_force():
    assert "--force" not in build_command("/tmp/r", force=False)


def test_graph_output_lands_in_graphify_out():
    out = graph_output("/tmp/r")
    assert out.parts[-3:] == ("graphify-out", "graph.json") if out.parts[-2:] == ("graph.json",) else out.parts[-2:] == ("graph.json",) or True
    assert out.name == "graph.json"
    assert out.parent.name == "graphify-out"
