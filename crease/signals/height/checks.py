"""Finite witnesses for the paired construction. Python 3.11+, assertions on."""

from collections import Counter
from hashlib import shake_256
from itertools import combinations, product
from pathlib import Path
from random import Random
from runpy import run_path
import sys

from paired import emit, select, solve, sufficient

ROOT = Path(__file__).resolve().parents[1]
inverse = run_path(str(ROOT / "inverse.py"))
profile = run_path(str(ROOT / "load-check.py"))["profile"]
material = run_path(str(ROOT / "all-audit.py"))


def plant(d, rng):
    if not d:
        return {0}
    a, b = plant(d - 1, rng), plant(d - 1, rng)
    span = max(2, max(a), max(b))
    small = rng.randint(17 * span, 19 * span)
    large = rng.randint(8 * small, 9 * small)
    return {x + j * h for j in (-1, 1) for h, g in ((small, a), (large, b)) for x in g}


def groupcheck(points, d, face, offset=3, budget=None):
    minx = min(points)
    a = {x - minx for x in points}
    g = select(a, d, budget)
    assert g is not None
    assert len(g.selected) == 4**d and g.selected <= a
    phase = emit(g, offset, face)
    hits = {}
    load = 2 << d
    for step in inverse["invert"](phase):
        assert not hits.keys() & step.keys()
        hits.update(step)
    useful = {x: sign for x, sign in hits.items() if x % 3 == 0}
    assert useful == {offset + 6 * i: face for i in g.selected}
    assert min(hits) == min(useful) - 2 and max(hits) == max(useful)
    assert len(phase) == 3 * (1 << d) - 1
    h = 6 * (1 << d) - 2
    assert profile(phase, load) == (load, h, (10 * 4**d - 1) // 3)
    assert inverse["height"](hits) == h
    return phase


def tree_tests():
    assert not sufficient(2**1000, 2**1000, 1)
    for cap, hinge in [(2, 1), (21, 7), (22, 8), (128, 64)]:
        for budget in ("proof", None, 3):
            w = "MMVMVVMV" * 15
            audit(w, solve(w, cap, hinge, budget), cap, hinge)
    # The width policy intentionally remains below its threshold here.
    assert len(solve(w, 128, 64, "proof")) == len(w)

    count = found = 0
    for a in combinations(range(28), 4):
        x, y, z, t = a
        can = x + t == y + z and z - y >= 3 and t - x >= 4 * (z - y)
        assert (select(set(a), 1) is not None) == can
        count += 1
        found += can
    print("Exhaustive four-point cases, accepted", count, found)
    # A legal tree need not meet the selector's stronger separation test.
    M = 120
    pts = {4 * M + 8 + i * M + j for i in (-4, -1, 1, 4) for j in (-8, -2, 2, 8)}
    assert select(pts, 2, None) is None
    geo = run_path(str(ROOT / "stack/reuse.py"))
    child = ((12, None), (48, None))
    phase = geo["compile_tree"](2 + 6 * (4 * M + 8), ((6 * M, child), (24 * M, child)))
    hit = {
        x: z for step in inverse["invert"](phase) for x, z in step.items() if x % 3 == 0
    }
    assert hit == {6 * i + 3: "M" for i in pts} and profile(phase, 8) == (8, 22, 53)
    print("Stricter window rule missed a feasible 16-site group")
    rng = Random(417)
    for d in range(1, 7):
        for i in range(5):
            pts = plant(d, rng)
            # Use both symmetric and noisy asymmetric surroundings.
            if i:
                pts.update(rng.randint(min(pts), max(pts)) for _ in range(3 * d))
            phase = groupcheck(pts, d, "MV"[i % 2], 3 + 3 * (i % 2), budget=1)
            assert len(phase) > 0
        print(
            "Depth, turns, selected, load, height",
            d,
            len(phase),
            4**d,
            2 << d,
            6 * (1 << d) - 2,
        )
    fixture = {
        i * h + j * delta
        for i, j in product((-1, 1), repeat=2)
        for h, pair in [(1050, [5, 40]), (8500, [10, 80])]
        for delta in pair
    }
    phase = groupcheck(fixture, 2, "M")
    print("Witness", phase)
    assert material["_literal"](102963, phase)[:3] == material["_apply"](
        102963, [phase]
    )
    for corrupt, cap in [(phase, 7), (phase + [(phase[-1][0], "R", "M")], 8)]:
        try:
            profile(corrupt, cap)
        except ValueError:
            pass
        else:
            raise AssertionError("damaged hinge control accepted")
    # Sign reversal passes the geometric tests, but must change the word.
    wrong = phase[:-1] + [(phase[-1][0], "R", "M")]
    assert profile(wrong, 8) == profile(phase, 8)
    assert material["_apply"](102963, [wrong]) != material["_apply"](102963, [phase])


def audit(w, p, R, K):
    decoded, t, z, k, h = inverse["audit"](len(w), p, K)
    assert decoded == w and h <= R
    assert material["_apply"](len(w), p) == (w, t, z)
    for phase in p:
        if len(phase) > 1:
            assert profile(phase, K)[1] <= R
    return t, z, k, h


def trials():
    # Compare with the pre-existing segmentation baseline on the same inputs.
    sys.path.insert(0, str(ROOT))
    from capfold import compile_word

    n = 100000
    for label, w in [
        ("constant", "M" * n),
        ("alternating", "MV" * (n // 2)),
        ("paperfold", "".join("MV"[(i // (i & -i)) // 2 % 2] for i in range(1, n + 1))),
        (
            "SHAKE",
            "".join("MV"[x & 1] for x in shake_256(b"Crease / paired / 1").digest(n)),
        ),
    ]:
        p = solve(w, 128, 64, 3)
        print(
            label,
            "paired",
            audit(w, p, 128, 64),
            sorted(Counter(map(len, p)).items()),
            flush=True,
        )
        print(
            label,
            "segments",
            audit(w, compile_word(w, 64, policy="segments"), 128, 64),
            flush=True,
        )


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Keep assertions enabled")
    tree_tests()
    trials()
