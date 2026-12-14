# Exact check of Lemma 1 (size-biased truncated translates), rational arithmetic.
from fractions import Fraction as Fr
import itertools, random
random.seed(7)
def conv_uniform(M,k,d):
    g1={ (i,):Fr(1,M) for i in range(M)}
    def conv1(a,b):
        r={}
        for (x,),p in a.items():
            for (y,),q in b.items():
                r[(x+y,)]=r.get((x+y,),0)+p*q
        return r
    h=g1
    for _ in range(k-1): h=conv1(h,g1)
    g={}
    for combo in itertools.product(h.items(),repeat=d):
        c=tuple(x[0][0] for x in combo); p=Fr(1)
        for x in combo: p*=x[1]
        g[c]=p
    return g
def check(D,M,k,d,biased=True):
    g=conv_uniform(M,k,d); L=len(D)
    lo=[min(b[i] for b in D) for i in range(d)]; hi=[max(b[i] for b in D) for i in range(d)]
    ts=list(itertools.product(*[range(-hi[i],k*(M-1)-lo[i]+1) for i in range(d)]))
    val=[]
    for t in ts:
        cells=[tuple(b[i]+t[i] for i in range(d)) for b in D]
        gm=sum(g.get(c,0) for c in cells)
        if gm>0: val.append((t,cells,gm))
    Ew={}; q=Fr(0); tot=Fr(0)
    for t,cells,gm in val:
        p = gm/L if biased else Fr(1,len(val))
        tot+=p
        for c in cells:
            w=g.get(c,0)/gm
            Ew[c]=Ew.get(c,0)+p*w
            q+=p*w*w
    ok = tot==1 and all(Ew.get(c,0)==g[c] for c in g) and all(v==0 for c,v in Ew.items() if c not in g)
    R=max(hi[i]-lo[i]+1 for i in range(d))
    bound=Fr(1,M**d)*len(val)/L
    return ok,q,bound,Fr((k*M+R)**d,(M**d)*L), len(val)
nb=0;nu=0;n=0;viol=0
for d in (1,2):
  for k in (1,2,3):
    for trial in range(12 if d==1 else 6):
        M=random.randint(2,7 if d==1 else 4)
        R=random.randint(1,2*M)   # D NOT assumed inside [0,M): include wide/unsafe sets
        pts=list(itertools.product(range(R),repeat=d))
        D=random.sample(pts,random.randint(1,min(len(pts),5)))
        ok,q,b,b2,nt=check(D,M,k,d,True)
        ok2,_,_,_,_=check(D,M,k,d,False)
        n+=1; nb+=ok; nu+=ok2
        if not (q<=b<=b2): viol+=1
        if k==1 and q!=b: viol+=1
print("cases",n,"size-biased marginals exact:",nb,"uniform-t control exact:",nu,"q-bound violations:",viol)
ok,q,b,b2,nt=check([(0,),(3,),(9,),(12,)],13,1,1)
print("D={0,3,9,12},M=13,k=1: ok",ok,"q",q,float(q),"#t",nt)
ok,q,b,b2,nt=check([(0,),(6,),(18,),(24,)],26,2,1)
print("2D,M=26,k=2: ok",ok,"q",float(q),"bound",float(b),float(b2))
