#!/usr/bin/env python3
"""Referee's own planner, written from pages 3-6 of note.tex (not from golden.mjs),
compared phase by phase with the program Codex's compiler emits.

Window sites are enumerated through the unimodular change of basis
(x,k) = a(F_i,F_{i+1}) + b(F_{i+1},F_{i+2}), for which  x*phi-k = (-1)^(i+1) phi^-i (a - b/phi);
every inequality is decided exactly on integers of the form u+v*phi.
"""
import sys, subprocess, math, os
from collections import Counter
from lemmas import F, sgn, DPHI
from decimal import Decimal, ROUND_FLOOR
HERE=os.path.dirname(os.path.abspath(__file__))
def floor_phi(b):            # floor(b*phi), exact
    if b>=0: return (b+math.isqrt(5*b*b))//2
    r=(-b+math.isqrt(5*b*b))//2          # floor(-b*phi)
    return -r-1 if b else 0
def window(l,r,i,lo,hi):
    """yield (x,s): integers l<=x<=r with lo <= |[x]| phi^i <= hi ; s=+1 iff a-b/phi>0"""
    if l>r: return
    fi,fj=F[i],F[i+1]
    # x = b*c + tau*F_i with c = F_i/phi + F_{i+1} = phi*F_i + F_{i-1} and |tau|<=hi.
    # 60-digit decimals only choose the range of b (with a margin of 2); membership is exact below.
    c=DPHI*fi+F[i-1]
    blo=int((Decimal(l-hi*fi)/c).to_integral_value(rounding=ROUND_FLOOR))-2
    bhi=int((Decimal(r+hi*fi)/c).to_integral_value(rounding=ROUND_FLOOR))+3
    for b in range(blo,bhi+1):
        base=floor_phi(b)-b                # floor(b/phi)
        for a in range(base-hi-1,base+hi+3):
            x=a*fi+b*fj
            if x<l or x>r: continue
            # t = a - b/phi = (a+b) - b*phi
            u,v=a+b,-b
            s=sgn(u,v)
            if s==0:
                if lo==0: yield (x,0)
                continue
            if sgn(s*u-lo,s*v)>=0 and sgn(s*u-hi,s*v)<=0: yield (x,s)
def plan(n):
    """list of (stage, hinges tuple, senses string); also stats"""
    out=[]; stats=[]
    i=10
    while True:
        g,d=F[i+1],F[i-8]; b=g+2*d
        m=None; D=0; adv=[]
        mm=i; DD=0
        while True:
            DD2=DD+2*F[mm]+F[mm+1]
            if 2*(DD2+b)+1<=n: m=mm; DD=DD2; mm+=2
            else: break
        D=DD
        if m is None:
            if 2*56*F[i]>=F[i+1]*1 and i-1<10:      # 56 phi^-9 > 1/2 : W_9 is everything
                xs=range(1,n+1)
            else:
                xs=sorted({x for x,_ in window(1,n,i-1,0,56)})
            for x in xs: out.append((i,(x,),'M'))
            stats.append((i,None,0,len(xs)))
            return out,stats
        offs=[0]
        for j in range(m,i-1,-2): offs+=[offs[-1]+2*F[j],offs[-1]+2*F[j]+F[j+1]]
        assert offs[-1]==D
        refs=[]; A=1+D+b
        while A<n-D-b: refs.append(A); A+=2*D
        refs.append(n-D-b)
        Hs={}
        for A in refs:
            for H,s in window(A-g-d,A+g+d,i,4,49): Hs[H]=s
        for H,s in Hs.items():
            sense='M' if s>0 else 'V'
            for cut in (len(offs)-1,len(offs)):
                hs=[H+o for o in offs[:cut]]; hs.append(hs[-1]+d)
                out.append((i,tuple(hs),'M'*(len(hs)-1)+sense))
        if i-1<10: edge=list(range(1,b+1))+list(range(n-b+1,n+1))
        else: edge=sorted({x for x,_ in window(1,b,i-1,0,56)}|{x for x,_ in window(n-b+1,n,i-1,0,56)})
        for x in edge: out.append((i,(x,),'M'))
        stats.append((i,m,len(Hs),len(edge),len(refs)))
        i+=1
def codex(n):
    p=subprocess.run(['node',os.path.join(HERE,'dump.mjs'),str(n),'M'],capture_output=True,text=True,check=True)
    res=[]; stage=10; Fidx={F[k]:k for k in range(2,80)}
    for line in p.stdout.splitlines():
        hs,ss=line.split(' ')
        hs=tuple(map(int,hs.split(',')))
        if len(hs)>1:
            st=Fidx[hs[-1]-hs[-2]]+8
            assert st>=stage,'stages out of order'
            stage=st
        res.append((stage,hs,ss))
    return res
def compare(n,verbose=True):
    mine,stats=plan(n)
    # merge the base singles into the last carrier stage tag, as explained in the report
    last=max([s for s,h,_ in mine if len(h)>1],default=10)
    mine=[(min(s,last) if len(h)==1 else s,h,ss) for s,h,ss in mine]
    theirs=codex(n)
    a,b=Counter(mine),Counter(theirs)
    turns=sum(len(h) for _,h,_ in theirs)
    same=(a==b)
    dup=sum(v-1 for v in b.values() if v>1)
    if verbose:
        centers=sum(s[2] for s in stats); stages=sum(1 for s in stats if s[1] is not None)
        print(f'n={n}: {"IDENTICAL" if same else "DIFFERENT"} phase multisets; turns={turns} phases={len(theirs)} centers={centers} stages={stages} repeated-phases={dup}',flush=True)
        if not same:
            print('   only mine:',list((a-b).items())[:3]); print('   only Codex:',list((b-a).items())[:3])
    return same,turns,stats
if __name__=='__main__':
    ns=[eval(s) for s in sys.argv[1].split(',')]
    bad=0
    for n in ns:
        same,_,_=compare(n); bad+=not same
    print(f'{len(ns)-bad} of {len(ns)} lengths identical'); sys.exit(1 if bad else 0)
