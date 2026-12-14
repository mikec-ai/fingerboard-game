"""Item 2: arbitrary words.
 (a) Layer profile of the existing carried O(n/lg n) construction (fold-compress/foldlib.universal,
     read-only import): how many straight layers do its turns crease?  If the answer is large, the
     conjectured Theta(n/K + n/lg n) does NOT follow from that construction by merely capping it.
 (b) The capped majority heuristic against the two trivial strategies, random words.
 (c) Lower bounds: n/floor(K/2)-type bound from the uniform word and the counting bound."""
import sys, os, math
import numpy as np
import capfold as cf
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(here, '..', '..', 'fold-compress'))
try:
    import foldlib as fl
except Exception as e:
    fl = None; print('fold-compress/foldlib.py not importable, part (a) skipped:', e)
rng = np.random.default_rng(7)
if fl:
    print('(a) straight layers creased per turn by foldlib.universal (random word)')
    print('     n   G  kmax   turns  turns/n  max layers in one turn   turns over 8 / 32 layers   accepted at K=32?')
    for n in (3000, 12000):
        w = rng.choice([-1, 1], n)
        for G, kmax in ((4, 64), (5, 64), (4, 2), (5, 2)):
            p = fl.universal(w, G=G, kmin=min(3, kmax), kmax=kmax)
            ink, st = cf.replay(n, p); assert (ink[1:n + 1] == w).all()
            # histogram of layers
            over8 = over32 = 0
            for ph in p:
                if len(ph) == 1: continue
                pos = np.arange(n + 2, dtype=np.int64)
                for (H, s) in ph:
                    at = np.nonzero(pos[1:n + 1] == H)[0] + 1
                    c = int((pos[at - 1] != pos[at + 1]).sum()); over8 += c > 8; over32 += c > 32
                    pos = np.where(pos < H, 2 * H - pos, pos)
            try: cf.replay(n, p, K=32); acc = 'yes'
            except cf.Illegal as e: acc = 'NO (' + str(e)[:40] + ')'
            print(f'{n:6d} {G:3d} {kmax:4d} {cf.cost(p):7d}  {cf.cost(p)/n:.3f}   {st["max_straight"]:6d}   {over8:5d} / {over32:5d}   {acc}')
print('\n(b) random words, crease cap K: capped majority heuristic (turns/n), 3 seeds, n = 4000')
for K in (2, 4, 8, 16, 32):
    r = []
    for seed in (1, 2, 3):
        w = np.random.default_rng(seed).choice([-1, 1], 4000); p = cf.majority(w, K)
        ink, st = cf.replay(4000, p, K=K); assert (ink[1:4001] == w).all(); r.append(cf.cost(p) / 4000)
    print(f'  K={K:2d}: {np.mean(r):.3f} n')
print('\n(c) lower bounds on max_w F_K(w):  uniform-word bound n/floor(K/2) vs counting bound (n-1)/lg(4n)')
for n in (10 ** 3, 10 ** 5, 10 ** 7):
    print(f'  n={n}: counting {(n - 1) / math.log2(4 * n):.0f};  ' + '  '.join(f'K={K}: {n / (K // 2):.0f}' for K in (4, 8, 16, 32, 64)))
