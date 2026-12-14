from fractions import Fraction as Fr
from math import log
import sys
sys.path.insert(0,'/Users/collier/projects/fingerboard-game-crease/crease/claude/salem-referee')
from triples import check_formula, maxset
def mindiam(V,q,strict):
    # g[v] = least integer diameter of an avoider of size v (two-cluster recursion)
    g=[None,0,1]
    for v in range(3,V+1):
        best=None
        for v1 in range(1,v//2+1):
            x,z=g[v1],g[v-v1]; m=max(x,z)
            G=max(1,(q-2)*m+(1 if strict else 0))
            t=x+z+G
            if best is None or t<best: best=t
        g.append(best)
    return g
for eps in (Fr(1,6),Fr(1,4),Fr(3,10),Fr(2,5)):
    print('eps',eps,'criterion-vs-definition mismatches, triples in [0,25]:',check_formula(eps))
for eps,q,NB in ((Fr(1,6),4,40),(Fr(1,4),5,60),(Fr(3,10),6,70)):
    d=log(2)/log(q)
    print('eps',eps,'q',q,'d_q %.4f'%d)
    for strict in (True,False):
        g=mindiam(3000,q,strict)
        def f(N):  # max size in {1..N}
            v=1
            while v+1<len(g) and g[v+1]<=N-1: v+=1
            return v
        mism=[N for N in range(3,NB+1) if maxset(N,eps,strict)!=f(N)]
        print('  avoid %s hits: brute-force maxima N=8,16,32,%d:'%('closed' if strict else 'open',NB),[maxset(N,eps,strict) for N in (8,16,32,NB)],
              'N^d:',['%.2f'%(N**d) for N in (8,16,32,NB)],'recursion mismatches:',mism)
        rs=[v/(g[v]+1)**d for v in range(2,len(g))]
        print('   size v vs minimal N=g(v)+1: v/N^d min %.4f max %.4f over v<=3000; N at v=3000: %.3e; last 5 ratios'%(min(rs),max(rs),g[-1]+1),['%.3f'%r for r in rs[-5:]])
