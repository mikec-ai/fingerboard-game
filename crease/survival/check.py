"""Independent controls for decisions, rational witnesses and spacing bounds."""
from collections import Counter
from fractions import Fraction as F
from functools import cache
from itertools import combinations, combinations_with_replacement, product

from decide import decide, triple
import oracle
from search import shifted_test


def check_result(base, digits):
    result = decide(base, digits)
    w = oracle.witness(base, digits)
    assert result['universal'] == (w is None), result
    if w:
        oracle.replay(base, digits, *w)
    if len(digits) > 1:
        # Recheck all reported target distances and the shared-parent history.
        first, second, tail = result['root'], result['children'], result['repeat']
        points = triple(base, digits, (first, second), tail)
        assert points == result['points']
        errors = tuple(abs(p - (result['first_target'] + i*result['spacing']))
                       for i,p in enumerate(points))
        assert errors == (result['error'],)*3
        if w:
            assert oracle.replay(base, digits, (first, second), (tail,)) == points
            assert result['witness_ratio'] == 0
        else:
            assert result['witness_ratio'] > 0
            assert result['one_cut'] == shifted_test(base, digits, strict=True)
    return result


def census(limit):
    counts = Counter()
    for m in range(2,limit+1):
        for k in range(1,m+1):
            for d in combinations(range(m),k):
                result = check_result(m, d)
                counts['one cut' if result['one_cut'] else
                       'delayed only' if result['universal'] else 'fails'] += 1
    print('Masks through base', limit, sum(counts.values()), dict(counts))
    return counts


def largest_ratio(rows):
    num, den = 0, 1
    for x,y,z in rows:
        delta = abs(x+z-2*y)
        assert delta > 0
        if (z-x)*den > num*delta:
            num,den = z-x,delta
    return F(num,den)


@cache
def three_cells(m, b, c):
    return largest_ratio(product(range(m+1), range(m*b,m*b+m+1), range(m*c,m*c+m+1)))


@cache
def two_cells(m, allowed, step):
    return largest_ratio(row for i,j in allowed for k in range(m+1)
                         for row in ((i,j,m*step+k), (k,m*step+i,m*step+j)))


def vertex_bound(m,d):
    # Enumerate the vertices of second-level intervals. Within one
    # parent use the same shift for both selected children. Including
    # both ends of a child gives a relaxation, hence an upper bound.
    shared = set()
    for s in range(m):
        ends = {(s+u)%m+bit for u in d for bit in (0,1)}
        shared.update(combinations_with_replacement(sorted(ends),2))
    pairs = tuple(sorted(shared))
    ratio = F(0)
    for a in d:
        cuts = sorted((u-a)%m for u in d)[1:]
        for b,c in combinations(cuts,2):
            ratio = max(ratio,three_cells(m,b,c))
        for b in cuts:
            ratio = max(ratio,two_cells(m,pairs,b))
    return ratio


def controls():
    for bad in [(1,(0,)), (4,()), (3,(1,1)), (4,(1,-1)), (4,(1,4)), (3,(True,))]:
        try:
            decide(*bad)
        except ValueError:
            continue
        raise AssertionError(bad)
    # These extreme choices are separately legal and jointly impossible.
    try:
        triple(4,(0,2),((0,0,2),(0,3,0)),(0,3,0))
    except ValueError:
        pass
    else:
        raise AssertionError('dropped shared parent constraint')
    assert decide(12,(0,2,6))['points'] == (0,F(1,4),F(1,2))
    for m,d,den in [(4,(0,2),14), (5,(0,3),18), (18,(0,3,9),30),
                    (57,(0,2,7,9,26,28,38,40),226)]:
        assert check_result(m,d)['witness_ratio'] == F(1,den)
    seen = 0
    for m in range(4,22):
        for k in range(2,5):
            for rest in combinations(range(1,m),k-1):
                d = (0,*rest)
                if not shifted_test(m,d):
                    continue
                result = decide(m,d)
                assert 2*vertex_bound(m,d)*result['witness_ratio'] == 1
                seen += 1
    print('Spacing controls passed for',seen,'anchored masks')
    assert seen == 333


if __name__ == '__main__':
    if not __debug__:
        raise SystemExit('Assertions required')
    controls()
    counts = census(14)
    assert sum(counts.values()) == 32751 and counts['fails'] == 32295
