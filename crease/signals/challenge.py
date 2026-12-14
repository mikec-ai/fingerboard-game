"""Exact attacks on the sharp coefficient argument. Run python3 -B challenge.py.

No compiler imports. Matrix rows are radii. Columns are translations, collapsed
by multiplicity only when their complete outcomes on all radii agree.
"""
from collections import Counter, defaultdict
from fractions import Fraction as F
from itertools import product
from math import prod
from random import Random


def controls():
    # A common smoothing cannot be replaced by a different one at each size.
    # On Z/9, use two disjoint two-point sets. At m=j average over the group.
    # At larger sizes use singleton averaging, so every mixed product is zero.
    j, beta = 128, F(1, 100)
    limit = 64 * (2*j + 1) * 100
    target = beta * (F(2, 7) - beta)**j / (64 * limit)
    ratio = target / F(2, 9)**j
    assert ratio > 1
    print("Size-dependent smoothing misses the threshold by a factor", int(ratio), "or more")

    # Two radii with common noise preserve a deterministic difference. Mod 49
    # a period-seven subset gives an exact counterexample to the weakened
    # Fourier estimate. Nonconstant modes of its indicator have magnitude
    # sqrt(2)/7 or zero, since each nonzero residue occurs once as a difference.
    S = {1, 2, 4}
    assert Counter((x-y) % 7 for x in S for y in S if x != y) == Counter(range(1, 7))
    def f(x):
        return int(x % 7 in S)
    shared = F(sum((7*f(b-7-w) - 3) * f(b-28-w)
                   for b in range(49) for w in range(49)), 7 * 49**2)
    independent = sum((7*f(b-7-w) - 3) * f(b-28-z)
                      for b in range(49) for w in range(49) for z in range(49))
    assert shared == F(12, 49) and shared**2 > F(2, 49) and independent == 0
    print("Shared-noise Fourier error", shared, "versus zero for independent noise")


def tips():
    # Distances in half-lane units. Push *all* old tips through each setup,
    # including the moving original apex. Track the nearest forbidden level.
    cases = 0
    for k in range(1, 11):
        for signs in product((-1, 1), repeat=k):
            r = [100*i*i + e for i, e in enumerate(signs, 1)]
            old = [0]
            for axis in [x+y for x, y in zip(r, r[1:])] + [2*r[-1]]:
                assert axis not in old
                old = [axis + abs(x-axis) for x in old] + [axis]
            assert old[0] - old[-1] == min(old[:-1]) - old[-1] == 2*r[0]
            cases += 1
    print(cases, "perturbed setups reached the first forbidden level at r1")


def split(blocks, column):
    result = []
    for group in blocks:
        by_value = defaultdict(list)
        for i in group:
            by_value[column[i]].append(i)
        result.extend(tuple(g) for g in by_value.values())
    return tuple(result)


def energy(columns, blocks):
    value = F(0)
    for group in blocks:
        total = 0
        for col, weight in columns.items():
            counts = Counter(col[i] for i in group)
            total += weight * sum(counts[t]**2 for t in range(3))
        value += F(total, len(group))
    return value / (sum(map(len, blocks)) * sum(columns.values()))


def discrepancy(columns, blocks):
    """Exact supremum over all row and column weights in [-1,1]. Tiny tests only."""
    rows = len(next(iter(columns)))
    best = F(0)
    for tail in product((-1, 1), repeat=rows-1):
        signs = [1, *tail]
        # Block averaging is self-adjoint, so center the row weights instead.
        for group in blocks:
            mean = F(sum(signs[i] for i in group), len(group))
            for i in group:
                signs[i] -= mean
        for t in range(3):
            total = sum(w * abs(sum(signs[i] for i in range(rows) if col[i] == t))
                        for col, w in columns.items())
            best = max(best, total)
    return best / (rows * sum(columns.values()))


def partition(columns, s, audit=False):
    blocks = (tuple(range(len(next(iter(columns))))),)
    value = energy(columns, blocks)
    for _ in range(s):
        candidates = (split(blocks, c) for c in columns)
        after, candidate = max((energy(columns, new), new) for new in candidates)
        gain = after - value
        if audit:  # Exponential oracle, only for tiny matrices.
            assert discrepancy(columns, blocks)**4 <= gain
        if s * gain <= 1:
            return blocks
        value, blocks = after, candidate
    raise AssertionError("more than unit energy spent")


def count(columns, blocks, j):
    """Integer numerator of the good count under uniform draws in the given blocks."""
    total = 0
    for col, weight in columns.items():
        p = [1]
        for group, outcomes in zip(blocks, col):
            q = [0] * (len(p) + 2)
            for i in group:
                t = outcomes[i]
                if t >= 0:
                    for a, value in enumerate(p):
                        q[a+t] += value
            p = q
        total += weight * p[j]
    return total


def experiment():
    # Check every 3-row 2-column matrix with four labels, including invalid.
    for entries in product(range(-1, 3), repeat=6):
        partition(Counter((entries[:3], entries[3:])), 16, audit=True)
    print("4096 four-label matrices passed the exact discrepancy and stopping checks")

    # Small legal square bands, both signs of the radius required, no wrapping.
    # The split budgets are forced controls, unrelated to the asymptotic schedule.
    rng = Random(1749)
    n, D = 2200, 100
    radii = [[i*i*D + e for e in (-1, 0, 1)] for i in (1, 2, 3)]
    tests = losses = exact = 0
    for _ in range(8):
        color = rng.choices([-1, 0, 1], [2, 1, 1], k=n)
        def pair(b, r):
            if min(b-r, n-1-b-r) < 0 or min(color[b-r], color[b+r]) < 0:
                return -1
            return color[b-r] + color[b+r]
        cols = Counter(tuple(tuple(pair(b, r) for r in choices) for choices in radii)
                       for b in range(n))
        marginal = []
        for i in range(3):
            hist = Counter()
            for col, w in cols.items():
                hist[col[i]] += w
            marginal.append(hist)
        for j in (2, 4):
            literal = {}
            for idx in product(range(3), repeat=3):
                rs = [group[i] for group, i in zip(radii, idx)]
                hits = 0
                for b in range(max(rs), n-max(rs)):
                    c = [color[b+z*r] for r in rs for z in (-1, 1)]
                    hits += min(c) >= 0 and sum(c) == j
                literal[idx] = hits
            for s in (2, 256):
                choices = [partition(hist, s, audit=True) for hist in marginal]
                def expected(blocks):
                    return F(count(cols, blocks, j), prod(map(len, blocks)))
                for blocks in product(*choices):
                    assert count(cols, blocks, j) == sum(literal[x] for x in product(*blocks))
                best = max(product(*choices), key=expected)
                goal = expected(best)
                for i in range(3):
                    best = max((best[:i] + ((r,),) + best[i+1:] for r in best[i]), key=expected)
                score = literal[tuple(g[0] for g in best)]
                assert score == expected(best) and score >= goal
                exact += score == max(literal.values())
                losses += score < max(literal.values())
                tests += 1
    assert losses > 0 and exact > 0
    print(tests, "block searches attained their expectations,", losses, "missed the optimum")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("assertions required")
    controls()
    tips()
    experiment()
