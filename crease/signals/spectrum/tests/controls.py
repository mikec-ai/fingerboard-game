"""Independent finite counts for the sharpness example, shift bound and decoder."""
from collections import Counter, defaultdict
from fractions import Fraction
from itertools import product
from math import comb


def sidon_lift(depth, m):
    # Tree indicators, level order. Prefix sums in base three have no carries.
    n = 2**depth
    nodes = [(level,j) for level in range(1,depth+1) for j in range(2**level)]
    den = 3**len(nodes)
    words = [sum(3**i for i,(k,j) in enumerate(nodes) if x >> (depth-k) == j)
             for x in range(n)]
    assert len({u+v for u in words for v in words}) == comb(n+1,2)
    bins = defaultdict(set)
    for u,v in product(words,repeat=2):
        if u >= v:
            continue   # finite version of orienting by two distinct tags
        for a,b in product(range(m),repeat=2):
            x,y = a*den+u,b*den+v
            bins[(x+y)%(den*m)].add((x,y))
    assert len(bins) == comb(n,2)*m
    assert set(map(len,bins.values())) == {m}
    for length in range(m+1):
        # All lifts are equiprobable. Even a best possible list has this error.
        error = Fraction(sum(max(0,len(v)-length) for v in bins.values()),comb(n,2)*m*m)
        assert m == length + m*error
    return len(bins)


def weighted():
    # Independent distinct tags identify the ordering. For each cyclic sum,
    # sort the actual pair probabilities to give the decoder its best list.
    cases = 0
    for w in product(range(4),repeat=5):
        mass = sum(w)
        if not mass:
            continue
        scores = [sorted((w[i]*w[(z-i)%5] for i in range(5)),reverse=True)
                  for z in range(5)]
        overlaps = sorted((sum(min(w[i],w[(i+h)%5]) for i in range(5))
                           for h in range(5)),reverse=True)
        for length in range(1,6):
            misses = mass**2 - sum(sum(row[:length]) for row in scores)
            for k in range(1,6):
                assert sum(a*a for a in overlaps[:k]) <= length*mass**2 + k*misses
                cases += 1
    return cases


def toy_grid():
    # Independent enumeration. At this small scale only the local margin is
    # tested, with no claim that the asymptotic Level hypotheses hold.
    q,p,r,b = 401,401,421,64
    options = [set() for _ in range(4)]
    for x,y in product(range(-b,q+b+1),repeat=2):
        raw = p*x + r*y
        for i,t in enumerate(range(-1,3)):
            a,z = divmod(raw+t,q*q)
            if a in (0,1):
                options[i].add((a,z))
    assert len({z for _,z in set.intersection(*options)}) == q*q
    return q*q


def base_four():
    a = [sum(x*4**i for i,x in enumerate(s)) for s in product(range(2),repeat=8)]
    counts = [len({x+c*y for x in a for y in a}) for c in (1,2)]
    assert counts == [3**8,4**8]
    return counts


if __name__ == '__main__':
    if not __debug__: raise RuntimeError("Run with assertions enabled")
    print('Lifted bins, all list lengths',sum(sidon_lift(4,m) for m in range(2,10)))
    print('Weighted overlap inequalities',weighted())
    print('Common outgoing bit, residues',toy_grid())
    print('Same vs complementary base-four alphabets',base_four())
