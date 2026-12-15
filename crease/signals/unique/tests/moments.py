"""Exact controls for product sampling and the weighted singleton count."""
from collections import Counter
from fractions import Fraction
from itertools import combinations, product
from math import comb, perm
from functools import lru_cache

@lru_cache(None)
def partitions(n, r, q):
    """Partitions into r blocks with q singletons, by the block containing 0."""
    if not n:
        return int(r == q == 0)
    if not 0 <= q <= r <= n or r == 0:
        return 0
    return sum(comb(n-1, b-1) * partitions(n-b, r-1, q-int(b == 1))
               for b in range(1, n+1))

def check(base, m):
    L = base**2
    counts = Counter()
    for r in range(1, min(L, 2*m)+1):
        for q in range(r+1):
            counts[q] += perm(L,r) * partitions(2*m,r,q)
    assert sum(counts.values()) == L**(2*m)
    if L**(2*m) <= 500000:
        raw = Counter(tuple(Counter(row).values()).count(1)
                      for row in product(range(L), repeat=2*m))
        assert raw == counts
    weighted = sum(Fraction(z,base**q) for q,z in counts.items()) / L**(2*m)
    assert weighted <= Fraction(8*m,L)**m
    return weighted

def expectation(rows):
    return sum(Fraction((x+y)*(z+w),4)**2 for x,y,z,w in rows)/len(rows)

def run():
    signs = [-1,1]
    full = list(product(signs, repeat=4))
    linked = [(x,y,z,x*y*z) for x,y,z in product(signs, repeat=3)]
    for i,j in combinations(range(4),2):
        assert Counter((u[i],u[j]) for u in linked) == Counter(
            {k:2 for k in product(signs,repeat=2)})
    assert expectation(full) == Fraction(1,4)
    assert expectation(linked) == Fraction(1,2)
    print('m=1, four distinct words. Independent signs give 1/4. Pairwise independence gives 1/2.')
    for m in range(1,13):
        for base in [1,2,3,4,5,10,32,100]:
            check(base,m)
    assert check(5,2) == Fraction(152569,9765625)
    print('96 exact weighted moments through m=12 and L=10000. At L=25, m=2:',check(5,2))

if __name__ == '__main__':
    run()
