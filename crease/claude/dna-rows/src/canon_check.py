"""Independent brute-force check of canon2/canon3 (forbidden windows + weighted transfer matrix).
 * forbidden(W) is recomputed by enumerating ALL rearrangements (no DP);
 * Z_K = sum over words of length K with no forbidden window of length <= n of
        u^cost * prod_delta v_delta^(#within-strand differences equal to delta)
   is computed by plain depth-first enumeration; Z_{K+1}/Z_K must converge (geometrically; we Aitken-extrapolate) to the Lambda that the
   C program reports (its Collatz-Wielandt upper bound is tight after convergence).
 * also checks soundness directly: for every pair (x,y) of length Lp, the lexicographically least
   minimum-cost interleaving contains no forbidden window."""
import itertools, subprocess, sys, os, re
from functools import lru_cache
def mk(q):
    d = lambda a, b: (b - a - 1) % q + 1
    def cost(W): return sum(d(W[k] % q, W[k + 1] % q) for k in range(len(W) - 1))
    @lru_cache(maxsize=None)
    def forbidden(W):
        m = len(W); reds = [l for l in W if l >= q]; blues = [l for l in W if l < q]; c0 = cost(W); col0 = tuple(l >= q for l in W)
        for pos in itertools.combinations(range(m), len(reds)):
            ps = set(pos); V = []; i = j = 0
            for k in range(m):
                if k in ps: V.append(reds[i]); i += 1
                else: V.append(blues[j]); j += 1
            if V[0] % q != W[0] % q or V[-1] % q != W[-1] % q: continue
            c = cost(V); col = tuple(l >= q for l in V)
            if c < c0 or (c == c0 and col < col0): return True
        return False
    return d, cost, forbidden
def Z(q, n, u, v, K):
    d, cost, forbidden = mk(q); A = 2 * q; tot = [0.0] * (K + 1)
    def rec(W, wgt, lastsym):   # lastsym[colour] = last symbol of that colour or None
        tot[len(W)] += wgt
        if len(W) == K: return
        for l in range(A):
            V = W + (l,)
            if any(forbidden(V[-m:]) for m in range(2, min(n, len(V)) + 1)): continue
            col, s = l >= q, l % q; w = wgt
            if W: w *= u ** d(W[-1] % q, s)
            if lastsym[col] is not None: w *= v[(s - lastsym[col]) % q]
            ls = list(lastsym); ls[col] = s; rec(V, w, tuple(ls))
    rec((), 1.0, (None, None)); return tot
def soundness(q, Lp, n):
    d, cost, forbidden = mk(q); bad = 0; cnt = 0
    for x in itertools.product(range(q), repeat=Lp):
        for y in itertools.product(range(q), repeat=Lp):
            best = None
            for pos in itertools.combinations(range(2 * Lp), Lp):   # positions of reds (x)
                ps = set(pos); V = []; i = j = 0
                for k in range(2 * Lp):
                    if k in ps: V.append(q + x[i]); i += 1
                    else: V.append(y[j]); j += 1
                key = (cost(V) + V[0] % q + 1, tuple(l >= q for l in V))
                if best is None or key < best[0]: best = (key, tuple(V))
            G = best[1]; cnt += 1
            for m in range(2, n + 1):
                for k in range(0, 2 * Lp - m + 1):
                    if forbidden(G[k:k + m]): bad += 1
    return cnt, bad
if __name__ == "__main__":
    here = os.path.dirname(__file__)
    for q, Lp, n in ((2, 5, 8), (3, 3, 6)):
        cnt, bad = soundness(q, Lp, n); print(f"soundness q={q}: canonical optimal interleavings of all {cnt} pairs of length {Lp} contain {bad} forbidden windows (length <= {n})")
        assert bad == 0
    for q, n, u, v, K in ((2, 4, 0.3, (1.3, 1.0), 15), (2, 5, 0.2, (0.8, 1.0), 14), (3, 4, 0.4, (1.5, 0.7, 1.0), 10)):
        tot = Z(q, n, u, v, K); r = [tot[k] / tot[k - 1] for k in range(K - 2, K + 1)]
        ratio = r[2] - (r[2] - r[1]) ** 2 / ((r[2] - r[1]) - (r[1] - r[0]))   # Aitken extrapolation of Z_K/Z_(K-1)
        args = [os.path.join(here, "..", "bin", "canon3"), str(q), str(n), "2", "2000", "0", str(u)] + [str(a) for a in v[:-1]]
        out = subprocess.run(args, capture_output=True, text=True).stdout
        lam = float(re.search(r"Lambda<=([0-9.]+)", out).group(1))
        print(f"q={q} n={n} u={u} v={v}: brute-force growth rate (Aitken-extrapolated Z_K/Z_(K-1), K={K}): {ratio:.7f}   canon3 Lambda: {lam:.8f}")
        assert abs(ratio - lam) < 1e-3 * lam
    print("canon_check.py: OK")
