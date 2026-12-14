#!/usr/bin/env python3
"""Explicit (crude) version of the page-6 count, checked against the referee planner.
Per stage: <=4 references, <=398 centres per reference (norm bound 1/(3q) on a band of
width 45 phi^-i, two signs, interval 2(g+d)+1), 2(m-i)+7 turns per centre, <=810 edge
singles; base <=2568 singles (or n<=580).  K = number of stages <= log_phi(n/2+1)-10."""
import math
from planner import plan
PHI=(1+5**.5)/2
print(' j    turns   stages  maxRefs  maxCentres/ref  maxEdge   base   explicitBound   bound/j^2  turns/j^2')
for j in list(range(10,51,4))+[50]:
    n=2**j-1
    out,stats=plan(n)
    turns=sum(len(h) for _,h,_ in out)
    st=[s for s in stats if s[1] is not None]
    refs=max(s[4] for s in st); cpr=max(s[2]/s[4] for s in st); edge=max(s[3] for s in st); base=stats[-1][3]
    K=len(st); Kmax=math.floor(math.log(n/2+1,PHI))-10
    assert K<=Kmax+1e-9 and refs<=4 and cpr<=398 and edge<=810 and base<=2568
    assert all(s[1]<=math.log(n/2+1,PHI)-1 for s in st)
    B=1592*Kmax**2+10362*Kmax+2568
    assert turns<=B
    print(f'{j:2d} {turns:9d} {K:6d} {refs:7d} {cpr:12.1f} {edge:10d} {base:6d} {B:14d} {B/j/j:10.0f} {turns/j/j:9.1f}')
print('explicit bound T(n) <= 1592 K^2 + 10362 K + 2568, K = floor(log_phi(n/2+1)) - 10  (for n>=581; T(n)=n below)')
print('leading constant in log2 units: 1592/log2(phi)^2 = %.0f'%(1592/math.log2(PHI)**2))
