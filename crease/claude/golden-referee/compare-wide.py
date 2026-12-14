#!/usr/bin/env python3
"""Planner-vs-Codex comparison across sizes up to 2^50, plus the cost table."""
import random, math, sys
from planner import compare
from lemmas import F
random.seed(17)
ns=[]
for j in range(9,51):
    ns+=[2**j-1,2**j] + ([2**j+1] if j<50 else [])
ns+=[F[k]+e for k in range(15,73) for e in (-1,0,1) if F[k]+1<=2**50]
ns+=[random.randrange(2**(j-1),2**j) for j in range(10,51) for _ in range(2)]
ns=sorted(set(ns)); bad=0; rows=[]
for n in ns:
    same,turns,stats=compare(n,verbose=False)
    bad+=not same
    if not same: print('DIFFERENT at',n)
    rows.append((n,turns,sum(s[2] for s in stats),sum(1 for s in stats if s[1] is not None)))
print(f'{len(ns)-bad} of {len(ns)} lengths in [511,2^50]: referee planner and Codex compiler emit identical phase multisets, stages in order')
print('cost at n=2^j-1 (turns, centers, stages, turns/log2(n+1)^2, turns/n):')
for n,t,c,s in rows:
    j=math.log2(n+1)
    if (n+1)&n==0: print(f'  j={round(j):2d} turns={t:8d} centers={c:6d} stages={s:2d} ratio={t/j/j:7.1f} turns/n={t/n:.3g}')
worst=max(rows,key=lambda r:r[1]/math.log2(r[0]+1)**2)
print('largest turns/log2(n+1)^2 over all tested lengths:',worst, worst[1]/math.log2(worst[0]+1)**2)
