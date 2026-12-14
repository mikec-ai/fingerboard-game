"""Independent preassembly challenge. Include both directions and terminal signs.

From the root run python3 -B crease/referee/radii.py.
"""
from collections import Counter
from itertools import combinations, product

from geometry import Illegal, sweep

counts = Counter()


def invert(level, history, side):
    """Recover *all* original sites and slopes. Prior pivots were reached."""
    points = {level: 1}
    for h in reversed(history):
        old = {}
        for y, sign in points.items():
            if y == h:
                raise Illegal("contact")
            if side*(y-h) < 0:
                old[y] = sign
                old[2*h-y] = -sign
        points = old
    return points


def midpoints(radii):
    return [(x+y)//2 for x, y in zip(radii, radii[1:])]


def admissible(radii, u):
    steps = [0] + midpoints(radii)
    jumps = [b-a for a, b in zip(steps, steps[1:])]
    return (u < radii[0]
            and all(y-x > 2*u for x, y in zip(radii, radii[1:]))
            and all(y > x for x, y in zip(jumps, jumps[1:])))


def challenge(radii, gaps, ts, side, lane, margin=0):
    """Compare exact inverses with each predicted setup or terminal crossing."""
    D = sum(gaps)
    U = D//2 + ts[-1]
    assert admissible(radii, U)
    H = 1 + radii[-1] + 3*((U+2)//3)
    if (H-D//2-side*ts[0]) % 6 != lane:
        H += 3
    n = H + radii[-1] + U
    if margin:
        H = lane + 6*margin + radii[-1] + D//2 + (ts[-1] if side > 0 else -ts[0])
        last = H + D//2 + radii[-1] + (ts[-1] if side < 0 else -ts[0])
        n = last + 6*margin + 4
    axes, trace = [], []

    def trial(axis, expected, tail=False):
        got = invert(axis, axes, side)
        assert got and got == expected
        assert 1 <= min(got) and max(got) <= n
        if tail:
            assert all(x % 6 == lane if a == 1 else x % 3 == 0 for x, a in got.items())
        else:
            assert all(x % 3 == 1 for x in got)
        axes.append(axis)
        trace.append(got)

    # Compare the dynamic merge of two lowest levels with closed-form pivots.
    trial(H, {H: 1})
    levels, travel = set(radii), 0
    for m in midpoints(radii):
        a, b = sorted(levels)[:2]
        assert 2*(m-travel) == a+b
        levels = {abs(z-(m-travel)) for z in levels}
        travel = m
        trial(H-side*m, {H-m: side, H+m: -side})
    assert levels == {radii[-1]-travel}
    top = H-side*radii[-1]
    roots = {H+e*r: -side*e*(-1)**i
             for i, r in enumerate(reversed(radii)) for e in (-1, 1)}
    trial(top, roots)
    # At a positive distance from the last pivot, the incoming slopes disappear.
    probes = range(1, U+1) if U <= 10 else sorted({1, U//2, U-1, U})
    for v in probes:
        profile = {x-side*a*v: a for x in roots for a in (-1, 1)}
        assert invert(top-side*v, axes, side) == profile
        counts["profile levels"] += 1

    # Use the same binary steering at each root, regardless of incoming slope.
    bases = {x-D//2 for x in roots}
    remaining = D
    for h in gaps:
        remaining -= h
        assert h > remaining + 2*ts[-1]
        top -= side*(h//2)
        row = {x+remaining//2+z: a for x in bases for z, a in ((0, side), (h, -side))}
        assert len(row) == 2*len(bases)
        trial(top, row)
        bases |= {x+h for x in bases}
    old = jump = 0
    for t in ts:
        assert t-old > jump
        old, jump = t, t-old
        row = {x-side*a*t: a for x in bases for a in (-1, 1)}
        assert len(row) == 2*len(bases)
        trial(top-side*t, row, tail=True)
        counts["wanted sites"] += len(bases)
    if n <= 1000 or margin:
        assert sweep(n, axes, side) == trace
        counts["array sweeps"] += 1
    counts["phases"] += 1
    counts["max n"] = max(n, counts["max n"])
    return trace


def reuse_control():
    # Two phases, same binary shifts and lanes. Changing a single radius
    # supplies two fresh minority sites per translate and rewrites four.
    margin = 2*18 + 1
    for side, lane in product((-1, 1), (2, 5)):
        c = 2 if side == 1 else 1
        tails = [c, c+6]
        ink = {}
        for middle in (960, 1152):
            rows = challenge([120, middle, 9216], [96], tails, side, lane, margin)
            old = {x for x in ink if x % 3 == 2}
            for row in rows[:-2]:
                assert not old.intersection(row)
                for x, a in row.items():
                    ink[x] = a if old else -a
            for row in rows[-2:]:
                desired = {x for x, a in row.items() if a == 1}
                if old:
                    for residue in (0, 96):
                        center = min(desired) + 9216 + residue
                        group = {center + e*r for e in (-1, 1) for r in (120, middle, 9216)}
                        assert group <= desired and group-old == {center-1152, center+1152}
                    assert len(desired & old) == 8 and len(desired - old) == 4
                    counts["reused writes"] += 8
                for x, a in row.items():
                    ink[x] = -a
            current = {x for x in ink if x % 3 == 2}
            assert min(current) == lane + 6*margin
            assert max(current) == min(current) + 2*9216 + 96 + 6
            assert len(current) == (32 if old else 24)
            assert all(ink[x] == -1 for x in current)



def collision_controls():
    for side in (-1, 1):
        for radii, t, bad in [
            ([6, 12, 24], 1, 2),  # first two midpoint advances equal
            ([6], 6, 2),          # U = smallest radius
            ([12, 24], 6, 3),     # interval edges touch
        ]:
            axes = [50-side*x for x in [0, *midpoints(radii), radii[-1], radii[-1]+t]]
            assert sweep(99, axes[:bad], side)
            for method in (lambda: invert(axes[bad], axes[:bad], side),
                           lambda: sweep(99, axes[:bad+1], side)):
                try:
                    method()
                except Illegal as e:
                    assert str(e) == "contact"
                else:
                    raise AssertionError(axes)
            counts["contact controls"] += 1


def main():
    collision_controls()
    reuse_control()
    for side, lane in product((-1, 1), (2, 5)):
        c = 2 if side > 0 else 1
        for k in range(1, 13):
            for radii in combinations(range(6, 73, 6), k):
                if admissible(radii, c):
                    challenge(radii, [], [c], side, lane)
        for k, d in product((1, 2, 3, 5, 10), range(6)):
            ts = [c, c+6, c+18, c+42]
            gaps = []
            for _ in range(d):
                gaps.insert(0, 6*((sum(gaps)+2*ts[-1])//6+1))
            scale = 6*((sum(gaps)//2+ts[-1])//6+1)
            for seq in (lambda j: 8**j, lambda j: 3**j, lambda j: (j+1)**2):
                challenge([scale*seq(j) for j in range(k)], gaps, ts, side, lane)
    print(dict(counts))


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    main()
