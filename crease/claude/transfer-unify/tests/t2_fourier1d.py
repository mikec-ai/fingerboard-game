"""T2. 1D simulation of Theorem A, k = 1 (size-biased truncated translates).
(a) D = 5*{0,1,3,4}, M = 21: exhaustive check that level-n intervals carry no 3-AP unless all three points are in one
    interval; control: unscaled digits {0,1,3,4}.
(b) random digits, M = 16: per level, S_n against q^n and sup over all grid frequencies of |A_n| against the proved
    envelope sqrt(S_n log P_{n+1}); controls: one shared translate per level, and uniform (not size-biased) translates,
    whose mean at frequencies M^j does not vanish."""
import numpy as np, math
rng = np.random.default_rng(7)

def build(D, M, n, mode="biased"):
    D = np.array(sorted(D)); L = len(D); R = D.max() + 1
    ts = np.arange(-D.max(), M - D.min())             # exactly the translates with (D+t) meeting [0,M)
    sizes = np.array([np.sum((D + t >= 0) & (D + t < M)) for t in ts])
    pb = sizes / sizes.sum()
    pos = np.array([0], dtype=np.int64); mass = np.array([1.0])
    for lev in range(n):
        if mode == "shared":
            tt = np.full(len(pos), rng.choice(ts, p=pb))
        elif mode == "uniform":
            tt = rng.choice(ts, size=len(pos))
        else:
            tt = rng.choice(ts, size=len(pos), p=pb)
        newp = []; newm = []
        for d in D:
            c = d + tt; ok = (c >= 0) & (c < M)
            newp.append((pos * M + c)[ok]); newm.append(ok)
        cnt = sum(m.astype(int) for m in newm)
        for i, d in enumerate(D):
            ok = newm[i]; newm[i] = (mass / cnt)[ok]
        pos = np.concatenate(newp); mass = np.concatenate(newm)
    return pos, mass

def ap_free(pos):
    """no x1+x3=2x2 with x_i in [a_i,a_i+1], intervals not all equal  <=>  a1+a3-2a2 not in [-2,2]"""
    a = np.sort(pos); s = a[:, None] + a[None, :]
    bad = 0
    for a2 in a:
        m = np.abs(s - 2 * a2) <= 2
        # all-equal triple contributes exactly one entry (a1=a3=a2)
        bad += int(m.sum()) - 1
    return bad

M, n = 21, 4
D = [0, 5, 15, 20]
pos, mass = build(D, M, n)
print(f"T2(a): {len(pos)} level-{n} intervals; split 3-AP violations = {ap_free(pos)}")
pos0, _ = build([0, 1, 3, 4], M, n)
print(f"T2(a) control, digits {{0,1,3,4}} unscaled: violations = {ap_free(pos0)}")

def increments(D, M, n, mode):
    """per level: S_n = sum of squared masses and sup_xi |A_n(xi)| over all P_{n+1} grid frequencies,
    A_n = nu_{n+1}^ - nu_n^ * G^  (exact, via FFT on the level-(n+1) grid)."""
    D = np.array(sorted(D)); R = D.max() + 1
    ts = np.arange(-D.max(), M - D.min())
    sizes = np.array([np.sum((D + t >= 0) & (D + t < M)) for t in ts]); pb = sizes / sizes.sum()
    pos = np.array([0], dtype=np.int64); mass = np.array([1.0]); out = []
    for lev in range(n):
        if mode == "shared": tt = np.full(len(pos), rng.choice(ts, p=pb))
        elif mode == "uniform": tt = rng.choice(ts, size=len(pos))
        else: tt = rng.choice(ts, size=len(pos), p=pb)
        C = D[None, :] + tt[:, None]; ok = (C >= 0) & (C < M); cnt = ok.sum(axis=1)
        Q = M ** (lev + 1); v = np.zeros(Q)
        np.add.at(v, (pos[:, None] * M + C)[ok], (mass / cnt)[:, None].repeat(len(D), 1)[ok])
        base = np.zeros(Q); np.add.at(base, (pos[:, None] * M + np.arange(M)[None, :]).ravel(), np.repeat(mass / M, M))
        A = np.abs(np.fft.fft(v - base)).max()
        out.append((float((mass ** 2).sum()), A, Q))
        newpos = (pos[:, None] * M + C)[ok]; mass = (mass / cnt)[:, None].repeat(len(D), 1)[ok]; pos = newpos
    return out

M, n = 16, 5
D = sorted(rng.choice(M, size=7, replace=False).tolist()); L = len(D); R = max(D) + 1
q = (M + max(D) - min(D)) / (L * M); t = math.log(1 / q) / math.log(M)
print(f"T2(b): random digits D={D}, M={M}: q={q:.4f}, guaranteed t=log(1/q)/log M={t:.3f}, log L/log M={math.log(L)/math.log(M):.3f}")
runs = {m: [increments(D, M, n, m) for _ in range(40 if m == 'biased' else 8)] for m in ("biased", "shared", "uniform")}
worst = 0
for lev in range(n):
    S = np.mean([r[lev][0] for r in runs["biased"]]); Q = M ** (lev + 1)
    rat = max(r[lev][1] / math.sqrt(r[lev][0] * math.log(Q)) for r in runs["biased"]); worst = max(worst, rat)
    A = {m: np.mean([r[lev][1] for r in runs[m]]) for m in runs}
    print(f"  level {lev}: mean S_n={S:.3e} (q^n={q**lev:.3e});  sup|A_n|: biased {A['biased']:.4f}, shared-translate {A['shared']:.4f}, uniform-t {A['uniform']:.4f};  max sup|A_n|/sqrt(S_n log Q) = {rat:.2f} (proved <= 8 eventually)")
def fit(m):
    y = [np.mean([r[l][1] for r in runs[m]]) / math.sqrt(math.log(M ** (l + 1))) for l in range(1, n)]
    return -np.polyfit(np.arange(1, n) * math.log(M), np.log(y), 1)[0]
print(f"  decay exponent of sup|A_n|/sqrt(log Q) in P_n: biased {fit('biased'):.3f} (theory t/2={t/2:.3f}); shared {fit('shared'):.3f}")
# the uniform-t control fails through its mean: E nu^(M^j) = prod_i m(M^-i) != 0, m = transform of the non-uniform mean mask
def at_powers(mode, reps=8):
    acc = np.zeros(n - 1, dtype=complex)
    for _ in range(reps):
        pos, mass = build(D, M, n, mode); P = M ** n
        v = np.zeros(P); np.add.at(v, pos, mass); F = np.fft.fft(v)
        acc += np.array([F[M ** j] for j in range(1, n)])
    return np.abs(acc / reps)
print("  |mean of nu_n^(M^j)|, j=1..%d: biased %s ; uniform-t %s" % (n - 1, np.round(at_powers('biased'), 4), np.round(at_powers('uniform'), 4)))
mc = np.array([[float((build(D, M, j)[1] ** 2).sum()) for j in (1, 2, 3)] for _ in range(4000)])
print("  Monte Carlo (4000 runs) E S_n, n=1,2,3: %s +- %s ; q^n: %s" % (np.round(mc.mean(0), 4), np.round(mc.std(0) / math.sqrt(4000), 4), np.round([q, q**2, q**3], 4)))
