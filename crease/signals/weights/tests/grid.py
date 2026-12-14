"""Finite projection checks independent of Lean. Python 3.10+, standard library."""
from itertools import permutations, product
from math import isqrt


# a+b sqrt(2)+c sqrt(3). The fixtures never require sqrt(6).
class R(tuple):
    def __new__(cls, a=0,b=0,c=0):
        return super().__new__(cls,(a,b,c))

    def __add__(self,y):
        a,b,c=self
        d,e,f=y
        return R(a+d,b+e,c+f)

    def __neg__(self):
        a,b,c=self
        return R(-a,-b,-c)

    def __sub__(self,y):
        return self+(-y)

    def __rmul__(self,k):
        a,b,c=self
        return R(k*a,k*b,k*c)

    def __mul__(self,y):
        a,b,c=self
        d,e,f=y
        assert b*f+c*e==0
        return R(a*d+2*b*e+3*c*f,a*e+d*b,a*f+d*c)

    def __lt__(self,y):
        a,b,c=self-y
        if c<0:
            return not negative(-a,-b,-c)
        return negative(a,b,c)

    def __gt__(self,y):
        return y<self

    def __le__(self,y):
        return not y<self

    def __ge__(self,y):
        return not self<y

    def __abs__(self):
        return -self if self<ZERO else self


def qneg(a,b):
    """Compare a+b*sqrt(2) to zero by signs and integer squares."""
    return a<0 and a*a>2*b*b if b>=0 else a<=0 or a*a<2*b*b


def negative(a,b,c):
    # c nonnegative. A+c*sqrt(3)<0 iff A<0 and A^2>3c^2.
    return qneg(a,b) and qneg(3*c*c-a*a-2*b*b,-2*a*b)


ZERO,ONE=R(),R(1)
T=R(-1,1)
U=R(-1,0,1)
V=ONE-2*T


def residual(z,row,t):
    return z-sum((x*w for x,w in zip(row,t)),ZERO)


def alphabet(A,forms):
    B={x-y for x,y in product(A,repeat=2)}
    for t in forms:
        assert sum(t,ZERO)==ONE and ZERO<min(t)
        B.update(residual(z,row,t)
                 for z,*row in product(A,repeat=1+len(t)))
    return B


def first(limit,ok):
    """First true index for a monotone predicate. Return limit on failure."""
    lo,hi=0,limit
    while lo<hi:
        mid=(lo+hi)//2
        if ok(mid):
            hi=mid
        else:
            lo=mid+1
    return lo


def greedy(B,n,gap):
    # For every prefix sum and nonzero final entry, mark the single
    # possible failure on this fiber. Opposite signs have the same test.
    assert B=={-x for x in B}
    p=[]
    sums={ZERO}
    for k in range(1,n+1):
        limit=len(B)**k
        bad=set()
        for x in B:
            if x<=ZERO:
                continue
            for y in sums:
                if y>ZERO:
                    continue
                j=first(limit,lambda z: 4*(y+z*x)>=-gap)
                if j<limit and 4*(y+j*x)<=gap:
                    bad.add(j)
        choice=next(j for j in range(limit) if j not in bad)
        p.append(choice)
        if k<n:
            sums={z+choice*x for z in sums for x in B}
    return p


def project(p,word):
    return sum((j*x for j,x in zip(p,word)),ZERO)


def floor(x):
    a,b,c=x
    # Integer square roots bracket the value, regardless of sign.
    low=a+(isqrt(2*b*b) if b>=0 else -isqrt(2*b*b)-1)
    low+=isqrt(3*c*c) if c>=0 else -isqrt(3*c*c)-1
    while R(low+1)<=x:
        low+=1
    assert R(low)<=x<R(low+1)
    return low


def check_digits(digits,M,forms):
    # Use every cyclic cut, testing the two extreme errors over the
    # closed product box. Strictly positive weights make these sharp.
    checks=0
    for j in [0]+[M-d for d in digits if d]:
        shifted=[(d+j)%M for d in digits]
        for t in forms:
            for z,*row in product(shifted,repeat=len(t)+1):
                if all(y==z for y in row):
                    continue
                left=R(z)-sum(((y+1)*u for y,u in zip(row,t)),ZERO)
                right=R(z+1)-sum((y*u for y,u in zip(row,t)),ZERO)
                assert right<ZERO or left>ZERO,(M,j,z,row,t)
                checks+=1
    return checks


