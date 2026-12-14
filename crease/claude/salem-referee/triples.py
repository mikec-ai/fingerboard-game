# Independent check of Corollary "example": exact maxima of integer sets in {1..N}
# with no weak/strict eps-approximate 3-AP, by brute force from the DEFINITION
# (existence of real a, lam>0 via LP-free exact criterion verified separately),
# then compare with N^{log2/log q}, q = 1+1/(1/2-eps).
from fractions import Fraction as Fr
from math import log
import itertools, random, sys

def hit_def(b0,b1,b2,eps,closed):
    # exact feasibility of |a - b0|,|a+l-b1|,|a+2l-b2| <(=) eps*l, l>0, by 2-var LP solved exactly:
    # constraints linear in (a,l). Feasible region is a polygon; check via vertex enumeration of the
    # closed system and strictness by maximizing slack t: |.| <= eps*l - t, normalise l<=1 (scale-free -> need care)
    # Scale invariance: fix b's; constraints: -eps*l <= a+i*l-b_i <= eps*l. Closed feasibility with l>0:
    # eliminate a: max_i (b_i - i*l - eps*l) <= min_i (b_i - i*l + eps*l)  for some l>0.
    # For each pair (i,j): b_i - i l - eps l <= b_j - j l + eps l  <=>  (b_i-b_j) <= (i-j+2eps) l
    lo, hi = Fr(0), None; lo_strict=True  # l>0
    b=[b0,b1,b2]
    ok=True
    for i in range(3):
        for j in range(3):
            if i==j: continue
            c = Fr(i-j)+2*eps; d = Fr(b[i]-b[j])
            # d <= c*l (closed) or d < c*l (open)
            if c>0:
                v=d/c
                if v>lo or (v==lo and not closed and not lo_strict): lo=v; lo_strict=not closed
                elif v==lo and not closed: lo_strict=True
            elif c<0:
                v=d/c
                if hi is None or v<hi: hi=v
            else:
                if (d>0) or (d==0 and not closed): ok=False
    if not ok: return False
    if hi is None: return True
    if closed:
        return lo<hi or (lo==hi and not lo_strict and lo>0)
    return lo<hi

def hit_formula(b0,b1,b2,eps,closed):
    s=abs(b0-2*b1+b2); t=2*eps*(b2-b0)
    return s<=t if closed else s<t

def check_formula(eps):
    bad=0
    for b0,b1,b2 in itertools.combinations(range(0,26),3):
        for closed in (True,False):
            if hit_def(b0,b1,b2,eps,closed)!=hit_formula(b0,b1,b2,eps,closed): bad+=1
    return bad

def maxset(N,eps,closed):
    # largest subset of {1..N} with no hit among ordered distinct triples (eps<1/2)
    best=[0]
    def ok(cur,x):
        for i in range(len(cur)):
            for j in range(i+1,len(cur)):
                if hit_formula(cur[i],cur[j],x,eps,closed): return False
        return True
    def rec(cur,start):
        if len(cur)>best[0]: best[0]=len(cur)
        for x in range(start,N+1):
            if len(cur)+ (N-x+1) <= best[0]: break
            if ok(cur,x):
                cur.append(x); rec(cur,x+1); cur.pop()
    rec([1],2)  # wlog contains 1 (translate)
    return best[0]

def recursion(Dmax,q,strict_avoid):
    # f[D] = max size of avoider with diameter <= D, two-cluster recursion:
    # clusters of diameters x,z, gap G, x+z+G<=D, need (q-2)*max(x,z) < G (avoid closed hits) or <= G (avoid open hits)
    f=[1]*(Dmax+1)
    for D in range(1,Dmax+1):
        best=max(f[D-1],2)
        # by monotonicity take x<=z... enumerate m=max(x,z): G minimal
        m=0
        while True:
            Gmin = (q-2)*m + (1 if strict_avoid else 0)
            if Gmin<1: Gmin=1
            # G may be fractional threshold if q non-integer; handle with Fractions
            from math import ceil
            G = Gmin if isinstance(Gmin,int) else int(ceil(Gmin))
            rest = D-G-m
            if rest<0: break
            best=max(best,f[m]+f[min(m,rest)])
            m+=1
        f[D]=best
    return f

if __name__=='__main__':
    for eps in (Fr(1,6),Fr(1,4),Fr(3,10),Fr(2,5)):
        print('eps',eps,'criterion mismatches vs definition on triples in [0,25]:',check_formula(eps))
    for eps,q in ((Fr(1,6),4),(Fr(1,4),5),(Fr(3,10),6)):
        d=log(2)/log(q)
        NB=44
        fs=recursion(4**10 if q==4 else 2*10**6//1,q,True)
        fw=recursion(len(fs)-1,q,False)
        print('eps',eps,'q',q,'d_q %.4f'%d)
        mism=0
        for N in range(3,NB+1):
            bs=maxset(N,eps,True); bw=maxset(N,eps,False)
            if bs!=fs[N-1] or bw!=fw[N-1]: mism+=1
            if N%4==0: print('  N=%d strict-avoid(closed hits) %d  weak-avoid(open hits) %d  N^d=%.2f'%(N,bs,bw,N**d))
        print('  brute force vs two-cluster recursion mismatches for N<=%d: %d'%(NB,mism))
        for name,f in (('closed',fs),('open',fw)):
            rs=[f[N-1]/N**d for N in range(1,len(f)+1)]
            tail=rs[len(rs)//100:]
            print('  %s: f(N)/N^d over N in [%d,%d]: min %.4f max %.4f; f at 10^k:'%(name,len(rs)//100,len(rs),min(tail),max(tail)),
                  [f[10**k-1] for k in range(1,7) if 10**k<=len(f)])
