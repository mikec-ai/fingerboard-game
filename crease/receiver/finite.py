"""Integer-only replay for the Study 025 receiver. Run python3 -B crease/receiver/finite.py.

Choose one B in {1,...,n} for both coordinates of x + sqrt(2)y. Every
distinct pair of ordered messages from B² must be at least one unit apart.
Enumerate all largest alphabets, including ties, and then maximize their gap.
Only the Python 3.10+ standard library is needed.
"""
from collections import Counter
from functools import cmp_to_key
from itertools import combinations, product
from math import isqrt


def largest(n):
    """Return all winners modulo translation and reflection, and nodes visited.

    A positive difference e in the second coordinate forbids d in the
    first when |d - sqrt(2)e| < 1. The two forbidden integers are floor
    and ceiling. Each difference can occur on either coordinate, with
    either sign, independently. One zero difference is always safe.
    """
    conflict = [0] * n
    for e in range(1, n):
        m = isqrt(2*e*e)
        for d in (m, m+1):
            if d < n:
                conflict[d] |= 1 << e
                conflict[e] |= 1 << d
    banned = sum(1 << d for d in range(1, n) if conflict[d] >> d & 1)
    winners = {(0,)}
    record, nodes = 1, 0

    def visit(chosen, pool, forbidden):
        # The right endpoint is fixed first. All other points are increasing.
        nonlocal record, nodes
        nodes += 1
        end = chosen[0]
        if len(chosen) > record:
            record = len(chosen)
            winners.clear()
        if len(chosen) == record:
            row = chosen[1:] + (end,)
            winners.add(min(row, tuple(end-x for x in reversed(row))))
        # The pool may include incompatible points. Its size is an upper bound.
        while pool and len(chosen) + pool.bit_count() >= record:
            first = pool & -pool
            pool ^= first
            p = first.bit_length()-1
            if forbidden >> (end-p) & 1:
                continue
            # Update immediately so differences added together also interact.
            veto = forbidden | conflict[end-p]
            for x in chosen[1:]:
                d = p-x
                if veto >> d & 1:
                    break
                veto |= conflict[d]
            else:
                future = pool
                if len(chosen) == 2:
                    # By reflection the first gap can be at most the last.
                    future &= (1 << (end-p+1))-1
                for x in chosen[1:]:
                    future &= ~(veto << x)
                visit(chosen+(p,), future & ~(veto << p), veto)

    for end in range(n-1, 0, -1):
        if banned >> end & 1:
            continue
        veto = banned | conflict[end]
        pool = sum(1 << i for i in range(1, end)
                   if not ((veto >> i | veto >> (end-i)) & 1))
        visit((end, 0), pool, veto)
    return winners, nodes


def placements(winners, n):
    """Undo the symmetry reductions, including for symmetric winners."""
    return {tuple(x+t for x in orientation)
            for row in winners
            for orientation in (row, tuple(row[-1]-x for x in reversed(row)))
            for t in range(1, n-row[-1]+1)}


def fixed_size(n, k):
    """Second search. No endpoint selection, reflection pruning or bit sets.

    Enumerate in increasing order from 1, using a reversible count of
    active exclusions. Positive gaps of size 1 and 2 conflict with themselves,
    so k points require a span of at least 3(k-1).
    """
    def close(x, y):
        return (x-1)**2 < 2*y*y < (x+1)**2

    exclusions = [[y for y in range(3, n) if close(x,y) or close(y,x)]
                  for x in range(n)]
    count = [0] * n
    answers = set()

    def extend(row):
        left = k-len(row)
        if not left:
            answers.add(row)
            return
        for p in range(row[-1]+3, n-3*(left-1)+1):
            added = []
            for x in row:
                d = p-x
                if count[d]:
                    break
                for y in exclusions[d]:
                    count[y] += 1
                added.append(d)
            else:
                extend(row+(p,))
            for d in added:
                for y in exclusions[d]:
                    count[y] -= 1

    extend((1,))
    return answers


