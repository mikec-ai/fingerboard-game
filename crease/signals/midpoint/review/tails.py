"""Signed terminal tails. Exhaustive small controls, independent of the placement compiler."""

from collections import defaultdict
from itertools import accumulate, combinations, product


def split(t, signs):
    """Enumerate symmetric subsets by sum, keeping all complementary pairs."""
    groups = defaultdict(list)
    for i, j in combinations(range(len(t)), 2):
        total = signs[i] * t[i] + signs[j] * t[j]
        if total > 0:
            # A positive total forces the larger magnitude to have positive sign.
            assert signs[j] == 1
            groups[total].append((i, j, signs[i]))
    return groups


def review(t, signs):
    h = len(t)
    given = {v * s for v, s in zip(t, signs)}
    best = 1
    for total, pairs in split(t, signs).items():
        # Complement checking is independent of pairing and ordering.
        matched = {x for x in given if total - x in given}
        assert len(matched) in {2 * len(pairs), 2 * len(pairs) + 1}
        best = max(best, len(matched))
        diff = [(i, j) for i, j, s in pairs if s == -1]
        m = len(diff)
        assert 2 * m + m // 2 <= h
        for (i, j), (u, v) in zip(diff, diff[1:]):
            assert u >= i + 2 and v > j and j - i > v - u
        sums = [(i, j) for i, j, s in pairs if s == 1]
        ratios = [(u - i, j - v) for (i, j), (u, v) in zip(sums, sums[1:])]
        assert all(p > q > 0 for p, q in ratios)
        assert all(p * b > q * a for (p, q), (a, b) in zip(ratios, ratios[1:]))
        assert sum(p + q for p, q in ratios) <= h - 1
    return best


def ceiling(h, b):
    # Bound each type separately. This deliberately has lower-order slack.
    return 1 + 2 * ((2 * h + 1) // 5) + 2 * (1 + b * (b - 1) // 2 + (h - 1) // (b + 1))


def main():
    # A signed symmetric tail exists even at eight, so a blanket impossibility fails.
    t = [3, 7, 12, 18, 25, 34, 44, 55]
    s = [1, -1, 1, -1, 1, 1, 1, 1]
    assert review(t, s) == 8
    assert review(t, [1] * 8) < 8
    print("Full signed witness", sorted(x * y for x, y in zip(t, s)))
    # Search all increasing jump sequences with maximum jump at most ten.
    for h in range(1, 11):
        cases = best = 0
        for gaps in combinations(range(1, 11), h):
            t = list(accumulate(gaps))
            for signs in product((-1, 1), repeat=h):
                best = max(best, review(t, signs))
                cases += 1
        print("Length, cases, most symmetric positions", h, cases, best)
    # The asymptotic bound is nontrivial here. With equal jumps, all
    # positions could instead be kept by reflecting x in (h+1)/2.
    h = 10**6
    limit = ceiling(h, 100)
    assert limit < h and all(1 <= h + 1 - x <= h for x in (1, 2, h))
    print("Certified ceiling at a million positions", limit)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions must be enabled")
    main()
