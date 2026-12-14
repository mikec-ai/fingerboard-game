"""Finite counting and independent high-precision robustness checks."""

from itertools import product
from math import comb
from review_real import encode


def log_bound(n, t, q):
    """Strict upper exponent on #tables. A nonbinding result may exceed n."""
    a = 2 * sum(comb(n - 1, i) for i in range(min(t, n - 1) + 1))
    return (a * (8 * ((n << q) + 3)) ** t).bit_length()


def budget(n, t):
    q = 0
    while log_bound(n, t, q) <= n:
        q += 1
    return q


def trace(pivots, n, den):
    taps = []
    for i in range(n + 1):
        u = (2 * i + 1) * (den // 2)
        seq = []
        for p in pivots:
            assert u != p
            seq.append(u > p)
            u = p + abs(u - p)
        taps.append(seq)
    return taps


def robust():
    count = 0
    for n in range(1, 8):
        for labels in product((-1, 1), repeat=n):
            for m in range(2, 7):
                c = encode(list(labels), m)
                t = len(c.nodes)
                scale = 2 * t + 2
                den = scale << c.q
                pivots = [p * scale for p, _ in c.nodes]
                std = trace(pivots, n, den)
                scores = [
                    sum(tap * w for tap, (_, w) in zip(row, c.nodes)) for row in std
                ]
                assert all(
                    y * (b - a) > 0 for a, b, y in zip(scores, scores[1:], labels)
                )
                for offsets in (
                    [1] * t,
                    [-1] * t,
                    [(-1) ** i for i in range(t)],
                    [(-1) ** (i + 1) for i in range(t)],
                ):
                    assert (
                        trace([b + x for b, x in zip(pivots, offsets)], n, den) == std
                    )
                    count += 1
    return count


if __name__ == "__main__":
    print("Perturbed chains", robust())
    n, t = 100000, 895
    q = budget(n, t)
    for v in (0, q - 1, q, 229):
        print("q, strict upper exponent", v, log_bound(n, t, v))
    for t in range(1, 150):
        for k in range(1, t + 1):
            assert 2 * k * sum(range(t, 0, -k)) <= t * t + 2 * k * t
    print("Batch endpoint sums checked")