# Direct reading oracle. Pairs (a,b) represent a + b sqrt(2). It does not
# use difference masks, orientation, or forbidden-distance tables.
def compare(left, right):
    a, b = left[0]-right[0], left[1]-right[1]
    if a*b >= 0:
        return (a+b > 0) - (a+b < 0)
    return (1 if a > 0 else -1) * (1 if a*a > 2*b*b else -1)


order = cmp_to_key(compare)


def gaps(row):
    outputs = sorted(product(row, repeat=2), key=order)
    return [(x-u, y-v) for (u,v), (x,y) in zip(outputs, outputs[1:])]


def minimum(row):
    return min(gaps(row), key=order)


def unit_safe(row):
    return all(compare(delta, (1,0)) >= 0 for delta in gaps(row))


def small_cases():
    tested = 0
    for n in range(1, 13):
        best = set()
        for k in range(1, n+1):
            safe = set()
            for row in combinations(range(1, n+1), k):
                tested += 1
                if unit_safe(row):
                    safe.add(row)
            if safe:
                best = safe
        winners, _ = largest(n)
        assert placements(winners, n) == best
        assert fixed_size(n, len(next(iter(best)))) == {r for r in best if r[0] == 1}
    return tested


def progression(n):
    # Translation does not change any gap. Dilation multiplies every gap.
    best = {d:1 for d in (1, 10, 100, 1000)}
    for k in range(2, n+1):
        a, b = minimum(range(k))
        for step in range(1, (n-1)//(k-1)+1):
            for d in best:
                if compare((a*step*d, b*step*d), (1,0)) >= 0:
                    best[d] = k
    return best


def main():
    if not __debug__:
        raise RuntimeError('Run without -O so the checks execute')
    print('Nonempty subsets checked at widths 1 through 12:', small_cases())
    # A four-point failure invisible on every three-point subalphabet.
    bad = (1,4,14,22)
    assert all(unit_safe(row) for row in combinations(bad,3))
    assert not unit_safe(bad)
    assert not unit_safe((1,3))  # One difference collides with itself.

    full = gaps(range(1,101))
    assert len(full) == 9999 and min(full, key=order) == (99,-70)
    assert compare((99,-70), (0,0)) > 0
    # The two extreme messages tie the unit boundary. A strict test loses both.
    adjacent = [(2,0), *full, (2,0)]
    near = [min(a,b,key=order) for a,b in zip(adjacent,adjacent[1:])]
    assert [i for i,d in enumerate(near) if compare(d,(1,0)) >= 0] == [0,9999]
    assert not any(compare(d,(1,0)) > 0 for d in near)
    print('Full alphabet minimum gap 99 - 70 sqrt(2). Unit ties at both extremes.')

    winners, nodes = largest(100)
    actual = placements(winners,100)
    assert len(winners) == 11 and len(actual) == 76
    assert all(len(row) == 10 and unit_safe(row) for row in actual)
    assert {row for row in actual if row[0] == 1} == fixed_size(100,10)
    assert not fixed_size(100,11)  # Any larger alphabet would contain eleven.
    witness = (1,7,12,18,41,47,70,76,87,93)
    assert witness in actual and minimum(witness) == (-40,29)
    print(f'Optimum 10. {nodes} nodes, {len(winners)} classes, {len(actual)} placements.')

    # Any ten-symbol set improving the unit witness must itself be unit-safe.
    margins = Counter(minimum(row) for row in winners)
    strongest = (0,6,17,23,40,53,70,76,87,93)
    assert max(margins,key=order) == (-23,17)
    assert {r for r in winners if minimum(r) == (-23,17)} == {strongest}
    frequencies = Counter(minimum(row) for row in actual)
    assert frequencies == {(-40,29):33, (18,-12):36, (-23,17):7}
    assert min(row[-1] for row in actual) == 93
    print('Minimum gap (a,b) = a + b sqrt(2), classes, placements:')
    for gap in sorted(margins,key=order):
        print(gap, margins[gap], frequencies[gap])
    print('Best ten-symbol example:', tuple(x+1 for x in strongest))

    steps = progression(100)
    assert steps == {1:7, 10:25, 100:99, 1000:100}
    assert minimum(range(1,98,16)) == (48,-32)
    print('Largest progression by denominator of required gap:', steps)


if __name__ == '__main__':
    main()
