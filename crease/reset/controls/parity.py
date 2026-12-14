# Projecting to one whole parity class. Test by breadth-first search.
# Numerical scales at the end illustrate the cited upper bound only.
from collections import deque, Counter
from math import comb
from itertools import product
from functools import lru_cache

def phi(q):
    return sum(i.bit_length() / (1 << (i.bit_length()-1)) for i in range(1,q+1))

# Integer material sites 1..n, exterior rays continued from both guard panels.
@lru_cache(None)
def bends(y):
    moves=[]
    for h in set(y[1:-1]):
        if ((h-y[0])*(y[1]-y[0]) <= 0 or
            (h-y[-1])*(y[-2]-y[-1]) <= 0): continue
        active=[j for j in range(1,len(y)-1) if y[j]==h and y[j-1]!=y[j+1]]
        if not active: continue
        for side in [-1,1]:
            z=[side*abs(v-h) for v in y]
            for sense in [-1,1]:
                signs=[(j-1,sense*(y[j+1]-h)) for j in active]
                moves.append((tuple(v-z[0] for v in z),signs))
    return moves

def bfs(n):
    flat=tuple(range(n+2))
    start=(flat,(0,)*n)
    todo=deque([(start,0)])
    seen={start}
    final={}
    while todo:
        (y,w),k=todo.popleft()
        options=[y]
        if w not in final:
            final[w]=k
            if y!=flat: options.append(flat)
        if k==n: continue
        for x in options:
            for z,edits in bends(x):
                new=list(w)
                for i,val in edits: new[i]=val
                s=z,tuple(new)
                if s not in seen:
                    seen.add(s)
                    todo.append((s,k+1))
    assert len(final)==3**n
    return final

def bound(w):
    vals=[]
    for a,b in product((-1,0,1), repeat=2):
        v=[(x,(a,b)[i%2]) for i,x in enumerate(w) if (a,b)[i%2]]
        vals.append(phi(len(v))-phi(sum(x!=t for x,t in v)))
    return max(vals)

def shell(n,w0,cost):
    for e in range(n+1):
        group=Counter(k for w,k in cost.items() if 0 not in w and sum(x!=y for x,y in zip(w,w0))==e)
        assert sum(group.values())==comb(n,e)
        assert max(group)<=cost[w0]+e and min(group)>=cost[w0]-e
        for k in range(n+1):
            assert sum(num for d,num in group.items() if d<=k) <= (8*n)**k

for n in range(1,10):
    cost=bfs(n)
    b={w:bound(w) for w in cost}
    assert all(b[w]<=k for w,k in cost.items())
    count=sum(b[w]>k-1 for w,k in cost.items() if 0 not in w)
    improved=sum(b[w]>k-1 and phi(n)-phi(min(sum(x!=a for x in w[::2]) for a in [-1,1])+min(sum(x!=a for x in w[1::2]) for a in [-1,1]))<=k-1 for w,k in cost.items() if 0 not in w)
    for base in [(1,)*n, tuple(-1 if j%4==0 else 1 for j in range(1,n+1))]:
        shell(n,base,cost)
    print(n,len(cost),count,improved,flush=True)

for m in range(2,13):
    n=2**m-1
    x=tuple(range(n+2))
    marks=[0]*n
    for j in reversed(range(m)):
        h=2**j
        assert x[0]!=h and x[-1]!=h
        for i in range(1,n+1):
            if x[i]==h and x[i-1]!=x[i+1]:
                assert marks[i-1]==0
                marks[i-1]=x[i+1]-h
        x=tuple(abs(v-h) for v in x)
    assert 0 not in marks and len(set(marks[::4]))==1
    print('mod4',m,len(marks[::4]),phi(len(marks[::4])))

# Puncturing to one parity eventually adds information.
w=(1,1,1,-1)*8
assert bound(w)==10.3125 and phi(32)-phi(8)==8.6875

# Exact arithmetic for the separated pair. No long word is generated.
n,e=(1<<32)-1,(1<<16)-1
assert n==65537*e and (32**2+16**2)*3//2==1920
assert 16*e-35*28999==33595
