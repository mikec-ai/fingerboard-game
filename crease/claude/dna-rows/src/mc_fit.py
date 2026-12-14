"""Aggregate Monte Carlo output (lines: q L n seed sumT sumT2) and extrapolate E[T*]/L to L = infinity.
Model: m(L) = c + a * L^(-p).  We report weighted least-squares fits for several fixed p and the
best free p, using only L >= Lmin.  Also a one-sided *statistical* bound valid for the limit:
(E[T*_L] + q - 1)/L >= c for every L (subadditivity), combined with McDiarmid for the sample mean."""
import sys, math, collections
import numpy as np
def load(path):
    agg = collections.defaultdict(lambda: [0, 0.0, 0.0])
    for line in open(path):
        t = line.split()
        if len(t) != 6: continue
        q, L, n = int(t[0]), int(t[1]), int(t[2]); a = agg[(q, L)]; a[0] += n; a[1] += float(t[4]); a[2] += float(t[5])
    out = collections.defaultdict(list)
    for (q, L), (n, s, s2) in sorted(agg.items()):
        m = s / n; var = max(s2 / n - m * m, 0.0) * n / max(n - 1, 1)
        out[q].append((L, n, m / L, math.sqrt(var / n) / L, math.sqrt(var)))
    return out
def fit(Ls, ms, ses, p):
    X = np.stack([np.ones_like(Ls), Ls ** (-p)], axis=1); W = 1 / ses ** 2
    A = X.T @ (X * W[:, None]); b = X.T @ (W * ms); beta = np.linalg.solve(A, b); cov = np.linalg.inv(A)
    chi2 = float(((ms - X @ beta) ** 2 * W).sum())
    return beta[0], math.sqrt(cov[0, 0]), beta[1], chi2
if __name__ == "__main__":
    data = load(sys.argv[1]); Lmin = int(sys.argv[2]) if len(sys.argv) > 2 else 300
    for q, rows in data.items():
        print(f"q={q}")
        for L, n, m, se, sd in rows: print(f"   L={L:7d} n={n:7d}  E[T*]/L = {m:.5f} +- {se:.5f}   sd(T*) = {sd:.2f} = {sd/math.sqrt(L):.3f}*sqrt(L)")
        rr = [r for r in rows if r[0] >= Lmin]
        if len(rr) >= 3:
            Ls = np.array([r[0] for r in rr], float); ms = np.array([r[2] for r in rr]); ses = np.array([r[3] for r in rr])
            for p in (0.5, 2/3, 0.75, 1.0):
                c, sc, a, chi2 = fit(Ls, ms, ses, p); print(f"   fit p={p:.3f} (L>={Lmin}): c = {c:.5f} +- {sc:.5f}, a = {a:.3f}, chi2/dof = {chi2:.1f}/{len(rr)-2}")
            best = min(((fit(Ls, ms, ses, p)[3], p) for p in np.arange(0.40, 1.21, 0.01)))
            c, sc, a, chi2 = fit(Ls, ms, ses, best[1]); print(f"   best free p = {best[1]:.2f}: c = {c:.5f} +- {sc:.5f} (chi2 {chi2:.1f}); p within chi2+1: "
                  + str([round(float(p), 2) for p in np.arange(0.40, 1.21, 0.01) if fit(Ls, ms, ses, p)[3] <= best[0] + 1][::max(1, 1)][:1] + [round(float(p), 2) for p in np.arange(0.40, 1.21, 0.01) if fit(Ls, ms, ses, p)[3] <= best[0] + 1][-1:]))
        L, n, m, se, sd = rows[-1]
        # McDiarmid: T* changes by <= 2(q-1) when one symbol changes; mean of n samples: 2Ln symbols, each moves the mean of T*/L by <= 2(q-1)/(nL)
        for conf in (1e-6, 1e-12):
            t = 2 * (q - 1) * math.sqrt(math.log(1 / conf) / (n * L))   # exp(-2 t^2 / (2Ln * (2(q-1)/(nL))^2)) = conf
            print(f"   statistical one-sided bound (largest L={L}): lim E[T*]/L <= {m + (q-1)/L + t:.5f} with failure probability <= {conf:g} (assuming ideal random bits)")
