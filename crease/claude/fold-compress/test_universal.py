# Theorem 2 construction, replayed by the independent full-line referee (carried). Fixed seed.
# The construction is asymptotic: at these sizes it is NOT better than n/2; the point of this file is
# that every program is legal and writes exactly the requested word, and that stamp phases pay off.
import random, sys, time, numpy as np
from foldlib import *
random.seed(7)
big = '--long' in sys.argv
def words(n):
    yield 'random', [random.choice([1, -1]) for _ in range(n)]
    yield 'uniform', [1] * n
    yield 'pleat', [1 if i % 2 else -1 for i in range(n)]
    yield 'period7', [[1, 1, -1, 1, -1, -1, -1][i % 7] for i in range(n)]
    yield 'thue-morse', [1 if bin(i).count('1') % 2 else -1 for i in range(n)]
    yield 'biased', [1 if random.random() < 0.9 else -1 for _ in range(n)]
rows = []
for n in ([1, 2, 3, 17, 100, 257, 1000, 3000] + ([20000] if big else [])):
    for name, w in words(n):
        for G in (2, 3, 4):
            for chain in ('mono', 'any'):
                st = {}; prog = universal(w, G=G, kmin=3, kmax=64, chain=chain, stats=st)
                ink = replay(n, prog)
                assert (ink[1:n + 1] == np.array(w)).all(), (n, name, G)
                rows.append((n, name, G, chain, cost(prog), st))
print(f'{len(rows)} programs replayed: all legal (carried) and exact')
print('n name G chain turns turns/n stamp_phases stamps stamp_turns compactions singles')
for n, name, G, chain, c, st in rows:
    if n >= 1000 and chain == 'mono': print(n, name, G, chain, c, round(c / n, 3), st['stamp_phases'], st['stamps'], st['stamp_turns'], st['compactions'], st['singles'])
# strict referee must reject (unit rolls put tips on hinges)
w = [random.choice([1, -1]) for _ in range(300)]
try: replay(300, universal(w, G=3), strict=True); print('UNEXPECTED: strict accepted')
except Illegal as e: print('strict referee rejects the construction as expected:', e)
# Prop. 3: n/2 + log^2 bound, legal in the strict variant too.
import math
worst = 0
for n in list(range(1, 80)) + [1000, 4095, 5000]:
    for rep in range(3):
        w = [random.choice([1, -1]) for _ in range(n)] if rep else [1] * n
        prog = pf_majority(w); ink = replay(n, prog, strict=True)
        assert (ink[1:n + 1] == np.array(w)).all() and cost(prog) <= n / 2 + math.log2(n + 1) ** 2 + 1
        worst = max(worst, cost(prog) - n / 2)
print('prop3: fold-in-half-by-majority programs legal in the STRICT variant, exact, cost <= n/2 + log2(n+1)^2; largest cost - n/2 seen:', worst)
