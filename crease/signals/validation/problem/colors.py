"""Independent checks for the three-term formula and coloring. No packages."""
from fractions import Fraction as F
from itertools import combinations
from collections import defaultdict
from check import feasible


def palette(e, m):
    q = 2 + (1 + 2*e)/(1 - 2*e)
    weights, span = [], 0
    for j in range(m):
        step = 2**j
        t = ((q-1)*span)//step + 1
        w = step * (t if t % 2 else t+1)
        assert w > (q-1)*span >= w-2*step
        weights.append(w)
        span += w
    return weights


def representatives(weights):
    sums = [0]
    for w in weights:
        sums += [x+w for x in sums]
    return {x % len(sums): x for x in sums}


def color(N, e, m):
    table = representatives(palette(e, m))
    assert len(table) == 2**m
    groups = defaultdict(list)
    for x in range(1, N+1):
        groups[(x - table[x % 2**m])//2**m].append(x)
    return groups


def test():
    comparisons = triples = 0
    for e in (F(1,10), F(3,25), F(1,8), F(1,6), F(1,5), F(2,7), F(1,3)):
        r = (1-2*e)/(1+2*e)
        for x,y,z in combinations(range(16),3):
            u,v = sorted([y-x,z-y])
            for closed in (False, True):
                observed = feasible([0,1,2],[(t,t) for t in (x,y,z)],e,closed)
                assert observed == (u >= r*v if closed else u > r*v)
                comparisons += 1
        # Unequal multiplicities and both end fragments in the interval.
        for n in (31, 463, 1061):
            m = 0
            while (2+1/r)**(m+1) <= n:
                m += 1
            groups = color(n,e,m)
            assert set().union(*map(set, groups.values())) == set(range(1,n+1))
            # A common translation preserves the exact LP, so test gap pairs once.
            gaps = {(y-x,z-x) for row in groups.values() for x,y,z in combinations(row,3)}
            for y,z in gaps:
                assert not feasible([0,1,2],[(0,0),(y,y),(z,z)],e,True)
            triples += len(gaps)
        print('epsilon', e, 'N', n, 'weights', palette(e,m), 'colors', len(groups))
    # A collision in the low bit and a too-close high weight fail differently.
    assert len(representatives([1, 5])) != 4
    assert len(representatives([1, 2])) == 4
    assert feasible([0,1,2],[(i,i) for i in range(3)],F(1,6),True)
    assert feasible([0,1,2],[(i,i) for i in (0,1,3)],F(1,6),True)
    assert not feasible([0,1,2],[(i,i) for i in (0,1,3)],F(1,6),False)
    # Below the threshold the hull split need not be balanced.
    z = [0,2,3,5]
    assert all(not feasible([0,1,2],[(i,i) for i in t],F(1,10)) for t in combinations(z,3))
    print('Checked', comparisons, 'gap tests and',triples,'translated triangle types')
    print('Both altered weight controls and the boundary example passed.')


if __name__ == '__main__':
    test()
