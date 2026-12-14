"""Fixed-cap arithmetic progression construction and signed geometry probes.

This is a one-phase generator. The timed corpus uses capfold.py instead.
"""

from pathlib import Path
from runpy import run_path


def ap_packet(m, r, q, face="M"):
    """Target m forward writes per tail with r tails on a step-6q progression."""
    assert m >= 2 and r >= 1 and q >= 1 and face in ("M", "V")
    b = 6 * q
    k = (m + 1) // 2
    F = [j * (j + 1) // 2 for j in range(1, r + 1)]
    D = 12 * b * (F[-1] + 1)
    radii = [D * i * i for i in range(1, k + 1)]
    if m % 2:
        radii = [-b] + radii[:-1]
    A = radii[-1] // b + F[-1] + 1
    apex = 2 + b * A + 2
    levels = [0] + [(u + v) // 2 for u, v in zip(radii, radii[1:])] + [radii[-1]]
    phase = [(apex - h, "R", "M") for h in levels]
    targets = []
    for f in F:
        t = 2 + b * f
        phase.append((apex - radii[-1] - t, "R", face))
        points = [apex + e * x - t for x in radii if x > 0 for e in (-1, 1)]
        if m % 2:
            points.append(apex + b - t)
        targets.append(points)
    return 2 + 2 * A * b, phase, targets


def checks():
    apply = run_path(str(Path(__file__).with_name("all-audit.py")))["_apply"]
    count = 0
    for m in range(2, 18):
        for r in (1, 3, 6):
            for q in (1, 3):
                for face in ("M", "V"):
                    n, p, groups = ap_packet(m, r, q, face)
                    want = sorted(x for group in groups for x in group)
                    assert len(set(want)) == m * r and all(
                        (x - 2) % (6 * q) == 0 for x in want
                    )
                    ink, _, writes = apply(n, [p])
                    assert all(ink[x - 1] == face for x in want)
                    assert ink[1::3].count("?") == len(ink[1::3]) - m * r
                    assert ink[2::3].count("M" if face == "V" else "V") == m * r
                    k = (m + 1) // 2
                    assert writes == 1 + 2 * (k - 1) + 2 * (m // 2) + 2 * m * r
                    # Compare each prefix's actual crossing increment.
                    before = 0
                    for j, load in enumerate(
                        [1] + [2] * (k - 1) + [2 * (m // 2)] + [2 * m] * r, 1
                    ):
                        _, _, now = apply(n, [p[:j]])
                        assert now - before == load
                        before = now
                    count += 1
    print(count, "fixed-cap packet probes, m=2..17")


if __name__ == "__main__":
    checks()
