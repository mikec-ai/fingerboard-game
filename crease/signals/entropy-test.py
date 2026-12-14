"""Probe the changed geometry, stopping argument, and empirical pair bound.

Run python3 -B crease/signals/entropy-test.py. No asymptotic plan is assumed.
"""
from fractions import Fraction
from itertools import product
from math import inf, log2
from pathlib import Path
from runpy import run_path

from referee import turn

AUDIT = run_path(str(Path(__file__).with_name("all-audit.py")))
OTHER = {"M": "V", "V": "M"}


def schedule(q, period, start, first, gaps, offsets, pair, shift=4):
    pitch = 2 * period
    anchor = q + pitch * start
    top = anchor - (6 if first else 2) - shift + pitch * sum(gaps) // 2
    axes = [top]

    def align(radii):
        if radii:
            top = axes[-1]
            for x, y in zip(radii, radii[1:]):
                assert (x + y) % 2 == 0
                axes.append(top - (x + y) // 2)
            axes.append(top - radii[-1])

    align([pitch * r + 4 for r in first])
    for h in gaps:
        axes.append(axes[-1] - pitch * h // 2)
    align([abs(pitch * b + shift) for b in offsets])
    phase = [(axis, "R", "M") for axis in axes]
    phase += [(axes[-1] - d, "R", OTHER[s]) for d, s in zip((2, 3), pair)]
    # Specification uses only selected *positive* first radii and signed offsets.
    addresses = {anchor + pitch * (r + b + sum(h * bit for h, bit in zip(gaps, mask)))
                 for r in first or [0] for b in offsets
                 for mask in product((0, 1), repeat=len(gaps))}
    assert len(addresses) == max(len(first), 1) * len(offsets) * 2 ** len(gaps)
    return phase, {a + i: sign for a in addresses for i, sign in enumerate(pair)}


def inspect(phase, expected, period, q, n):
    # Existing independent interpreter, with infinite rays retained.
    path, seen = [(-inf, inf, 1, 0)], {}
    for axis, side, sign in phase:
        assert side == "R"
        path, hits = turn(path, axis, 1)
        for x, slope in hits.items():
            assert 0 < x <= n and x not in seen
            seen[x] = sign if slope == 1 else OTHER[sign]
    wanted = {x: v for x, v in seen.items() if (x-q) % period in (0, 1)}
    assert wanted == expected, "current columns changed outside the selected addresses"
    assert all(-21 <= (x-1) % period + 1-q <= 1 for x in seen)
    return seen


def geometry():
    cases = requested = writes = 0
    for Q, side, m, d, t, pair in product((24, 46), (-1, 1), range(4), range(4),
                                         (1, 2, 3), ("MM", "MV", "VM", "VV")):
        q = Q - 1 if Q == 24 else 25
        offsets = [side * 32**i for i in range(t)]
        gaps = [abs(offsets[-1]) * 16**i for i in range(d, 0, -1)]
        D = 2000 * (sum(gaps) + abs(offsets[-1]) + 1)
        radii = [D * 8**i + (i % 2) * (D // 100) for i in range(m)]
        start = 2 * D * 8**max(m-1, 0)
        phase, expected = schedule(q, Q, start, radii, gaps, offsets, pair)
        seen = inspect(phase, expected, Q, q, 4*Q*start)
        cases += 1
        requested += len(expected)
        writes += len(seen)
    print("Forced phases, requested signs, all crossings:", cases, requested, writes)


def complete():
    # Small forced geometry. Resolve one mixed pass with a future overwrite.
    Q, q, start, n = 30, 25, 1250, 150000
    first, gaps, offsets = [128, 1024], [16], [-1]
    phase, expected = schedule(q, Q, start, first, gaps, offsets, "MV")
    seen = inspect(phase, expected, Q, q, n)
    literal = AUDIT["_literal"](n, phase)
    assert literal and literal[0] == "".join(seen.get(i, "?") for i in range(1, n + 1))
    # Every translation has a different fresh member. One future site changes sign.
    fresh = [q+2*Q*(start-1+i*16+r) for i, r in enumerate(first)]
    future = q+2*Q*(start-1+first[1])
    desired = {a+i: bit for a in fresh for i, bit in enumerate("MV")}
    desired.update({future: "V", future+1: "M"})
    target = "".join(desired.get(x, expected.get(x, "M")) for x in range(1, n+1))
    before, after = [], []
    for x, sign in enumerate(target, 1):
        if x in expected and x not in desired:
            before.append([(x, "R", sign)])
        elif x not in expected or x in (future, future+1):
            (before if x % Q > q+1 else after).append([(x, "R", sign)])
    assert AUDIT["replay"](target, before+[phase]+after) == n-4+len(phase)
    # Removing the second guard offset makes the false mirror a new write.
    bad, same = schedule(q, Q, start, first, gaps, offsets, "MV", shift=0)
    assert same == expected
    try:
        inspect(bad, same, Q, q, n)
    except AssertionError as exc:
        assert str(exc).startswith("current columns")
    else:
        raise AssertionError("unguarded mirror passed")
    # A third unit step runs straight into the first tail tip.
    try:
        inspect(phase+[(phase[-1][0]-1, "R", "M")], expected, Q, q, n)
    except ValueError as exc:
        assert "prior tip" in str(exc)
    else:
        raise AssertionError("illegal triple accepted")
    print("Signed replay, changing fresh radii, future overwrite, two mutations passed")


def stopping():
    # Columns list numbers of fresh, reusable, forbidden draws out of four.
    # Exhaust the event 'j-th non-reusable is fresh and there was no failure'.
    tests = 0
    for cells in product(((1, 2, 1), (2, 0, 2), (1, 3, 0), (2, 1, 1)), repeat=4):
        for j in range(1, 5):
            delivered, ready = 0, 0
            for letters in product(range(3), repeat=4):
                weight, used, bad = 1, 0, False
                for c, item in zip(cells, letters):
                    weight *= c[item]
                    if used < j:
                        used += item != 1
                        bad |= item == 2
                if used == j:
                    ready += weight
                    delivered += weight * (not bad)
            assert Fraction(delivered, 4**4) >= Fraction(ready, 4**4 * 2**j)
            tests += 1
    print("Exact small non-identical stopping laws:", tests)


def entropy(counts):
    n = sum(counts)
    return sum((k/n)*log2(n/k) for k in counts if k)


def prices():
    types = 0
    for counts in product(range(9), repeat=4):
        N = sum(counts)
        if not N:
            continue
        f, *rest = sorted(counts, reverse=True)
        price = 0
        for k in rest:
            price += (f+k) / N * entropy([f, k])
            f += k
        assert abs(price-entropy(counts)) < 1e-12
        types += 1
    print("Four-symbol price identities:", types)


if __name__ == "__main__":
    geometry()
    complete()
    stopping()
    prices()
