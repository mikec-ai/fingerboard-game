"""Exact maximum cyclic digit masks for the single-level and delayed tests.

Usage: python3 -B crease/survival/search.py [--through 64] [--table] [--audit]

Place 0 by translation. Remaining vertices are digits. Pair conflicts are
short circular distances. On three ordered distinct vertices the three
possible cuts of the circle give the differences of the three cyclic gaps
as midpoint errors. The only middle digit worth checking on a line is the
one between the other two, since the gaps are at least two. Thus a triple
is forbidden iff any two cyclic gaps differ by at most two. Store these
ternary conflicts relative to the first digit and propagate them forward
when choosing the second. The objective is cardinality, not orbit count.
"""

from argparse import ArgumentParser
from itertools import combinations, combinations_with_replacement, product
from math import log
from typing import NamedTuple


class Optimum(NamedTuple):
    digits: tuple[int, ...]
    nodes: int


def maximum(base: int, *, strict: bool = False, delayed_only: bool = False) -> Optimum:
    """Maximum cardinality and visited nodes, breaking ties lexicographically.

    strict requires cyclic separation >=3. The delayed test allows >=2.
    delayed_only requires at least one pair at distance two. By translation
    we can fix that pair to 0 and 2. The empty tuple indicates no solution.
    """
    if base < 2 or (strict and delayed_only):
        raise ValueError("require base >= 2 and compatible conditions")
    gap = 3 if strict else 2
    if base < 2*gap:
        return Optimum(() if delayed_only else (0,), 1)

    # forbid[h] has bit d set if (0,h,d) is a forbidden increasing triple.
    forbid = [0]*base
    for h in range(gap, base-2*gap+1):
        for d in range(h+gap, base-gap+1):
            p, q, r = h, d-h, base-d
            if min(abs(p-q), abs(p-r), abs(q-r)) <= 2:
                forbid[h] |= 1 << d

    best = ()
    nodes = 0

    def visit(taken, available):
        nonlocal best, nodes
        nodes += 1
        if len(taken) > len(best):
            best = taken
        while len(taken) + available.bit_count() > len(best):
            # Include the smallest candidate and try excluding it next.
            bit = available & -available
            available ^= bit
            j = bit.bit_length() - 1
            future = available & ~(bit * ((1 << gap)-1))
            for i in taken:
                future &= ~(forbid[j-i] << i)
            visit(taken + (j,), future)

    choices = (1 << (base-gap+1)) - (1 << gap)
    if delayed_only:
        visit((0, 2), choices & ~forbid[2] & ~15)
    else:
        visit((0,), choices)
    return Optimum(best, nodes)


def shifted_test(base, digits, *, strict=False):
    """Literal translated triple replay. No optimizations from maximum()."""
    for s in range(base):
        row = sorted((x+s) % base for x in digits)
        if not strict and row[-1] + 2 > row[0] + base:
            return False
        for x, y, z in combinations_with_replacement(row, 3):
            if x == z or abs(x+z-2*y) > 2:
                continue
            if strict or x < y < z or abs(x+z-2*y) != 2:
                return False
    return True


def audit(base, results):
    """Replay all feasible anchored sets by explicit rotations and extension.

    No pruning by the current optimum. Translation places the smallest of
    each triple at zero before rotating through every cut. Heredity allows
    discarding a branch as soon as any translated triple fails.
    """
    bad = [[False]*base for _ in range(base)]
    for i, j in combinations(range(1, base), 2):
        for shift in range(base):
            x, y, z = sorted((shift, (i+shift) % base, (j+shift) % base))
            if abs(x+z-2*y) <= 2:
                bad[i][j] = True
                break
    counts = [0, 0, 0]
    winners = [(), (), ()]
    top = []

    def extend(seq, strict):
        if len(seq) > len(winners[1]):
            top.clear()
        if len(seq) >= len(winners[1]):
            top.append(seq)
        for index, accept in enumerate([strict, True, not strict]):
            if accept:
                counts[index] += 1
                if len(seq) > len(winners[index]):
                    winners[index] = seq
        for x in range(seq[-1]+2, base-1):
            if not any(bad[j-i][x-i] for i, j in combinations(seq, 2)):
                extend(seq + (x,), strict and x-seq[-1] >= 3 and x <= base-3)

    extend((0,), True)
    assert winners == [result.digits for result in results], (base, winners, results)
    # Every anchored rotation of a nonempty set subtracts one of its digits.
    orbits = {min(tuple(sorted((x-y) % base for x in mask)) for y in mask)
              for mask in top}
    return counts, len(top), len(orbits)


