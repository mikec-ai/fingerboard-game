"""Exact checks for symmetric approximate progressions. Python 3.11+, no dependencies."""

from collections import Counter, defaultdict
from fractions import Fraction as Q
from itertools import combinations, product
from math import ceil


def near(xs, eps):
    """Eliminate the start and real gap by pairwise intersections of start intervals."""
    bounds = [
        ((xs[j] - xs[i]) / (j - i + 2 * eps), (xs[j] - xs[i]) / (j - i - 2 * eps))
        for i, j in combinations(range(len(xs)), 2)
    ]
    return max(a for a, _ in bounds) < min(b for _, b in bounds)


def certify(xs, eps, step):
    """Check a supplied integer gap directly, using twice the midpoint."""
    u = xs[0] + xs[-1]
    return (
        step > 0
        and list(xs) == sorted(set(xs))
        and all(x + y == u for x, y in zip(xs, reversed(xs)))
        and all(
            abs(2 * x - u - (2 * i + 1 - len(xs)) * step) < 2 * eps * step
            for i, x in enumerate(xs)
        )
    )


def tiny():
    eps = Q(1, 8)
    xs = [
        (0, a, b, d)
        for d in range(3, 11)
        for a, b in combinations(range(1, d), 2)
        if near((0, a, b, d), eps)
    ]
    first = next(x for x in xs if x[0] + x[3] != x[1] + x[2])
    assert first == (0, 3, 6, 10)
    assert not certify(first, eps, 3)
    assert certify((0, 5, 9, 14), eps, 5)
    assert not certify((0, 5, 9, 15), eps, 5)
    assert not certify((0, 5, 9, 14), Q(1, 10), 5)
    # A whole ladder can be very close to an AP and have no repeated pair sum.
    k, scale = 19, 10000
    ladder = [i * scale + i**2 for i in range(k)]
    assert near(ladder, eps)
    assert len({a + b for a, b in combinations(ladder, 2)}) == k * (k - 1) // 2
    print("First 4-site failure of symmetry at 1/8", first)


def coherent(xs):
    table = Counter(u + v for u in xs for v in xs)
    return sum(m**2 for m in table.values())


def local(points, n, m, z):
    """Histograms, variance, mixed bound and deficit. All comparisons exact."""
    tmax = n // 4
    dm = (2 * m**3 + m) // 3
    h = n + m - 1
    dh = (2 * h**3 + h) // 3
    lam = max(coherent([x for x in points if a <= x < a + m]) for a in range(1 - m, n))
    profiles = []
    for t in range(1, tmax + 1):
        hist = Counter(
            u + v
            for u, v in product(range(m), repeat=2)
            if z - t + u in points and z + t + v in points
        )
        # An inverse check using pairs of original coordinates.
        direct = Counter(
            x + y - 2 * z
            for x, y in product(points, repeat=2)
            if z - t <= x < z - t + m and z + t <= y < z + t + m
        )
        assert hist == direct
        profiles.append([hist[s] for s in range(2 * m)])
    gram = [
        sum(u * v for u, v in zip(row, col)) for row, col in product(profiles, repeat=2)
    ]
    assert max(gram) <= lam
    loss = lam * tmax**2 - sum(gram)
    assert 0 <= loss <= lam * dh - coherent(points) * dm
    totals = [sum(col) for col in zip(*profiles)]
    assert sum(v**2 for v in totals) == sum(gram)
    variance = sum(
        (tmax * v - total) ** 2 for row in profiles for v, total in zip(row, totals)
    )
    assert variance <= tmax * loss
    assert (
        sum(
            total**2
            for row in profiles
            for v, total in zip(row, totals)
            if 2 * tmax * v < total
        )
        <= 4 * variance
    )
    return loss, variance


