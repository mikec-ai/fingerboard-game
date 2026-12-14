"""E2 / E3.  Does depth help for CONVEX one-dimensional targets (all kinks of the same sign)?

E2  (positive control of a known construction, Yarotsky 2017, Prop. 2 idea, in integer form)
    q_m(x) = 2^m x - sum_{j=1..m} 2^(j-1) d_j(x),   d_j(x) = dist(x, 2^j Z),
    with the trunk  d_m = 2^(m-1) - |x - 2^(m-1)|,  d_(j-1) = 2^(j-2) - |d_j - 2^(j-2)|
    (m abs units = a fold phase, read out LINEARLY from every layer) is the piecewise-linear
    interpolant of x^2 on the integers of [0, 2^m]: convex, 2^m - 1 kinks, all of size +2.
    So a convex target with n same-sign kinks costs log2(n+1) units: depth helps exponentially.

E3  Exhaustive minimum, in the class
        S_k = { a0 + a1 x + sum_i b_i g_i(x) :  g_i = |g_(i-1) - h_i|, g_0 = x }
    (one trunk of k abs units, linear readout from all layers, all breakpoints at sites 1..n),
    of the number k of units needed for
        convex-exact    : kink +1 at every site 1..n and none elsewhere
        convex-sign     : positive kink at every site 1..n (sizes free), none elsewhere
        sawtooth-exact  : kinks +1,-1,+1,... at sites 1..n, none elsewhere
        sawtooth-sign   : alternating signs, sizes free
    A trunk of k units has at most 2^k - 1 breakpoints, so k >= ceil(log2(n+1)) for all four."""
import sys, itertools
from fractions import Fraction
import numpy as np
from scipy.optimize import linprog

def e2(mmax=12):
    for m in range(1, mmax + 1):
        N = 2 ** m; x2 = np.arange(0, 2 * N + 1, dtype=object)            # doubled coordinates
        d = N - abs(x2 - N)                                                # doubled d_m
        q2 = 2 * N * x2                                                    # 4 * (2^m x) ... keep everything *4
        acc = [d]
        for j in range(m, 1, -1):
            d = 2 ** (j - 1) - abs(d - 2 ** (j - 1)); acc.append(d)        # doubled d_(j-1)
        # q = 2^m x - sum 2^(j-1) d_j ; with doubled x and doubled d:  2q = 2^m x2 - sum 2^(j-1) d2_j
        twoq = N * x2
        for j, dj in zip(range(m, 0, -1), acc): twoq = twoq - 2 ** (j - 1) * dj
        xi = x2[::2] // 2
        assert all(twoq[::2][i] == 2 * xi[i] ** 2 for i in range(len(xi)))                       # = x^2 on integers
        assert all(2 * twoq[1::2][i] == twoq[::2][i] + twoq[::2][i + 1] for i in range(N))       # linear between
        kinks = [(twoq[::2][i + 1] - 2 * twoq[::2][i] + twoq[::2][i - 1]) // 2 for i in range(1, N)]
        assert kinks == [2] * (N - 1)
    print(f'E2 ok: for m = 1..{mmax}, {"{"}m abs units, linear readout{"}"} = interpolant of x^2 on [0,2^m]: '
          f'2^m - 1 kinks, all +2 (convex)')

def trunks(n, k):
    """All trunks with k units whose breakpoints are all at sites 1..n (integer grid, padded)."""
    P = n + 3; X = np.arange(-P, n + 1 + P + 1, dtype=np.int64)
    inside = (X >= 1) & (X <= n)
    out = []
    def rec(g, feats, depth):
        if depth == k: out.append(feats); return
        lo, hi = int(g[inside].min()), int(g[inside].max())
        for h in range(lo, hi + 1):
            hit = (g == h)
            if not hit.any() or (hit & ~inside).any(): continue
            # a hinge strictly between two grid values of a +-1 slope function always hits the grid,
            # so integer h is exhaustive for integer breakpoints; require a genuinely new breakpoint
            ix = np.nonzero(hit)[0]
            if not any((g[i + 1] - g[i]) == (g[i] - g[i - 1]) for i in ix): continue
            # no crossing outside the padded window: g is +-x + const beyond the sites
            if (h - g[0]) * -(g[1] - g[0]) > 0 or (h - g[-1]) * (g[-1] - g[-2]) > 0: continue
            g2 = np.abs(g - h)
            rec(g2, feats + [g2], depth + 1)
    rec(X.copy(), [], 0)
    return X, out

def kinkrows(X, feats, n):
    K = np.array([f[2:] - 2 * f[1:-1] + f[:-2] for f in feats], dtype=float)     # second differences
    xs = X[1:-1]; sel = (xs >= 1) & (xs <= n)
    assert not K[:, ~sel].any()
    return K[:, sel]

def feasible_exact(K, target):
    sol, res, rk, sv = np.linalg.lstsq(K.T, target, rcond=None)
    return np.allclose(K.T @ sol, target, atol=1e-9)

def feasible_sign(K, signs):
    k = K.shape[0]
    A = -(K.T * signs[:, None]); b = -np.ones(len(signs))
    r = linprog(np.zeros(k), A_ub=A, b_ub=b, bounds=[(None, None)] * k, method='highs')
    return r.status == 0

def e3(nmax=15, kmax=5):
    print('E3 minimal number k of abs units (single trunk, linear readout from all layers); "-" = more than', kmax)
    print(' n  lower  convex-exact convex-sign sawtooth-exact sawtooth-sign   #trunks tried')
    for n in range(1, nmax + 1):
        lb = int(np.ceil(np.log2(n + 1)))
        res = {}; tried = 0
        tg = {'cx': np.ones(n), 'sw': np.array([(-1.0) ** i for i in range(n)])}
        for k in range(lb, kmax + 1):
            X, T = trunks(n, k); tried += len(T)
            for feats in T:
                K = kinkrows(X, feats, n)
                if (np.abs(K).sum(axis=0) == 0).any(): continue             # a site with no breakpoint
                for name in ('cx', 'sw'):
                    if name + 'e' not in res and feasible_exact(K, tg[name]): res[name + 'e'] = k
                    if name + 's' not in res and feasible_sign(K, tg[name]): res[name + 's'] = k
                if len(res) == 4: break
            if len(res) == 4: break
        f = lambda key: str(res.get(key, '-'))
        print(f'{n:2d}  {lb:3d}   {f("cxe"):>8s} {f("cxs"):>11s} {f("swe"):>12s} {f("sws"):>13s} {tried:12d}', flush=True)

if __name__ == '__main__':
    e2()
    e3(int(sys.argv[1]) if len(sys.argv) > 1 else 15)
