# Finite, stack-relaxed controls. No interpolation or cost recurrence is used.
# For each hinge subset color the components of the material between new bends.
from itertools import combinations
def phase(n):
    seen={}; steps={(tuple(range(n+2)),0,0)}; k=0
    bad=good=0; proofs=0; fail=0
    while steps:
        todo=set()
        for x,A,B in steps:
            assert A&B==0
            assert all((x[i+1]==x[i-1])==bool((A|B)>>i&1) for i in range(1,n+1))
            key=(A,B)
            seen.setdefault(key,k)
            for h in set(x[1:-1]):
                J=[i for i in range(1,n+1) if x[i]==h and x[i-1]!=x[i+1]]
                for l in range(1,len(J)+1):
                    for I in combinations(J,l):
                        # For each selected new crease mark the neighboring edges.
                        # Propagate the colors across all unselected joints.
                        color={};pos=0; ok=True
                        for e in range(n+1):
                            if e in I: pos+=1
                            for edge in [e,e+1]:
                                if edge in I:
                                    q=(x[2*e+1-edge]<h)
                                    if color.setdefault(pos,q)!=q:ok=False
                        if not ok:
                            bad+=1;continue
                        good+=1
                        assert l<=2**k and len({i%2 for i in I})==1
                        signs=[x[i+1]>h for i in I]
                        assert all(u!=v for u,v in zip(signs,signs[1:]))
                        U=sum(1<<i for i,s in zip(I,signs) if s)
                        V=sum(1<<i for i,s in zip(I,signs) if not s)
                        assert not ((U|V)&(A|B))
                        for moving in (True,False):
                            y=tuple((2*h-a if color[sum(j<i for j in I)]==moving else a) for i,a in enumerate(x))
                            for p,q in [(U,V),(V,U)]:todo.add((y,A|p,B|q))
            a=A.bit_count();b=B.bit_count()
            assert abs(a-b)<=k and max(a,b)<=2**max(0,k-1)
            proofs+=1
            fail+=abs(a-b)>1
        steps=todo;k+=1
    if n == 8: assert (bad,good,proofs) == (26800,1141456,480733)
    print(n,bad,good,proofs,fail,len(seen))
for n in range(1,9):phase(n)
