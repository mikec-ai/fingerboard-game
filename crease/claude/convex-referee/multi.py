# End-to-end multi-level test: random independent cyclic shifts per parent, closed cells, exact integer test for t=sqrt2-1.
# A box prod [l_i,l_i+1] (units M^-L) contains a zero of f iff |f(l)|<=1;  f(l)=(l0+l1-2*l2)+sqrt2*(l2-l1).
import random, sys, itertools
from math import isqrt
from ref import *
def build(Dg,M,L,rng):
    cells=[0]
    for _ in range(L):
        new=[]
        for c in cells:
            j=rng.randrange(M)
            new+= [c*M+((d+j)%M) for d in Dg]
        cells=new
    return cells
def absle1(p,q):  # exact |p+q*sqrt2|<=1 for ints
    if q==0: return abs(p)<=1
    r=isqrt(2*q*q); s=1 if q>0 else -1   # q*sqrt2 in s*(r, r+1)
    lo=p+s*r if s>0 else p-r-1; hi=lo+1   # p+q sqrt2 in (lo,hi)
    if hi<=-1 or lo>=1: return False
    if lo>=-1 and hi<=1: return True
    # boundary: compare exactly with +-1 : p+q sqrt2 <=1  &  >=-1
    def le(c): # p+q*sqrt2 <= c  <=> q*sqrt2 <= c-p
        d=c-p
        if q>0: return d>=0 and 2*q*q<=d*d
        else: return d>=0 or 2*q*q>=d*d
    def ge(c):
        d=c-p
        if q>0: return d<=0 or 2*q*q>=d*d
        else: return d<=0 and 2*q*q<=d*d
    return le(1) and ge(-1)
def test(name,n,L,Tfac=1,seed=7,sample=None):
    res,Dg,M=run(name,spQ,[eq_t],[tv_t],Aq(2),n,Tfac=Tfac,verbose=False)
    rng=random.Random(seed); cells=build(Dg,M,L,rng); N=len(cells)
    bad=0; cnt=0; ex=None; best=None
    it = itertools.product(range(N),repeat=3) if sample is None else ((rng.randrange(N),rng.randrange(N),rng.randrange(N)) for _ in range(sample))
    for i,j,k in it:
        if i==j==k: continue
        l0,l1,l2=cells[i],cells[j],cells[k]; cnt+=1
        if absle1(l0+l1-2*l2,l2-l1):
            bad+=1
            if ex is None: ex=(l0,l1,l2)
    print(dict(name=name,digits=len(Dg),M=M,levels=L,cells=N,tuples=cnt,exhaustive=sample is None,boxes_with_solution=bad,example=ex)); sys.stdout.flush()
for seed in (7,8):
    test("3 levels n=3 proof params",3,3,seed=seed)
test("2 levels n=4 proof params (sampled)",4,2,sample=3_000_000)
test("NEG 3 levels n=3, T x 1e-5",3,3,Tfac=Fr(1,10**5))
test("NEG 2 levels n=4, T x 1e-5 (sampled)",4,2,Tfac=Fr(1,10**5),sample=3_000_000)
