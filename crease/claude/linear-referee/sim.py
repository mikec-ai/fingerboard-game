"""Referee simulations (independent of the packaged scripts).
Multi-scale random Cantor sets in base b: every retained interval keeps k random children.
Fibres are computed EXACTLY in integers at depth n; box counts at coarser scales by shifting.
"""
import numpy as np, math, sys
rng = np.random.default_rng(20261214)

def cantor(b, k, n):
    pts = np.zeros(1, dtype=np.int64)
    for _ in range(n):
        r = rng.random((len(pts), b))
        ch = np.argpartition(r, k, axis=1)[:, :k]
        pts = (pts[:, None] * b + ch).ravel()
    return np.sort(pts)

def indicator(pts, size):
    a = np.zeros(size, dtype=bool); a[pts] = True; return a

def report(name, logs, b, pred):
    # logs[k] = list of log_b(count at scale b^-k)
    ks = sorted(logs)
    means = [float(np.mean(logs[k])) for k in ks]
    slopes = [means[i+1]-means[i] for i in range(len(means)-1)]
    print(name)
    print("   k           :", ks)
    print("   mean log_b N:", [round(m, 3) for m in means])
    print("   increments  :", [round(s, 3) for s in slopes], " predicted D =", pred)

def shared_offset(b=32, k=16, n=5, samples=300, sets=3):
    """observe (X+Z, Y+Z), target Z; s=0.8 each -> D=0.4"""
    logs = {j: [] for j in range(1, n+1)}
    for _ in range(sets):
        E = [cantor(b, k, n) for _ in range(3)]
        size = 2 * b**n
        I1, I2 = indicator(E[0], size), indicator(E[1], size)
        for _ in range(samples):
            x, y, z = (rng.choice(e) for e in E)
            y1, y2 = x+z, y+z
            c = E[2]
            c = c[(c <= y1) & (c <= y2)]
            c = c[I1[y1-c] & I2[y2-c]]
            assert z in c
            for j in range(1, n+1):
                logs[j].append(math.log(len(np.unique(c // b**(n-j))), b))
    report(f"shared offset, base {b}, {k} children, depth {n}", logs, b, 0.4)

def overlap(b=32, ks=(8, 8, 16, 16), n=5, samples=120, sets=2, target=1):
    """observe (X1+X2, X1+X3+X4); s=(0.6,0.6,0.8,0.8).
    target 1: X1 -> D=0.2 (J={1,2}); naive min(total excess, rank)=0.8.
    target 3: X3 -> D=0.8."""
    logs = {j: [] for j in range(1, n+1)}
    for _ in range(sets):
        E = [cantor(b, kk, n) for kk in ks]
        size = 3 * b**n
        I2, I4 = indicator(E[1], size), indicator(E[3], size)
        for _ in range(samples):
            x = [rng.choice(e) for e in E]
            y1, y2 = x[0]+x[1], x[0]+x[2]+x[3]
            c = E[0]; c = c[c <= min(y1, y2)]
            c = c[I2[y1-c]]
            good1 = []; t3 = []
            for x1 in c:
                w = y2 - x1
                e3 = E[2][E[2] <= w]
                e3 = e3[I4[w-e3]]
                if len(e3):
                    good1.append(x1); t3.append(e3)
            assert x[0] in good1
            vals = np.array(good1) if target == 1 else np.unique(np.concatenate(t3))
            for j in range(1, n+1):
                logs[j].append(math.log(len(np.unique(vals // b**(n-j))), b))
    report(f"overlap example analogue s=(.6,.6,.8,.8), target X{target}, base {b}, depth {n}",
           logs, b, 0.2 if target == 1 else 0.8)

def deterministic_control(b=32, k=16):
    """NEGATIVE CONTROL: all three inputs uniform on the SAME deterministic digit set {0..k-1}
    (dimension 0.8 each, no Fourier decay).  No carries, so the fibre of Z given (X+Z,Y+Z) is a
    product over digits; exact typical exponent = E log(#c) / log b."""
    tot = 0.0
    for a in range(k):
        for bb in range(k):
            for c in range(k):
                u, v = a+c, bb+c
                lo, hi = max(0, u-(k-1), v-(k-1)), min(k-1, u, v)
                tot += math.log(hi-lo+1)
    print("deterministic digit control: typical fibre exponent =",
          round(tot/k**3/math.log(b), 4), "(formula would say 0.4)")

def single_scale(N, s, trials=400):
    """Exact exponents (0.6,0.6,0.9,0.9) in Z_N with one-scale random sets; target X1."""
    E = [rng.choice(N, size=int(round(N**si)), replace=False) for si in s]
    I2 = indicator(E[1], N)
    f3 = np.fft.rfft(indicator(E[2], N).astype(np.float64))
    f4 = np.fft.rfft(indicator(E[3], N).astype(np.float64))
    S34 = np.fft.irfft(f3*f4, N) > 0.5
    out = []
    for _ in range(trials):
        x = [rng.choice(e) for e in E]
        y1, y2 = (x[0]+x[1]) % N, (x[0]+x[2]+x[3]) % N
        c = E[0]
        out.append(int(np.sum(I2[(y1-c) % N] & S34[(y2-c) % N])))
    return float(np.mean(out)), float(np.mean(S34))

if __name__ == "__main__":
    deterministic_control()
    shared_offset()
    overlap(target=1)
    overlap(target=3, samples=40, sets=1)
    print("single-scale Z_N model, s=(.6,.6,.9,.9), target X1: mean size-biased fibre count vs 1+N^0.2")
    for e in (14, 16, 18, 20, 22):
        N = 2**e
        m, cov = single_scale(N, (0.6, 0.6, 0.9, 0.9))
        print(f"   N=2^{e}: mean count {m:.2f}   1+N^0.2 = {1+N**0.2:.2f}   N^0.8(naive) = {N**0.8:.0f}   density of E3+E4 = {cov:.3f}")
