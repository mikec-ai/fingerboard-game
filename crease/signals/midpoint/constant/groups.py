"""Scaled phases for upper.md. These exercise geometry, not the large density gates."""

from pathlib import Path
from runpy import run_path
from random import Random

ROOT = Path(__file__).resolve().parents[2]
invert = run_path(str(ROOT / "inverse.py"))
profile = run_path(str(ROOT / "load-check.py"))["profile"]


def shape(b, stop, h):
    """Branching levels, terminal groups, paid turns, upper height multiplier."""
    if b <= stop:
        return 0, 1, b + h, (1 + h) << b
    j = (b - 1).bit_length()
    r, f, t, z = shape(j, stop, h)
    return r + 1, b * f, b - j + b * (t + 1), (2 * z + b - 1) << (b - j)


def phase(d, stop, h, k, face, q, seed):
    """A center residue, operations and requested displacements per subtree.

    Adjust nominal centers by multiples of 2q. All requested displacements are
    measured from the current center. The opening geometry is under test.
    """
    rng = Random(seed)
    opposite = "MV"[face == "M"]

    def build(b):
        r = shape(b, stop, h)[0]
        if b <= stop:
            sigma = rng.choice([-1, 1])
            top = -sigma
            sense = opposite if sigma == 1 else face
            ops = [(1 + q * i * (i + 1), sense) for i in range(h)]
            requested = {sigma * x for x, _ in ops}
            remain = b
        else:
            j = (b - 1).bit_length()
            remain = b - j
            top = 3 * r
            ops = []
            requested = set()
            last = 0
            for _ in range(b):
                child, child_ops, marks = build(j)
                sign = rng.choice([-1, 1])
                dist = max(8 * child_ops[-1][0], 4 * last) + 4 * q
                child %= 2 * q
                child += sign * 2 * q * (dist // (2 * q) + 1)
                g = abs(child - top)
                assert g >= max(8 * child_ops[-1][0], 4 * last)
                ops.append((g, "M"))
                ops.extend((g + x, s) for x, s in child_ops)
                requested.update(child - top + t for t in marks)
                last = g
        for _ in range(remain):
            g = q * (8 * ops[-1][0] // q + rng.randrange(1, 5))
            top += g
            ops = [(g, "M")] + [(g + x, s) for x, s in ops]
            requested = {a * g + x for x in requested for a in (-1, 1)}
        return top, ops, requested

    top, ops, wanted = build(d)
    jump = 2 * q * (3 * ops[-1][0] // (2 * q) + 1)
    radii = [jump * 8**i for i in range(k)]
    shifts = {s * x for x in radii for s in (-1, 1)} or {0}
    setup = [(x + y) // 2 for x, y in zip(radii, radii[1:])] + radii[-1:]
    bound = 2 * (abs(top) + max(shifts) + ops[-1][0] + 1)
    center = top + (1 + bound // (2 * q)) * 2 * q
    raw = [(center, "R", "M")]
    raw.extend((center - x, "R", "M") for x in setup)
    raw.extend((center - max(shifts) - x, "R", s) for x, s in ops)
    target = {center + x + y for x in wanted for y in shifts}
    return raw, target


def run():
    largest = None
    cases = flips = residue = 0
    for d, stop, h in [(2, 2, 4), (4, 2, 3), (4, 1, 4), (5, 1, 2)]:
        r, f, t, z = shape(d, stop, h)
        for k in [0, 2]:
            for face in "MV":
                q = 12 * r + 16
                seed = 130 + cases
                raw, target = phase(d, stop, h, k, face, q, seed)
                mult = max(1, 2 * k)
                assert len(raw) == 1 + k + t
                assert len(target) == mult * (h * f << d)
                assert min(target) > 0 and all(x % (2 * q) == 0 for x in target)
                ink = {}
                for row in invert["invert"](raw):
                    assert min(row) > 0 and ink.keys().isdisjoint(row)
                    ink.update(row)
                assert {x: s for x, s in ink.items() if x % q == 0} == dict.fromkeys(
                    target, face
                )
                load, peak, writes = profile(raw, 2 * mult << (d + r))
                assert load == 2 * mult << (d + r)
                assert peak == invert["height"](ink) <= 2 * mult * z
                assert len(ink) == writes
                cases += 1
                largest = max(
                    largest or (0,), (len(target), len(raw), writes, load, peak)
                )
                if d == 4:
                    axis, side, sense = raw[-1]
                    bad = raw[:-1] + [(axis, side, "MV"[sense == "M"])]
                    wrong = sum(
                        v != face
                        for row in invert["invert"](bad)
                        for x, v in row.items()
                        if x in target
                    )
                    assert wrong == mult << d
                    flips += 1
                    alternate, needs = phase(d, stop, h, k, face, 4, seed)
                    collateral = {
                        x
                        for row in invert["invert"](alternate)
                        for x in row
                        if x % 4 == 0
                    } - needs
                    if collateral:
                        residue += 1
    assert residue > 0
    print("Scaled cases, sign-flip detections, bad-q leaks", cases, flips, residue)
    print("Largest group. Requests, turns, writes, load, height", *largest)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    run()
