# Independent referee test for Theorem "convex" (own design).
# Reals are rational approximations accurate to 1e-200 (sqrt2 via isqrt, pi via Machin); all later arithmetic exact.
import itertools, random, sys, math
from fractions import Fraction as Fr
from collections import Counter
from math import isqrt, floor, ceil
import numpy as np
PREC=10**200
s2=Fr(isqrt(2*PREC*PREC),PREC)
def atan_inv(x,terms=400):
    s=Fr(0); 
    for k in range(terms): s+=Fr((-1)**k,(2*k+1)*x**(2*k+1))
    return s
pi=4*(4*atan_inv(5)-atan_inv(239)); pi=Fr(floor(pi*PREC),PREC)

class Space:
    def __init__(s, basisvals): s.bv=[Fr(x) for x in basisvals]
    def val(s,c): return sum(x*b for x,b in zip(c,s.bv))
def sub(a,b): return tuple(x-y for x,y in zip(a,b))
def q2mul(p,q): return lambda c:(p*c[0]+2*q*c[1], q*c[0]+p*c[1])
def polymul(c0,c1):
    def f(c):
        assert c[2]==0
        return (c0*c[0], c0*c[1]+c1*c[0], c1*c[1])
    return f
def fval(eq, tup):
    r=tup[0]
    for mlt,x in zip(eq,tup[1:]): r=sub(r,mlt(x))
    return r

def run(name, sp, eqs, tvals, A, n, sphere=True, Tfac=1, Mmode='proof', seed=1, verbose=True):
    rng=random.Random(seed)
    zero=tuple(Fr(0) for _ in A[0])
    D=set()
    for a in A:
        for c in A: D.add(sub(a,c))
    for eq in eqs:
        for tup in itertools.product(A,repeat=len(eq)+1): D.add(fval(eq,tup))
    D=sorted(D); b=len(D)
    Dv=[sp.val(u) for u in D]
    delta=min(abs(x) for u,x in zip(D,Dv) if u!=zero)
    altsol=[(eqi,tup) for eqi,eq in enumerate(eqs) for tup in itertools.product(range(len(A)),repeat=len(eq)+1)
            if len(set(tup))>1 and fval(eq,[A[i] for i in tup])==zero]
    words=list(itertools.product(range(len(A)),repeat=n))
    Av=[sp.val(a) for a in A]
    if sphere:
        key=lambda w:tuple(sorted(Counter(w).items()))
        cl=Counter(key(w) for w in words)
        best=max(cl,key=lambda k:(cl[k],k))
        W=[w for w in words if key(w)==best]
        assert len({sum(Av[i]**2 for i in w) for w in W})==1
    else: W=words
    thr=delta/(4*Fr(b)**n)
    Df=np.array([float(x) for x in Dv]); zi=D.index(zero)
    literal = b**n<=6e7
    while True:
        Pq=[Fr(rng.getrandbits(40),2**40) for _ in range(n)]
        if not literal: mn=float('nan'); break
        acc=np.zeros(1)
        for j in range(n): acc=(acc[:,None]+float(Pq[j])*Df[None,:]).ravel()
        aa=np.abs(acc); aa[sum(zi*b**(n-1-j) for j in range(n))]=np.inf
        mn=float(aa.min())
        if mn>float(thr)*1.001: break
    T=32*Fr(b)**n/delta*Fr(Tfac)
    pw=[sum(Pq[j]*Av[w[j]] for j in range(n)) for w in W]
    mnp=min(pw)
    dig=[floor(T*(x-mnp)) for x in pw]
    Dg=sorted(set(dig)); ndist=len(Dg)
    alpha=min(min(tv) for tv in tvals)
    H=max(dig)+1
    if Mmode=='proof': M=ceil(2*H/alpha)+2
    elif Mmode=='H': M=H
    else: M=Mmode(H)
    worst=None; viol=0; worst_un=None; ntest=0; ex=None
    for eq,tv in zip(eqs,tvals):
        v=len(tv)
        for k in range(len(Dg)+1):
            lab=[d-(M if i>=k else 0) for i,d in enumerate(Dg)]
            for tup in itertools.product(range(len(Dg)),repeat=v+1):
                if len(set(tup))==1: continue
                f=lab[tup[0]]-sum(t*lab[i] for t,i in zip(tv,tup[1:]))
                af=abs(f); ntest+=1
                if worst is None or af<worst: worst=af
                if k in(0,len(Dg)) and (worst_un is None or af<worst_un): worst_un=af
                if af<=1:
                    viol+=1
                    if ex is None: ex=(k,[Dg[i] for i in tup])
    res=dict(name=name,nA=len(A),b=b,delta=float(delta),alt_solutions_in_alphabet=len(altsol),n=n,W=len(W),
             literal_all_tests=literal,minPu=mn,thr=float(thr),T=float(T),distinct_digits=ndist,H=H,M=M,
             ratio=math.log(ndist)/math.log(M),tuples_tested=ntest,min_abs_f_labels=float(worst),
             min_unwrapped=float(worst_un),violations=viol,example=ex)
    if verbose: print(res); sys.stdout.flush()
    return res, Dg, M

