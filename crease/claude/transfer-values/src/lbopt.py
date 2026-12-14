#!/usr/bin/env python3
"""Heuristic float optimizer for interval-IFS lower bounds (feeds lbk.check, which is the certificate).
Alternates: (1) fix for every k-multiset of pieces the option with largest slack at the current
configuration; (2) maximize sum len^s over the resulting polytope (Kelley cuts + LP); bisection on s."""
import sys, itertools, math, json
import numpy as np
from fractions import Fraction as Fr
from scipy.optimize import linprog
import lbk

def vertices_sym(labels):
    # each vertex: list of (piece, end) with end 0=l,1=r
    groups=[]; i=0; k=len(labels)
    while i<k:
        j=i
        while j<k and labels[j]==labels[i]: j+=1
        g=j-i
        groups.append([[(labels[i],0)]*t+[(labels[i],1)]*(g-t) for t in range(g+1)])
        i=j
    return [[x for part in combo for x in part] for combo in itertools.product(*groups)]

def assign(k, eps, P, optsf, allow=None):
    m=len(P); rows=[]
    for labels in itertools.combinations_with_replacement(range(m),k):
        if labels[0]==labels[-1]: continue
        verts=vertices_sym(labels)
        best=None
        for oi,coef in enumerate(optsf):
            sl=min(sum(c*P[p][e] for c,(p,e) in zip(coef,v)) for v in verts)
            if best is None or sl>best[0]: best=(sl,oi)
        coef=optsf[best[1]]
        for v in verts:
            row=np.zeros(2*m)
            for c,(p,e) in zip(coef,v): row[2*p+e]-=c     # -(value) <= 0
            rows.append(row)
    return np.array(rows)

def maxcost(A, m, s, P0):
    N=2*m
    def tg(l0):
        l0=max(l0,1e-9); return ((1-s)*l0**s, s*l0**(s-1))
    cuts=[[tg(g) for g in [0.6**j for j in range(0,24)]] for _ in range(m)]
    order=[]
    for i in range(m):
        row=np.zeros(N); row[2*i]=1; row[2*i+1]=-1; order.append(row)
        if i+1<m:
            row=np.zeros(N); row[2*i+1]=1; row[2*i+2]=-1; order.append(row)
    A=np.vstack([A,np.array(order)])
    x=None
    for it in range(60):
        rows=[np.concatenate([r,np.zeros(m)]) for r in A]; b=[0.0]*len(A)
        for i in range(m):
            for (a,bq) in cuts[i]:
                row=np.zeros(N+m); row[N+i]=1; row[2*i+1]-=bq; row[2*i]+=bq; rows.append(row); b.append(a)
        c=np.zeros(N+m); c[N:]=-1
        bounds=[(0,0)]+[(0,1)]*(N-2)+[(1,1)]+[(0,1)]*m
        res=linprog(c,A_ub=np.array(rows),b_ub=np.array(b),bounds=bounds,method='highs')
        if res.status!=0: return -1,None
        x=res.x; L=[x[2*i+1]-x[2*i] for i in range(m)]
        true=sum(max(l,0)**s for l in L)
        if -res.fun-true<1e-10: break
        for i in range(m): cuts[i].append(tg(L[i]))
    return true,[(x[2*i],x[2*i+1]) for i in range(m)]

def moran(P):
    lo,hi=0.0,1.0
    for _ in range(100):
        mid=(lo+hi)/2
        if sum(max(b-a,1e-300)**mid for a,b in P)>1: lo=mid
        else: hi=mid
    return lo

def optimize(k, eps, P, rounds=30, verbose=False):
    eps=float(Fr(eps)); optsf=[[float(c) for c in o] for o in lbk.options(k,Fr(eps).limit_denominator(10**6))]
    P=[(float(a),float(b)) for a,b in P]
    s=0.0; best=(0.0,P)   # the start need not be admissible
    for r in range(rounds):
        A=assign(k,eps,P,optsf)
        lo,hi=s,1.0; Pb=P
        for _ in range(30):
            mid=(lo+hi)/2
            v,Q=maxcost(A,len(P),mid,P)
            if v>=1: lo=mid; Pb=Q
            else: hi=mid
        if verbose: print(r,round(lo,6),[(round(a,5),round(b,5)) for a,b in Pb])
        if lo<=s+1e-9: break
        s=lo; P=Pb; best=(s,P)
    return best

def rationalize(k, eps, P, shrink=Fr(1,10**6), den=10**7):
    """shrink pieces slightly and round to rationals; return exact-checked config or None"""
    Q=[]
    for a,b in P:
        a=Fr(a).limit_denominator(den); b=Fr(b).limit_denominator(den)
        L=b-a
        Q.append((a+ (shrink*L if a>0 else 0), b-(shrink*L if b<1 else 0)))
    Q[0]=(Fr(0),Q[0][1]); Q[-1]=(Q[-1][0],Fr(1))
    ok,bad=lbk.check(k,eps,Q)
    return Q if ok else None

if __name__=="__main__":
    k=int(sys.argv[1]); eps=sys.argv[2]
    P=json.loads(sys.argv[3])
    s,Pb=optimize(k,eps,P,verbose=True)
    print('best',s,Pb)
    for sh in (Fr(1,10**6),Fr(1,10**4),Fr(1,10**3),Fr(1,100)):
        Q=rationalize(k,eps,Pb,sh)
        if Q:
            print('certified',lbk.moran_lower(Q),[(str(a),str(b)) for a,b in Q]); break
