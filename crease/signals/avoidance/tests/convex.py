"""Exact stress test of two simultaneous convex equations. Python 3.10+."""
from itertools import product, permutations
from math import isqrt



# (a,b) stands for a+b*sqrt(2). Use twice the residual in each equation.
def sign(a,b):
    if not b:
        return (a > 0) - (a < 0)
    if b < 0:
        return -sign(-a, -b)
    return 1 if a+isqrt(2*b*b) >= 0 else -1


def mag(x):
    a,b=x
    return x if sign(a,b) >= 0 else (-a,-b)


def gap(x,y):
    return x[0]-y[0], x[1]-y[1]


def less(x,y):
    return sign(*gap(x,y)) < 0


def mul(k,x):
    return k*x[0],k*x[1]


def residual(z,x,y,irr):
    # 2(z-y) - 2t(x-y), t either sqrt(2)-1 or 1/2.
    a,b = gap(x,y)
    return gap(mul(2,gap(z,y)), (-2*a+4*b,2*a-2*b) if irr else (a,b))


def project(word,w):
    return tuple(sum(k*x for k,x in zip(w,coords)) for coords in zip(*word))


def minimum(values):
    it=iter(values)
    best=next(it)
    for v in it:
        if less(v,best):
            best=v
    return best


def valid(row):
    for z,x,y in product(row,repeat=3):
        if z==x==y:
            continue
        # Closed child hits are feasible iff |z-tx-(1-t)y| <= 1.
        if abs(2*z-x-y)<=2:
            return False
        if not less((1,0),mag((z+x-2*y,y-x))):
            return False
    return True


def main():
    A=((0,0),(1,0),(-1,1),(0,1))
    forms=(False,True)
    B={residual(z,x,y,i) for z,x,y,i in product(A,A,A,forms)}
    words=list(permutations(A[:3]))
    zero=((0,0),)*3
    N=len(B)**3
    d=minimum(mag(b) for b in B if b!=(0,0))  # twice delta
    for z,x,y in product(words,repeat=3):
        for irr in forms:
            res=tuple(residual(*args,irr) for args in zip(z,x,y))
            assert all(b in B for b in res)
            assert (res==zero)==(z==x==y)
    # Choose an explicit grid projection. Verify all residual words
    # instead of assuming the continuous probability proof on this grid.
    w=[9872,1101,9525]
    lower=minimum(mag(project(word,w)) for word in product(B,repeat=3) if word!=zero)
    assert less(mul(10007,d),mul(4*N,lower))
    # Increase the multiplier only until every projected nonzero
    # residual has absolute value > 4, before floor and endpoint error.
    scale=1
    while not less((8,0),mul(scale,lower)):
        scale*=2
    digits=[]
    for word in words:
        a,b=mul(scale,project(word,w))
        assert b>=0
        digits.append(a+isqrt(2*b*b))
    origin = min(digits)
    digits = sorted(x - origin for x in digits)
    assert len(set(digits))==len(words)
    # Use the least integer > (max digit+1)/(sqrt(2)-1).
    h=digits[-1]+1
    M=h+isqrt(2*h*h)+1
    cuts=[0]+[M-x for x in digits if x]
    for shift in cuts:
        assert valid([(x+shift)%M for x in digits])
    print(f'|B|={len(B)}, residual vectors={N-1}, weights={w}/10007')
    print(f'factor={scale}, digits={digits}, M={M}, translation classes={len(cuts)}')
    assert (len(B), M, digits) == (41,1355207,[0,9199,315819,338027,548335,561344])
    # Remove padding. Force an exact AP among three rotated digits.
    a,b,c=digits[0],digits[1],digits[-1]
    small=c-a+b-a
    assert small>c
    shifted=sorted((x+small-c)%small for x in (a,b,c))
    assert shifted[0]+shifted[2]==2*shifted[1]
    assert not valid(shifted)
    print(f'padding removed, M={small}, shift={small-c}, exact AP={shifted}')


    # For the irrational equation, make the middle child start
    # slightly before t times the largest. Closed windows absorb this.
    shift=isqrt((b*b)//2)
    small=c+shift
    row=sorted((x+shift)%small for x in (a,b,c))
    z,x,y=row[1],row[2],row[0]
    assert abs(2*z-x-y)>2 and not valid(row)
    assert less(mag((z+x-2*y,y-x)), (1,0))
    print(f'padding removed, M={small}, shift={shift}, irrational hit={row}')


if __name__=='__main__':
    main()
