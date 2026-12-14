# Fat-cell avoidance: exhaustive over ALL outcomes of two levels (d=1,k=2), pattern = nonconstant solutions of 2x0=x1+x2.
# Node = (t1,c1,t2,c2); position a=c1/M+c2/M^2 ; fat cell [a, a+k/M^2]. Exact integer arithmetic in units 1/M^2.
import itertools, random
def children(D,M,k):
    out={}
    for t in range(-max(D),k*(M-1)-min(D)+1):
        cs=[b+t for b in D if 0<=b+t<=k*(M-1)]
        if cs: out[t]=cs
    return out
def exhaustive(D,M,k):
    ch=children(D,M,k); viol=0; tested=0; nonnested=0
    lvl1=[(t,c) for t in ch for c in ch[t]]
    for t1 in ch:
        kids=ch[t1]
        for trip in itertools.product(kids,repeat=3):
            dist=sorted(set(trip))
            for tchoice in itertools.product(list(ch),repeat=len(dist)):
                tmap=dict(zip(dist,tchoice))
                opts=[[ (c1*M+c2) for c2 in ch[tmap[c1]]] for c1 in trip]
                for a0,a1,a2 in itertools.product(*opts):
                    nodes=[(trip[i],[a0,a1,a2][i]) for i in range(3)]
                    if nodes[0]==nodes[1]==nodes[2]: continue
                    tested+=1
                    lo=2*a0-(a1+k)-(a2+k); hi=2*(a0+k)-a1-a2
                    if lo<=0<=hi: viol+=1
    return tested,viol
for D,M,k,lab in [([0,6],8,2,"2*{0,3} k=2 (2-cell avoider)"),([0,3],4,1,"{0,3} k=1 (1-cell avoider)"),
                  ([0,3],8,2,"{0,3} k=2 CONTROL (1-cell avoider only)"),([0,2],4,1,"{0,2} k=1 CONTROL"),
                  ([0,9],12,3,"3*{0,3} k=3"),([0,6,18],20,2,"2*{0,3,9} k=2")]:
    print(lab,"M=",M,": triples tested, violations =",exhaustive(D,M,k))
