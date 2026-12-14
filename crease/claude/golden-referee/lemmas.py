#!/usr/bin/env python3
"""Direct tests of the lemmas on pages 3-5 of note.tex (referee copy).

Third independent model of one carrier phase: an explicit height array over every
material site in a window around H=0 (height above the current hinge; a left fold
with advance b sends z -> |z-b|).  No piecewise-linear shortcuts.  All rotation
comparisons are exact integer tests of the sign of u+v*phi.
"""
import sys, math
import numpy as np
F=[0,1]
while len(F)<120: F.append(F[-1]+F[-2])
PHI=(1+5**.5)/2

def sgn(u,v):
    """sign of u+v*phi, exact"""
    a=2*u+v; b=v            # (a + b*sqrt5)/2
    if b==0: return (a>0)-(a<0)
    if a==0: return (b>0)-(b<0)
    if a>0 and b>0: return 1
    if a<0 and b<0: return -1
    # opposite signs: compare a^2 with 5 b^2
    big=a*a-5*b*b
    s=(big>0)-(big<0)
    return s if a>0 else -s
def nearest(x):
    """integer k nearest to x*phi, exact"""
    k=(x+math.isqrt(5*x*x))//2 if x>=0 else -((-x+math.isqrt(5*x*x))//2)
    for c in (k-2,k-1,k,k+1,k+2):
        # |x phi - c| < 1/2  <=>  2x phi -2c -1 <0 and 2x phi -2c +1 >0
        if sgn(-2*c-1,2*x)<0 and sgn(-2*c+1,2*x)>0: return c
    raise ArithmeticError(x)
def rot(x):
    """exact representation (u,v) of [x] = x*phi - nearest"""
    return (-nearest(x),x)
def cmp_abs(x,i,P,Q):
    """sign of |[x]| - (P+Q*phi)*phi^-i  exactly; phi^-i = (-1)^(i+1) (phi F_i - F_{i+1})"""
    u,v=rot(x); s=sgn(u,v)
    e=1 if i%2 else -1
    du,dv=-e*F[i+1],e*F[i]                # delta = du+dv*phi > 0
    # (P+Q phi)(du+dv phi) = P du + Q dv + (P dv + Q du + Q dv) phi
    cu,cv=P*du+Q*dv, P*dv+Q*du+Q*dv
    return sgn(s*u-cu,s*v-cv)
from decimal import Decimal, getcontext
getcontext().prec=70
DPHI=(1+Decimal(5).sqrt())/2
def signed_units(x,i):
    """[x]*phi^i to ~50 digits (reporting and prefilter; all assertions use exact integer tests)"""
    if abs(x)<2**22 and i<=24: return (x*PHI-round(x*PHI))*PHI**i   # float error < 1e-4 here
    return float((x*DPHI-nearest(x))*DPHI**i)

def carrier(i,m):
    """explicit height simulation with H=0.  Returns per-turn info."""
    adv=[]
    for j in range(m,i-1,-2): adv+=[(2*F[j],'a',j),(F[j+1],'b',j)]
    D=sum(a for a,_,_ in adv); d=F[i-8]
    L=D+2*F[i+1]+5
    x=np.arange(-L,L+1,dtype=np.int64)
    z=np.abs(x)                                   # after the first left fold at H=0
    tip=np.zeros(len(x),bool); tip[L]=True
    bent=[np.array([0])]; S=0
    snaps={}
    for (b,kind,j) in adv:
        f,g=F[j],F[j+1]
        hs=set(np.unique(z[tip]).tolist())
        allowed={0,f,g,2*g,f+2*g} if kind=='a' else {0,2*f,f,2*f-g,2*g-2*f,2*g-f}
        assert hs<=allowed,(i,m,j,kind,hs-allowed)
        assert b not in hs
        on=(z==b)
        assert not (on&tip).any(),'tip on hinge'
        fresh=x[on]; S+=b
        assert fresh.min()==-S and fresh.max()==S and abs(fresh).max()<L-2
        z=np.abs(z-b); tip|=on; bent.append(fresh)
        snaps[(j,kind)]=None
        if j==i: snaps[kind]=(z.copy(),tip.copy(),fresh.copy(),S)
    out={'D':D,'d':d,'x':x,'L':L,'setup':np.concatenate(bent),'entry_last':None}
    for kind in 'ab':
        zz,tt,fresh,S=snaps[kind]
        pos=zz[tt]; pos=pos[pos>0]
        assert pos.min()>=F[i-2],(i,m,kind,pos.min())
        # final short turn at gap d
        on=(zz==d); assert not (on&tt).any()
        hit=x[on]
        want=np.sort(np.concatenate([fresh-d,fresh+d]))
        assert len(set(want.tolist()))==len(want),'arms collide'
        assert np.array_equal(hit,want),(i,m,kind)
        # orientation: neighbours in world order.  world = hinge + z.
        idx=np.nonzero(on)[0]
        rising=zz[idx+1]>zz[idx-1]
        assert np.array_equal(x[idx][rising],np.sort(fresh+d)) and np.array_equal(x[idx][~rising],np.sort(fresh-d))
        out[kind]=dict(fresh=np.sort(fresh),S=S,maxh=int(zz[tt].max()),heights=sorted(set(zz[tt].tolist())))
    return out