def variance_cases():
    cases = positive = 0
    for n in (8, 9):
        for mask in range(1, 1 << n):
            points = {x for x in range(n) if mask >> x & 1}
            for m in range(1, 4):
                for z in range(ceil(Q(n, 4)), 3 * n // 4):
                    loss, var = local(points, n, m, z)
                    cases += 1
                    positive += var > 0
    assert positive > 0
    print("Small local cases, positive variance", cases, positive)


def rounding():
    # Measure of real steps that send any one radius to the specified bad t.
    tried = 0
    largest = Q(0)
    for k in range(2, 48):
        for n in (128 * k, 128 * k + 17):
            low = Q(n, 8 * k)
            high = 2 * low
            weights = Counter()
            for i in range(k):
                h = Q(2 * i + 1, 2)
                for t in range(int(h * low), int(h * high) + 1):
                    assert 1 <= t <= n // 4
                    weights[t] += min(high, (t + 1) / h) - max(low, t / h)
            assert sum(weights.values()) == k * (high - low)
            largest = max(largest, max(weights.values()))
            assert largest < 4
            tried += len(weights)
    print("Radius exclusions and largest sum of lengths", tried, largest)


def coloring():
    """Small sphere colorings, using a literal pair scan as the oracle."""
    for d in (2, 3):
        q = 2**d
        palette = defaultdict(set)
        n = (2 * q) ** d
        for x in range(n):
            ds = [x // (2 * q) ** j % (2 * q) for j in range(d)]
            color = tuple(y // q for y in ds), sum((y % q) ** 2 for y in ds)
            palette[color].add(x)
        for part in palette.values():
            assert not any(
                (x + y) % 2 == 0 and (x + y) // 2 in part
                for x, y in combinations(part, 2)
            )
        assert len(palette) <= 2**d * (1 + d * (q - 1) ** 2)
        print(
            "3-AP-free coloring. Length, colors, largest class",
            n,
            len(palette),
            max(map(len, palette.values())),
        )


def full_threshold():
    """A sparse-in-each-pair-of-sites example at the actual sufficient size."""
    k, eps, a = 2, Q(1, 8), 1
    ratio = ceil(2**20 * k**2 / eps)
    levels = 2**20 * k * (a + 1)
    e = ratio.bit_length() - 1
    assert 2**e == ratio
    # W = ratio**levels, A is the even sites, alpha = 1/2. Use shift counts
    # for the astronomical length, and exact counts in one real window.
    w_bits = e * levels
    w = 1 << w_bits
    j = levels - 2
    n = w >> (e * j)
    m = n // ratio
    assert (w - 2).bit_length() <= w_bits < w.bit_length()
    assert n == ratio**2 and m == ratio

    def energy(width):
        return (2 * width**3 + width) // 3

    def density(width):
        return Q(energy(width // 2), energy(width))

    eta = Q(1, 2**18 * k)
    assert density(n) > (1 - eta) * density(m)
    lam = energy(m // 2)
    deficit = lam * energy(n + m - 1) - energy(n // 2) * energy(m)
    assert 0 <= deficit < 2 * eta * lam * n**3
    # For every coarse radius the fine sum m-2 has at least m/2 - 1 choices.
    z, s = n // 2, m - 2
    step = Q(n, 8 * k) + Q(2, 3)
    gap = ceil(step)
    valid = []
    for i in range(k):
        radius = int(Q(2 * i + 1, 2) * step)
        parity = (z - radius) % 2
        count = (s - parity) // 2 + 1
        assert count >= m // 2 - 1 >= m // 256
        endpoints = [
            (z - radius + u, z + radius + s - u)
            for u in (parity, parity + 2 * (count - 1))
        ]
        valid.append(endpoints)
    for pairs in product(*valid):
        xs = sorted(q for pair in pairs for q in pair)
        assert all(0 <= x < n and x % 2 == 0 for x in xs)
        assert certify(xs, eps, gap) and near(xs, eps)
        assert not certify(xs[:-1] + [xs[-1] + 2], eps, gap)
    print("Even sites at the length threshold. log2 W, n, m, gap", w_bits, n, m, gap)
    print("One literal witness", xs)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions must be enabled.")
    tiny()
    variance_cases()
    rounding()
    coloring()
    full_threshold()
