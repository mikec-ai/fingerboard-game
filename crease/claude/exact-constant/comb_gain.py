#!/usr/bin/env python3
"""Evidence: after the full halving cascade on 2^m-1 sites, how much can ANY next phase gain?
gain <= [c' wrong] + #(mirror pairs about c' with both sites wrong).  Exhaustive over all
centres c' and (for m<=9) over all 2^(m-1) sense patterns of the cascade."""
from itertools import product
import random
def comb(m, rho):   # rho[v] in {1,3}: wrong iff oddpart(x-c) = rho[v] mod 4
    n=2**m-1; c=2**(m-1); W=[False]*(n+2)
    for x in range(1,n+1):
        a=x-c
        if a==0: continue
        v=(a&-a).bit_length()-1
        W[x]=((a>>v)%4==rho[v])
    return n,W
def best(n,W):
    b=0
    for c in range(1,n+1):
        R=min(c-1,n-c); g=int(W[c])+sum(1 for a in range(1,R+1) if W[c-a] and W[c+a])
        b=max(b,g)
    return b
random.seed(1)
for m in range(3,12):
    pats = list(product((1,3),repeat=m-1)) if m<=8 else [tuple(random.choice((1,3)) for _ in range(m-1)) for _ in range(20)]
    worst=max(best(*comb(m,p)) for p in pats)
    L=2**(m-1)-1
    print(f"m={m} wrong={L} ideal gain={(L+1)//2} max gain over centres and {'all' if m<=8 else '20 random'} patterns={worst} ratio={worst/((L+1)//2):.3f}")