def radius(R,D):
    """max over integer p in [-D,D] of distance to nearest element of sorted R"""
    R=np.sort(R); worst=max(int(R[0])+D,D-int(R[-1]),0)
    if len(R)>1: worst=max(worst,int(np.diff(R).max())//2)
    return worst

def main(maxspan):
    print('== tip heights, final turn, coverage (explicit height arrays, H=0) ==')
    cases=0; one_end_fail=[]; ratios=[]
    for i in range(10,31):
        for m in range(i,i+maxspan+1,2):
            if 3*F[m+2]>40_000_000: break
            c=carrier(i,m); D=c['D']; g=F[i+1]
            RA,RB=c['a']['fresh'],c['b']['fresh']
            both=radius(np.concatenate([RA,RB]),D); ra=radius(RA,D); rb=radius(RB,D)
            assert both<=g,(i,m,both,g)
            ratios.append(both/g)
            if rb>g: one_end_fail.append((i,m,rb,g))
            cases+=1
            if (i,m) in ((10,10),(10,16),(12,18),(10,30)):
                print(f'  i={i} m={m} D={D} g={g}: radius both={both} lastTurnOnly={rb} firstOfPairOnly={ra} |R_A|={len(RA)} |R_B|={len(RB)} setup={len(c["setup"])}')
    print(f'  {cases} pairs (i,m) with 10<=i<=30: five-height invariant, no tip on any hinge, positive tips >= F(i-2),')
    print(f'  short turn hits exactly r+-d with right arm rising, arms disjoint, extremes +-D: all hold')
    print(f'  coverage radius with both endings <= g in all {cases}; max radius/g = {max(ratios):.4f}, min = {min(ratios):.4f}')
    print(f'  last-turn-only radius exceeds g in {len(one_end_fail)} of {cases} cases; first few: {one_end_fail[:6]}')

    print('== rotation bounds (exact integer arithmetic) ==')
    worst_setup=0; worst_pairs=0; nH=0; npairs=0
    for i in range(10,23):
        e=1 if i%2 else -1                       # sign of [F_i]
        for m in range(i,i+maxspan+1,2):
            if 3*F[m+2]>3_000_000: break
            c=carrier(i,m); d=c['d']
            S=sorted(set(c['setup'].tolist()))
            # (1) every setup offset: ||r|| <= phi^3 delta, phi^3 = 1+2phi
            for r in S:
                assert cmp_abs(r,i,1,2)<=0,(i,m,r)
            fl=[signed_units(r,i) for r in S]
            worst_setup=max(worst_setup,max(abs(t) for t in fl))
            npairs+=len(S)
            # extremes of signed [r] over setup and over each fresh set, found exactly
            def ext(lst):
                lo=hi=lst[0]
                for r in lst[1:]:
                    u,v=rot(r); a,b=rot(lo); 
                    if sgn(u-a,v-b)<0: lo=r
                    a,b=rot(hi)
                    if sgn(u-a,v-b)>0: hi=r
                return lo,hi
            eS=ext(S); eA=ext(c['a']['fresh'].tolist()); eB=ext(c['b']['fresh'].tolist())
            if m>i+4: continue
            # (2) all admissible H in several ranges
            ranges=[(1,40*F[i+1]),(2**31,2**31+4*F[i+1]),(2**47+7,2**47+7+4*F[i+1])]
            for lo,hi in ranges:
                for H in range(lo,hi+1):
                    t=signed_units(H,i)
                    if not (3.9<=abs(t)<=49.1): continue
                    if cmp_abs(H,i,4,0)<0 or cmp_abs(H,i,49,0)>0: continue
                    nH+=1
                    sH=1 if t>0 else -1
                    s=1 if sH==(1 if (i%2) else -1)*1 else -1     # [d]=[F_{i-8}] has sign (-1)^(i+1)
                    # check sign claim exactly: [s d] has the sign of [H]
                    u,v=rot(s*d); assert sgn(u,v)==sH; u,v=rot(H); assert sgn(u,v)==sH
                    for r in eS:
                        assert cmp_abs(H+r,i,56,0)<=0,('setup',i,m,H,r)
                    for r in eA+eB:
                        assert cmp_abs(H+r-s*d,i,56,0)<=0,('Varm',i,m,H,r)
                        worst_pairs=max(worst_pairs,abs(signed_units(H+r-s*d,i)))
    print(f'  ||r|| <= phi^3 * phi^-i exactly for all {npairs} setup offsets; largest ratio seen {worst_setup:.6f} (phi^3={PHI**3:.6f})')
    print(f'  {nH} admissible H (4<=|[H]|phi^i<=49) in [1,40F(i+1)], near 2^31 and near 2^47, for m<=i+4:')
    print(f'  every setup site and every V arm of both endings is within 56*phi^-i; largest V-arm ratio {worst_pairs:.4f}')

    print('== page 5: every wanted site has its translation in the band (exact) ==')
    nx=0; lo_t=1e9; hi_t=0
    for i in range(10,22):
        for m in (i,i+2,i+4,i+8):
            c=carrier(i,m); d=c['d']
            R=sorted(set(c['a']['fresh'].tolist())|set(c['b']['fresh'].tolist()))
            # extremes of [r]
            lo=hi=R[0]
            for r in R[1:]:
                u,v=rot(r); a,b=rot(lo)
                if sgn(u-a,v-b)<0: lo=r
                a,b=rot(hi)
                if sgn(u-a,v-b)>0: hi=r
            for x in list(range(1,30*F[i+1]))+list(range(2**40,2**40+3*F[i+1])):
                # x in W_{i-1} \ W_i :  56 phi^-i < ||x|| <= 56 phi^-(i-1)
                t=signed_units(x,i)
                if abs(t)<55.9: continue
                if cmp_abs(x,i,56,0)<=0: continue
                if 56*PHI**(1-i)<0.5 and cmp_abs(x,i-1,56,0)>0: continue
                nx+=1
                sx=1 if t>0 else -1
                s=1 if sx==(1 if (i%2) else -1) else -1
                for r in (lo,hi):
                    H=x-r-s*d
                    assert cmp_abs(H,i,4,0)>0 and cmp_abs(H,i,49,0)<0,(i,m,x,r)
                    u,v=rot(H); assert sgn(u,v)==sx,(i,m,x,r)
                    tt=abs(signed_units(H,i)); lo_t=min(lo_t,tt); hi_t=max(hi_t,tt)
    print(f'  {nx} sites x in W_(i-1)\\W_i (i=10..21, four m each): H=x-r-sd lies strictly inside (4,49) with the sign of [x]')
    print(f'  for the two extreme r of R (hence all r); observed |[H]|phi^i range [{lo_t:.3f},{hi_t:.3f}]')
if __name__=='__main__':
    main(int(sys.argv[1]) if len(sys.argv)>1 else 26)
