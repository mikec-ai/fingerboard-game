"""Integration test for the mixed-color batch. No Fourier assumption needed.

Use actual signs, differing active subsets on each translate and guarded exterior
rays. Test the smaller geometry as a complete word, the large one as a lane.
"""

from itertools import product
from pathlib import Path
from runpy import run_path

ROOT = Path(__file__).resolve().parent
AUDIT = run_path(str(ROOT / "all-audit.py"))
profile = run_path(str(ROOT / "load-check.py"))["profile"]


def example(direction, sign, large):
    D, gaps = (36000, [300, 32]) if large else (200, [8])
    radii = [D - D // 100, 4 * D + 1, 9 * D + D // 100]
    b = radii[-1] + 10
    def X(i):
        return 2 + 6 * i
    n = X(2 * b + sum(gaps))
    side = "R" if direction == 1 else "L"
    e = 2 if direction == 1 else -1
    c = X(b) + e + 3 * sum(gaps)
    distances = [0, *(3 * (x + y) for x, y in zip(radii, radii[1:])), 6 * radii[-1]]
    for h in gaps:
        distances.append(distances[-1] + 3 * h)
    steps = (0, 1, 3)
    stage = [(c - direction * z, side, "M") for z in distances]
    for t in steps:
        stage.append((c - direction * (distances[-1] + abs(e) + 6 * t), side, sign))
    R, S = set(), set()
    radii = sorted(radii + [-x for x in radii])
    # Change the active membership between translations, even within a turn.
    for t in steps:
        for i, mask in enumerate(product((0, 1), repeat=len(gaps))):
            base = b - direction * t + sum(x * y for x, y in zip(gaps, mask))
            for a, u in enumerate(radii):
                x = X(base + u)
                assert x not in S | R and 0 < x <= n
                (R if (a + 2 * i + t) % 6 < 2 else S).add(x)
    assert len(S) == 4 * len(steps) * (2 ** len(gaps)) and len(R) * 2 == len(S)
    initial = [[(x, "R", sign)] for x in sorted(R)]
    ink, turns, writes = AUDIT["_apply"](n, initial + [stage])
    assert {i for i in range(2, n + 1, 3) if ink[i - 1] != "?"} == S | R
    assert all(ink[i - 1] == sign for i in S | R)
    peak, stack, total = profile(stage, 12 * (2 ** len(gaps)))
    assert total + len(R) == writes and peak == 12 * (2 ** len(gaps))
    if not large:
        result = AUDIT["_literal"](n, stage)
        assert result and result[0] == ink
        rest = [[(i, "L", "M")] for i, z in enumerate(ink, 1) if z == "?"]
        word = ink.replace("?", "M")
        assert AUDIT["replay"](word, initial + [stage] + rest) == turns + len(rest)
    return len(S), len(R), peak, stack


if __name__ == "__main__":
    for large in (False, True):
        cases = {example(side, sign, large) for side in (-1, 1) for sign in "MV"}
        assert len(cases) == 1
        print("Four signed cases. New, reused, hinge, stack", cases.pop())