def fixture(A,seed,forms):
    words=set(permutations(seed))
    n=len(seed)
    B=alphabet(A,forms)
    gap=min(abs(x) for x in B if x!=ZERO)
    p=greedy(B,n,gap)
    # Bypass the construction. Directly test every nonzero residual
    # vector, including those no actual word tuple ever uses.
    minimum=min(abs(project(p,u)) for u in product(B,repeat=n)
                if any(x!=ZERO for x in u))
    assert 4*minimum>gap
    assert all(0<=j<len(B)**k for k,j in enumerate(p,1))
    assert sum(p)<2*len(B)**n
    values=[project(p,w) for w in words]
    origin=min(values)
    # Ceil(32/gap), then round down only after subtracting the origin.
    T=first(10**6,lambda j: j*gap>=R(32))
    assert (T-1)*gap<R(32)<=T*gap
    digits=sorted(floor(T*(v-origin)) for v in values)
    assert len(set(digits))==len(words)
    H=digits[-1]+1
    alpha=min(min(t) for t in forms)
    M=first(10**18,lambda j: j*alpha>=R(2*H))+2
    assert (M-3)*alpha<R(2*H)<=(M-2)*alpha
    checks=check_digits(digits,M,forms)
    print(f'b={len(B)} n={n} vectors={len(B)**n-1} p={p} gap={gap} min={minimum}')
    print(f'T={T} M={M} digits={digits} boxes={checks}')
    return p,M,digits,checks


def finite_count():
    # Alphabet {0,1}, midpoint weights, residuals expressed in half units.
    # Direct census for the full coefficient grid, no greedy restriction.
    B=range(-2,3)
    vectors=set(product(B,repeat=2))-{(0,0)}
    grid=range(25)
    rejected=set()
    losses=0
    for x,y in vectors:
        forbidden={(j,k) for j,k in product(grid,repeat=2) if 4*abs(x*j+y*k)<=1}
        assert len(forbidden)<=25
        assert len({k if x else j for j,k in forbidden})==len(forbidden)
        losses+=len(forbidden)
        rejected.update(forbidden)
    assert len(rejected)<=losses<625
    assert (losses,len(rejected))==(360,97)
    print(f'grid=25x25 vectors={len(vectors)} excluded with repetition={losses} distinct={len(rejected)}')
    # Shrinking to 3 choices destroys separation: (k,-j) is orthogonal.
    assert set(product(range(3),repeat=2))<=rejected
    # Closed half-gap can count two choices. With weights 2/5 and 3/5
    # the residuals in fifths are 0, ±2, ±3, ±5. Gap=2.
    assert [j for j in range(49) if 2*abs(3-2*j)<=2]==[1,2]
    # Omitting individual zero coordinates misses a bad vector.
    assert all(0*x+9*y!=0 for x,y in vectors if x and y)
    assert (1,0) in vectors and 0*1+9*0==0


def main():
    finite_count()
    forms=((T,ONE-T),(U,ONE-U),(T,U-T,ONE-U))
    result=fixture((ZERO,ONE),(ZERO,ZERO,ONE,ONE),forms)
    assert result==([1,4,18,84],86892,[0,1680,2040,9600,9960,11640],10260)
    # Keep all six first-fixture digits, shrink the padding, and
    # construct a forbidden wrap for the irrational pair T,1-T.
    digits=result[2]
    shift=isqrt(1680**2//2)
    small=digits[-1]+shift
    row=sorted((d+shift)%small for d in digits)
    z,x,y=shift,shift+1680,0
    assert {z,x,y}<=set(row)
    assert abs(R(z)-x*T)<ONE and abs(2*z-x)>2
    print(f'unpadded M={small}, shift={shift}, closed hit at {y},{z},{x}')
    # Projection without equal norms cannot repair an existing
    # vector solution. Here even the irrational T is an alphabet symbol.
    assert residual(T,(ONE,ZERO),forms[0])==ZERO
    # An ignored input can vary, defeating all-constant avoidance.
    assert residual(ONE,(ONE,ZERO),(ONE,ZERO))==ZERO
    # A mixed-sign sum can vanish on four distinct equal-type words.
    a,b,c,d=((1,1,0,0),(0,0,1,1),(1,0,1,0),(0,1,0,1))
    assert all(i+j==k+l for i,j,k,l in zip(a,b,c,d))
    result=fixture((ZERO,ONE,T,ONE+T),(ZERO,ONE,T),((T,ONE-T),(V,ONE-V),(T,T,V)))
    assert result==([1,11,171],893745,[0,2641,29889,34399,74801,76670],10260)


if __name__=='__main__':
    main()
