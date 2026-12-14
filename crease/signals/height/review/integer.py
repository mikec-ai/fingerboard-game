"""Literal decomposition tests for discrete.md, no search code imported."""

from collections import Counter
from fractions import Fraction as F
from itertools import product


def coherent(points):
    available = set(points)
    return [
        (a, b, c, a + b - c)
        for a, b, c in product(points, repeat=3)
        if a + b - c in available
    ]


def full(n):
    return (2 * n**3 + n) // 3


def mixed():
    cases = missed = 0
    first = None
    for n in range(1, 8):
        assert len(coherent(range(n))) == full(n)
        for mask in range(1, 1 << n):
            a = [x for x in range(n) if mask >> x & 1]
            xs = coherent(a)
            for m in range(1, min(4, n) + 1):
                zs = coherent(range(m))
                ys = Counter(
                    (a0 - b0, a1 - b1, a2 - b2, a3 - b3)
                    for a0, a1, a2, a3 in xs
                    for b0, b1, b2, b3 in zs
                )
                assert sum(ys.values()) == len(xs) * full(m)
                assert all(
                    y[0] + y[1] == y[2] + y[3] and min(y) >= 1 - m and max(y) < n
                    for y in ys
                )
                best = max(
                    len(coherent([x for x in a if t <= x < t + m]))
                    for t in range(1 - m, n)
                )
                assert max(ys.values()) <= best
                assert full(n + m - 1) * best >= len(xs) * full(m)
                cases += 1
                if any(min(y) < 0 for y in ys):
                    missed += 1
                    first = first or (n, a, m)
    print(
        "Decompositions, cases losing terms without enlargement, first",
        cases,
        missed,
        first,
    )


def constants():
    eta = F(1, 10**6)
    assert 4 * F(1, 2**24) < eta
    assert F(5, 100) * F(25, 10000) * F(25, 1000) > 3 * eta
    assert 24 * (2**22 + 1) + 2 < 2**30 and eta * 2**22 > 4
    # D_n >= 2n^3/3 gives 2B sqrt(2n D_n) / D_n <= eta sqrt(3)/4.
    assert 8 * (eta / 8) ** 2 / F(2, 3) < (eta / 2) ** 2
    assert eta / 8 / 6 > F(1, 2**40) / 2
    assert 2**17 * F(5, 10000) > 1
    # Integer self-count from an equal-sum histogram.
    for n in (2**17, 2**24, 2**24 + 17, 2**30):
        assert full(n + max(1, n // 2**24) - 1) < (1 + eta) * full(n)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions must be enabled.")
    constants()
    mixed()
