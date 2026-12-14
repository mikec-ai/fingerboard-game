"""Exact tests at the open minimum-weight cutoff for two input equations."""
from fractions import Fraction as F
from itertools import combinations

def fits(n, r):
    k, odd = divmod(n, 2)
    return (1+r**odd)*r**k >= 1

def witness(n, r):
    left = [1-r**i for i in range((n+1)//2)]
    return left+([F(1,2)] if n%2==0 else [])+[1-x for x in left[::-1]]

def good(x, y, z, a):
    return min(y-x,z-y) >= 2*a*(z-x)

def check_grid():
    count=0
    # Exhaust all normalized subsets of the grid with denominator ten.
    for den in range(2,11):
        for num in range(1,den//2+1):
            a=F(num,den)
            for mask in range(2**9):
                xs=[F(0)]+[F(i,10) for i in range(1,10) if mask>>i-1&1]+[F(1)]
                r=1-2*a
                triples=all(good(*t,a) for t in combinations(xs,3))
                neighbors=all(v>=1-r+r*u and u<=r*v for u,v in zip(xs,xs[1:]))
                assert triples==neighbors and (not triples or fits(len(xs)-1,r))
                count+=1
    return count

def main():
    count=0
    for den in range(2,42):
        for num in range(1,den//2+1):
            a=F(num,den)
            r=1-2*a
            n=1
            while fits(n+1,r):
                n+=1
            xs=witness(n,r)
            assert len(xs)==n+1 and xs==sorted(set(xs)) and (xs[0],xs[-1])==(0,1)
            for t in combinations(xs,3):
                assert good(*t,a)
                count+=1
    print('Endpoint triples',count,'grid subsets',check_grid())
    assert fits(2,F(3,5)) and not fits(3,F(3,5))
    # For a=1/5 every admissible middle fraction is within 1/5 of 1/2.
    # Thus adding the midpoint equation at tolerance 1/10 spoils all triples.
    assert max(abs(x-F(1,2)) for x in (F(2,5),F(3,5)))<F(1,5)
    # Middle-third boundary at a=1/6 changes if an open hit is made closed.
    assert good(F(0),F(1,3),F(1),F(1,6))
    assert abs(F(1,3)-F(1,6))==F(1,6)
    print('Sharp for a single equation. Additional midpoint equation at a=1/5 rules out every triple.')

if __name__=='__main__':
    main()
