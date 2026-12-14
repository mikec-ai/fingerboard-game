# Cost only (no replay) of the Theorem 2 construction on random words at sizes where the dense
# referee is too slow. Same code path as test_universal.py, which replays it for n <= 3000 (20000 with --long).
import random, sys, math
from foldlib import *
random.seed(11); sys.setrecursionlimit(100000)
print('n G kmin turns turns/n turns*log2(n)/n stamps stamp_turns singles')
for n in [10**4, 10**5, 10**6] + ([4 * 10**6] if '--long' in sys.argv else []):
    w = [random.choice([1, -1]) for _ in range(n)]
    best = None
    for G in (3, 4, 5, 6, 7):
        for kmin in (3, 6):
            st = {}; c = cost(universal(w, G=G, kmin=kmin, kmax=10**6, stats=st))
            row = (n, G, kmin, c, round(c / n, 3), round(c * math.log2(n) / n, 2), st['stamps'], st['stamp_turns'], st['singles'])
            if best is None or c < best[3]: best = row
    print(*best)
