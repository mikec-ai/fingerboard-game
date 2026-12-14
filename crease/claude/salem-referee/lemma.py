# Independent check of Lemma "selection" (manuscript constants) for k=3, eps=1/4:
# E = level-m points of C_5 (open-hit avoider), delta=4*5^-m, B=7, K=14, A=85, R=5^m, M=A*R.
from fractions import Fraction as Fr
from itertools import product
from collections import defaultdict
eps=Fr(1,4); k=3
def closed_hit_cells(b):
    # exists lam>0,a, y_i in [b_i,b_i+1] with |y_i-a-i*lam|<=eps*lam ?
    lo=Fr(0); hi=None; strict_lo=True
    for i in range(k):
        for j in range(k):
            if i==j: continue
            c=Fr(i-j)+2*eps; d=Fr(b[i]-b[j]-1)
            if c>0:
                v=d/c
                if v>lo: lo=v; strict_lo=False
            elif c<0:
                v=d/c
                if hi is None or v<hi: hi=v
            elif d>0: return False
    if hi is None: return True
    return lo<hi or (lo==hi and not strict_lo)
def open_hit_points(x):
    s=abs(x[0]-2*x[1]+x[2]); return x[0]<x[1]<x[2] and s<2*eps*(x[2]-x[0])
for m in (9,10,11):
    P=5**m
    E=sorted(sum(d*5**(m-1-i) for i,d in enumerate(ds)) for ds in product((0,4),repeat=m))  # integers, scale 1/P
    pass
    delta=4; B=7; K=14; A=85   # in units 1/P ; R*delta>=4 with R=P (R*4/P=4)
    # richness: greedy max B*delta-separated subset
    g=[E[0]]
    for x in E[1:]:
        if x-g[-1]>=B*delta: g.append(x)
    assert 4*len(g)<=len(E), (len(g),len(E))
    surv=[z for z in E if any(0<z-w<=B*delta for w in E) and any(0<w-z<=B*delta for w in E)]
    cls=defaultdict(list)
    for z in surv: cls[(z//delta)%(K*B)].append(z)
    big=max(map(len,cls.values()))
    R=P
    for Amult,tag in ((A,'A=85'),(1,'A=1 (control, M=R)'),(3,'A=3 (control)')):
        M=Amult*R; bad=0; tested=0
        for S in cls.values():
            if len(S)<2: continue
            D=sorted(z*R//P for z in S)   # floor(R z), z=int/P
            for cut in range(len(D)+1):   # labels D[cut:] wrap (minus M)
                L=[d-(M if i>=cut else 0) for i,d in enumerate(D)]
                for b in product(L,repeat=3):
                    if len(set(b))==1: continue
                    tested+=1
                    if closed_hit_cells(b): bad+=1
        print('m=%d |E|=%d survivors=%d largest class=%d  >= |E|/(2KB)=%.2f ; %s: label triples tested %d, closed hits %d'%(m,len(E),len(surv),big,len(E)/(2*K*B),tag,tested,bad))
