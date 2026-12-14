#!/usr/bin/env python3
"""Brute-force validation of the referee planner's window enumerator."""
from planner import window
from lemmas import cmp_abs, F, rot, sgn
tot=0
for i in range(10,19):
    for (lo,hi) in ((4,49),(0,56)):
        for (l,r) in ((1,30000),(123456789,123456789+20000),(2**44+1,2**44+9000)):
            got=sorted(window(l,r,i,lo,hi))
            want=[]
            for x in range(l,r+1):
                if cmp_abs(x,i,lo,0)>=0 and cmp_abs(x,i,hi,0)<=0:
                    u,v=rot(x); s=sgn(u,v)*(1 if i%2 else -1)      # sign relative to [F_i]... s=+1 iff a-b/phi>0
                    want.append((x,s))
            assert [x for x,_ in got]==[x for x,_ in want],(i,lo,hi,l)
            assert got==want,(i,lo,hi,l,got[:3],want[:3])
            tot+=len(want)
print(f'window enumerator equals brute force on 54 (i,band,range) cases, {tot} hits, signs included')
