"""Replay the frozen 100,000-mark program without importing any planner."""

from hashlib import sha256
import json
from pathlib import Path
from runpy import run_path

here = Path(__file__).resolve().parent
audit = run_path(str(here.parent / "inverse.py"))["audit"]
vertices = run_path(str(here.parent / "all-audit.py"))["_apply"]
profile = run_path(str(here.parent / "load-check.py"))["profile"]


def replay(program):
    output = audit(100000, program, 32)
    assert output[0] == "M" * 100000
    assert vertices(100000, program) == output[:3]
    loads, stacks, counts = zip(*(profile(phase, 32) for phase in program))
    assert (sum(counts), max(loads), max(stacks)) == output[2:]
    assert output[4] <= 256
    return output[1:]


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("enable assertions")
    raw = (here / "uniform.json").read_bytes()
    assert (
        sha256(raw).hexdigest()
        == "38679da33edb7b8adcd9286bd00015d509689d8e1cde1abe8430faca7088e09b"
    )
    phases = json.loads(raw)
    assert len(phases) == 574
    metrics = replay(phases)
    assert metrics == (9248, 225090, 32, 256)
    print(len(phases), "phases. Turns, writes, hinge, height", metrics)
    try:
        audit(100000, phases, 31)
    except ValueError as exc:
        assert "overload" in str(exc)
    else:
        raise AssertionError("missed hinge violation")
    phases[-1][-1][-1] = "V"
    bad = audit(100000, phases, 32)
    assert bad[1:] == metrics and bad[0].count("V") == 1
    print("Tighter hinge and wrong-sign controls passed.")