spQ=Space([1,s2])
def Aq(m): return [(Fr(i),Fr(j)) for i in range(m) for j in range(m)]
t=s2-1
eq_t=[q2mul(Fr(-1),Fr(1)), q2mul(Fr(2),Fr(-1))]
eq_h=[q2mul(Fr(1,2),Fr(0)), q2mul(Fr(1,2),Fr(0))]
eq_3=[q2mul(Fr(-1),Fr(1)), q2mul(Fr(1),Fr(-1,2)), q2mul(Fr(1),Fr(-1,2))]
tv_t=[t,2-s2]; tv_h=[Fr(1,2)]*2; tv_3=[t,1-s2/2,1-s2/2]
tp=pi/4
spP=Space([1,tp,tp**2])
eq_p=[polymul(Fr(0),Fr(1)), polymul(Fr(1),Fr(-1))]
def Ap(m): return [(Fr(i),Fr(j),Fr(0)) for i in range(m) for j in range(m)]

if __name__=="__main__":
    which=sys.argv[1]
    if which=='main':
        run("t=sqrt2-1, m=2,n=3",spQ,[eq_t],[tv_t],Aq(2),3)
        run("t=sqrt2-1, m=2,n=4",spQ,[eq_t],[tv_t],Aq(2),4)
        run("list {1/2, sqrt2-1}, m=2,n=3",spQ,[eq_h,eq_t],[tv_h,tv_t],Aq(2),3)
        run("list {1/2, sqrt2-1}, m=2,n=4",spQ,[eq_h,eq_t],[tv_h,tv_t],Aq(2),4)
        run("arity3, m=2,n=3",spQ,[eq_3],[tv_3],Aq(2),3)
        run("t=pi/4 k=1, m=2,n=3",spP,[eq_p],[[tp,1-tp]],Ap(2),3)
        run("t=pi/4, m=2,n=4",spP,[eq_p],[[tp,1-tp]],Ap(2),4)
        run("t=sqrt2-1, m=3,n=3",spQ,[eq_t],[tv_t],Aq(3),3)
    if which=='neg':
        run("NEG no sphere (W=A^n), n=2",spQ,[eq_t],[tv_t],Aq(2),2,sphere=False)
        run("NEG no sphere (W=A^n), n=3",spQ,[eq_t],[tv_t],Aq(2),3,sphere=False)
        for tf in [Fr(1,10**k) for k in (3,4,5,6,7)]:
            run(f"NEG T scaled by {float(tf)}, n=4",spQ,[eq_t],[tv_t],Aq(2),4,Tfac=tf)
        run("NEG M=H, n=4",spQ,[eq_t],[tv_t],Aq(2),4,Mmode='H')
        for c in [Fr(11,10),Fr(3,2),2,3]:
            run(f"NEG M~{float(c)}H, n=4",spQ,[eq_t],[tv_t],Aq(2),4,Mmode=lambda H,c=c:int(c*H)+1)
