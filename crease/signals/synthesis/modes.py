"""Finite graph entropy bounds for alternating groups on a path. Python 3.11+."""

from decimal import Decimal, localcontext
from math import fsum, log2


def sets(k):
    """All independent sets of a path as masks. All maximal ones by domination."""
    xs = [0]
    for i in range(k):
        xs += [x | (1 << i) for x in xs if i == 0 or not x & (1 << (i - 1))]
    full = (1 << k) - 1
    return xs, [x for x in xs if (x | x >> 1 | x << 1) & full == full]


def subsets(y):
    x = y
    while True:
        yield x
        if not x:
            break
        x = (x - 1) & y


def incidence(k):
    xs, ys = sets(k)
    pos = {x: i for i, x in enumerate(xs)}
    edges = [[pos[x] for x in subsets(y)] for y in ys]
    ends = [(x & 1) + ((x >> (k - 1)) & 1) for x in xs]
    return edges, ends


def optimize(k, steps):
    edges, ends = incidence(k)
    phi = (1 + 5**0.5) / 2
    p = [phi ** (2 - e) / (phi**2 + 1) / phi ** (k - 1) for e in ends]
    assert abs(fsum(p) - 1) < 1e-12
    q = [1 / len(edges)] * len(edges)
    for _ in range(steps):
        a = [0.0] * len(p)
        for row, w in zip(edges, q):
            for i in row:
                a[i] += w
        r = [s / v for s, v in zip(p, a)]
        q = [w * sum(r[i] for i in row) for row, w in zip(edges, q)]
        assert abs(fsum(q) - 1) < 1e-10
    # The verifier needs only a positive integer list, independent of the search.
    return [max(1, round(w * 10**16)) for w in q]


def check(k, weights):
    """Recompute objective and dual slack from scratch to high precision."""
    edges, ends = incidence(k)
    assert len(edges) == len(weights) and all(type(w) is int and w > 0 for w in weights)
    den = sum(weights)
    nums = [0] * len(ends)
    for row, w in zip(edges, weights):
        for i in row:
            nums[i] += w
    assert min(nums) > 0
    with localcontext() as ctx:
        ctx.prec = 40
        phi = (1 + Decimal(5).sqrt()) / 2
        lg2 = Decimal(2).ln()
        p = [phi ** (2 - e) / (phi**2 + 1) / phi ** (k - 1) for e in range(3)]
        P = [p[e] for e in ends]
        assert abs(sum(P) - 1) < Decimal("1e-30")
        a = [Decimal(v) / den for v in nums]
        logs = {v: v.ln() / lg2 for v in set(a)}
        g = -sum(s * logs[v] for s, v in zip(P, a))
        ratios = [s / v for s, v in zip(P, a)]
        gap = max(sum(ratios[i] for i in row) for row in edges).ln() / lg2
        H = -sum(P.count(s) * s * s.ln() / lg2 for s in p)
        lo = phi.ln() / lg2 + (g - gap - H) / k
        hi = (g + 2 / (phi**2 + 1)) / k
        print(
            "k, masks, maximal, g(Q), log2 lambda, lower, upper",
            k,
            len(P),
            len(edges),
            *(f"{v:.10f}" for v in (g, gap, lo, hi)),
        )
        return lo, hi


def tilings(k):
    if k == 0:
        yield ""
    if k >= 2:
        for tail in tilings(k - 2):
            yield "*0" + tail
    if k >= 3:
        for tail in tilings(k - 3):
            yield "010" + tail


def tiles():
    from itertools import product

    phi = (1 + 5**0.5) / 2
    r = phi**-3
    bits = (-r * log2(r) - (1 - r) * log2(1 - r)) / (2 + r)
    print("Tile rate", bits)
    pad = [1, 1, 2]
    for k in range(1, 21):
        if k > 2:
            pad.append(pad[-2] + pad[-3])
        assert len(sets(k)[1]) == pad[k]
        found = set()
        for tile in tilings(k):
            for word in product(*[("0", "1") if c == "*" else (c,) for c in tile]):
                x = int("".join(word), 2)
                assert x not in found and not x & (x >> 1)
                found.add(x)
    print("Disjoint tile families and maximal counts checked to 20")


if __name__ == "__main__":
    tiles()
    for k in [6, 12, 18, 20, 24]:
        check(k, optimize(k, 55 if k == 24 else 100))
