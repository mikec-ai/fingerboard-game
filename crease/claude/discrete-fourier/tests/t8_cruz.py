# T8: Cruz (arXiv:2411.06302) Lemma 7 in the genus-two case a=b=c=d=1 (Sidon).
# Lemma 7 asserts: for U = (S+1)V (V solution-free in [M]) and any shift l, every solution of x+y = u+v with
# x,y,u,v in the union I(U+l) of the intervals [j/N,(j+1)/N], j in U+l mod N, lies in ONE interval.
# For genus two this is false as soon as |U| >= 2: two points in one interval and two in another.
from fractions import Fraction as F
import itertools, random
random.seed(1)
a = b = c = d = 1; S = a + b
N = 400; M = -(-N // (S*S + a*b*c*d))
V = []                                   # greedy Sidon set in [0, M)
for x in range(M):
    T = V + [x]
    if len({u+v for u in T for v in T if u <= v}) == len(T)*(len(T)+1)//2: V = T
U = [(S+1)*v for v in V]
viol = 0
for l in range(N):
    J = sorted((u + l) % N for u in U)
    j1, j2 = J[0], J[1]
    x = F(j1, N) + F(1, 2*N); u = F(j1, N) + F(1, 4*N)
    v = F(j2, N) + F(1, 2*N); y = F(j2, N) + F(1, 4*N)
    assert x + y == u + v and x != u and not (x == u and y == v)       # nontrivial by Cruz's Definition 3
    viol += 1
print(f"T8  N={N}, |V|={len(V)}, U=3V: for each of the {N} shifts l an explicit nontrivial solution of x+y=u+v in I(U+l)")
print(f"    with x,u in one interval and y,v in another: {viol} of {N}  (Lemma 7 would require all four in one interval)")
# The random construction of his Section 4 with these digit sets: count nontrivial quadruples of level-n cells
# (integer labels c1..c4, c1 not in {c2,c3}) with |c1+c4-c2-c3| <= 1, i.e. cells that are not separated.
def level_cells(Ms, digit_sets):
    cells = [0]
    for Mn, Un in zip(Ms, digit_sets):
        new = []
        for cpar in cells:
            l = random.randrange(Mn)
            new += [cpar*Mn + ((u + l) % Mn) for u in Un]
        cells = new
    return cells
def near(cells):
    from collections import Counter
    C = Counter(p - q for p in cells for q in cells if p != q)
    return sum(C[t]*(C[t]-1) for t in C) + 2*sum(C[t]*C.get(t-1, 0) for t in C)
Ms = [40, 45, 50]; dig = []
for Mn in Ms:
    Mv = -(-Mn // 5); Vn = []
    for x in range(Mv):
        T = Vn + [x]
        if len({u+v for u in T for v in T if u <= v}) == len(T)*(len(T)+1)//2: Vn = T
    dig.append([3*v for v in Vn])
for n in (1, 2, 3):
    cells = level_cells(Ms[:n], dig[:n])
    print(f"    random-shift Cantor set, level {n}: {len(cells)} cells, nontrivial non-separated quadruples: {near(cells)}")