def controls(limit=10):
    """Check all three objectives against direct enumeration at small bases."""
    checked = 0
    for base in range(2, limit+1):
        best = [(), (), ()]
        for size in range(1, base+1):
            for mask in combinations(range(base), size):
                checked += 1
                simple = shifted_test(base, mask, strict=True)
                delayed = shifted_test(base, mask)
                for i, ok in enumerate([simple, delayed, delayed and not simple]):
                    if ok and size > len(best[i]):
                        best[i] = mask
        for i, solution in enumerate(best):
            result = maximum(base, strict=i == 0, delayed_only=i == 2)
            assert result.digits == solution, (base, i, result, solution)
    # Failure of a linear-gap test that ignores the cut between 0 and M.
    # (0,2,7) looks safe with gaps 2 and 5, but the third gap is also 5.
    assert abs(0+7-2*2) > 2 and not shifted_test(12, (0, 2, 7))
    return checked


def cluster(modulus, centers, factor=7):
    """Replace each code symbol a by the two alternatives factor*a + {0,2}."""
    return factor * modulus, tuple(factor*a + b for a in centers for b in (0, 2))


def modular_safe(modulus, centers):
    """Only constant triples solve a+c = 2b modulo the alphabet size."""
    codes = set(centers)
    return all(a == b or (2*b-a) % modulus not in codes for a in codes for b in codes)


def lift_controls():
    total = 0
    for m in range(1, 11):
        for size in range(1, m+1):
            for centers in combinations(range(m), size):
                if modular_safe(m, centers):
                    base, digits = cluster(m, centers)
                    assert shifted_test(base, digits)
                    assert not shifted_test(base, digits, strict=True)
                    total += 1
    # (0,2,k) is a forbidden triple when k is 3 through 6.
    assert modular_safe(3, (0, 1))
    for k in range(3, 7):
        assert not shifted_test(*cluster(3, (0, 1), k))
    return total


def sphere_bound(q, n):
    """Pigeonhole lower bound from one squared-norm shell of [0,q)^n.

    Encode each vector in radix 2q-1. All coordinate sums fit into that
    radix and the integer residual has absolute value below the modulus.
    On a shell, a midpoint forces all three vectors equal by strict convexity.
    """
    if q < 2 or n < 1:
        raise ValueError("require q >= 2 and n >= 1")
    shells = 1 + n*(q-1)**2
    return 7*(2*q-1)**n, 2*((q**n + shells-1)//shells)


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--through', type=int, default=64)
    parser.add_argument('--table', action='store_true')
    parser.add_argument('--audit', action='store_true',
                        help='also enumerate every anchored feasible set')
    args = parser.parse_args()
    if args.through < 2:
        parser.error('--through must be at least two')
    if not __debug__:
        parser.error('assertions required')
    print('Masks checked exhaustively:', controls())
    print('Modular lifts checked:', lift_controls())
    if args.table:
        print('M strict delayed delayed-only',
              'top-anchored top-cyclic-orbits' if args.audit else '',
              'digits-of-delayed-only')
    first = [None, None, None]
    nodes = [0, 0, 0]
    gains = []
    totals = [0, 0, 0]
    for base in range(2, args.through+1):
        results = [maximum(base, strict=True), maximum(base), maximum(base, delayed_only=True)]
        audit_columns = []
        if args.audit:
            counts, *audit_columns = audit(base, results)
            for i, count in enumerate(counts):
                totals[i] += count
        sizes = [len(x.digits) for x in results]
        for i, (mask, count) in enumerate(results):
            nodes[i] += count
            if not mask:
                assert i == 2 and base < 4
                continue
            assert shifted_test(base, mask, strict=i == 0)
            if i == 2:
                assert not shifted_test(base, mask, strict=True)
            if first[i] is None and len(mask)**2 > base:
                first[i] = base, mask
        assert sizes[1] == max(sizes[0], sizes[2])
        if sizes[1] > sizes[0]:
            gains.append(base)
        if args.table:
            print(base, *sizes, *audit_columns, results[2].digits)
    print('Through', args.through, 'strict / delayed / delayed-only search nodes:', *nodes)
    if args.audit:
        print('Anchored masks checked (strict / delayed / delayed-only):', *totals)
    print('Bases with a strict increase in maximum K:', gains)
    for label, record in zip(['strict', 'delayed', 'delayed-only'], first):
        print('First K² > M for', label, record)
    # Ternary vectors give a small explicit modular alphabet.
    centers = tuple(a*9+b*3+c for a, b, c in product(range(2), repeat=3))
    assert modular_safe(27, centers)
    m, d = cluster(27, centers)
    assert shifted_test(m, d) and not shifted_test(m, d, strict=True)
    print('Ternary lift:', m, d, 'D =', log(len(d), m))
    for q, n in [(8, 32), (128, 128), (65536, 1024)]:
        m, k = sphere_bound(q, n)
        # Exact integer comparison, independent of the displayed decimal.
        assert k**2 > m
        print('Sphere q =', q, 'n =', n, 'dimension lower bound (approx.)', log(k, m))


if __name__ == '__main__':
    main()
