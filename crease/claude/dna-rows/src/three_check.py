"""Brute-force check of the three-strand optimum for tiny cases, and the k-strand window MDP (numpy)."""
import itertools, random, sys, os, numpy as np
sys.path.insert(0, os.path.dirname(__file__))
from ref import simulate_word
def brute3(ws, q):
    best = None; n = [len(w) for w in ws]
    def rec(pos, z):
        nonlocal best
        if all(pos[k] == n[k] for k in range(3)):
            t = simulate_word(z, q); best = t if best is None or t < best else best; return
        for k in range(3):
            if pos[k] < n[k]:
                pos[k] += 1; z.append(ws[k][pos[k]-1]); rec(pos, z); z.pop(); pos[k] -= 1
    rec([0, 0, 0], []); return best
def dp3(ws, q):
    from functools import lru_cache
    d = lambda a, b: (b - a - 1) % q + 1
    L = [len(w) for w in ws]
    @lru_cache(maxsize=None)
    def f(i, j, k, last):
        if (i, j, k) == tuple(L): return 0
        pos = (i, j, k); best = 10**9
        for c in range(3):
            if pos[c] < L[c]:
                s = ws[c][pos[c]]; np_ = list(pos); np_[c] += 1
                best = min(best, d(last, s) + f(np_[0], np_[1], np_[2], s))
        return best
    return f(0, 0, 0, q - 1)
def mdp_k(k, w, iters=5000, tol=1e-11):
    N = 1 << w; m = N - 1; shape = (N,) * k
    grids = np.meshgrid(*[np.arange(N)] * k, indexing="ij")
    h = np.zeros(shape); d = None
    for _ in range(iters):
        Qs = []
        for s in range(k):
            a = grids[s] >> (w - 1); cost = np.where(a == 1, 1.0, 2.0)
            idx0 = []; idx1 = []
            for t in range(k):
                if t == s:
                    sh = (((grids[t] << 1) & m) ^ (a * m)) & ~1; idx0.append(sh); idx1.append(sh | 1)
                else:
                    f = grids[t] ^ (a * m); idx0.append(f); idx1.append(f)
            Qs.append(cost + 0.5 * (h[tuple(idx0)] + h[tuple(idx1)]))
        T = np.minimum.reduce(Qs); d = T - h
        if d.max() - d.min() < tol: break
        h = 0.5 * (h + T); h -= h.flat[0]
    return d.min(), d.max()
if __name__ == "__main__":
    rnd = random.Random(3); n = 0
    for _ in range(150):
        q = rnd.choice((2, 3)); ws = [tuple(rnd.randrange(q) for _ in range(rnd.randint(1, 3))) for _ in range(3)]
        assert brute3(ws, q) == dp3(ws, q); n += 1
    print("three_check.py: 3-strand DP recurrence = brute force on", n, "tiny instances")
    import subprocess
    for q in (2, 3):
        L = 7; cases = [[tuple(rnd.randrange(q) for _ in range(L)) for _ in range(3)] for _ in range(200)]
        inp = "".join(" ".join("".join(map(str, w)) for w in ws) + "\n" for ws in cases)
        out = subprocess.run([os.path.join(os.path.dirname(__file__), "..", "bin", "three"), str(q), str(L), "0", "0"], input=inp, capture_output=True, text=True).stdout.split()
        assert [int(o) for o in out] == [dp3(ws, q) for ws in cases]
    print("three_check.py: C three-strand DP agrees with the Python recurrence on 400 random triples (L=7, q=2,3)")
    for w in range(1, (int(sys.argv[1]) if len(sys.argv) > 1 else 5) + 1):
        lo, hi = mdp_k(3, w)
        print(f"3 strands, binary, window w={w}: optimal slots/symbol in [{lo:.9f}, {hi:.9f}] => lim E[T*_3]/L <= {3*hi:.7f}")
