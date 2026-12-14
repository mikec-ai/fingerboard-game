"""T3. d = 3: exact second moment of mu^(x e_1) for the construction of Theorem A with spline order k.
Identity (martingale orthogonality):  E|mu^(xi)|^2 = |U_0^(xi)|^{2k} + sum_n q^n V(xi/M^{n+1}) |U_{n+1}^(xi)|^{2k},
  q = E sum_c w_c^2,   V(eta) = E|sum_c w_c e(-eta.c)|^2 - |g^(eta)|^2 .
Along a coordinate axis |U_n^(x e_1)| = |sinc(x/M^n)|, so for k = 1 the n = 0 term alone is ~ x^-2: the natural measure
on a cube construction has axis decay |x|^-1 however large its dimension.  Order k = 2 removes this.
Everything is computed exactly (FFT correlations over all integer translates), no sampling."""
import numpy as np, math, sys
rng = np.random.default_rng(3)
M, d = 16, 3
dens = 0.75
Dmask = rng.random((M, M, M)) < dens
L = int(Dmask.sum())

def setup(k):
    one = np.ones(M) / M; g1 = one.copy()
    for _ in range(k - 1): g1 = np.convolve(g1, one)
    n1 = len(g1)                       # k(M-1)+1
    N = n1 + M                         # room for all translates t in [-(M-1), k(M-1)]
    g = g1[:, None, None] * g1[None, :, None] * g1[None, None, :]
    FD = np.fft.fftn(Dmask, s=(N, N, N))
    def corr(h):                       # (1_D star h)(t) = sum_p h(p+t)
        return np.fft.ifftn(np.fft.fftn(h, s=(N, N, N)) * np.conj(FD))
    den = corr(g).real
    live = den > 1e-13
    q = float((corr(g * g).real[live] / den[live]).sum() / L)
    c1 = np.arange(n1)
    def V(eta):
        ph = np.exp(-2j * np.pi * eta * c1)
        num = corr(g * ph[:, None, None])
        second = float((np.abs(num[live]) ** 2 / den[live]).sum() / L)
        ghat = abs((g1 * ph).sum())
        return second - ghat ** 2
    return q, V

def sinc(x): return abs(np.sinc(x))    # numpy sinc = sin(pi x)/(pi x)

for k in (1, 2):
    q, V = setup(k)
    t = math.log(1 / q) / math.log(M)
    print(f"T3: d=3, M={M}, L={L} (log L/log M = {math.log(L)/math.log(M):.3f}), k={k}: exact q={q:.3e}, t=log(1/q)/log M={t:.3f}, bound (k+1)^d/L={(k+1)**d/L:.3e}")
    xs = []; vals = []
    for j in range(1, 5):
        best = 0; bx = None
        cand = [M * (math.floor(u * M ** (j - 1)) + 0.5) for u in (1.5, 2.5, 5.5, 11.5)] + list(rng.uniform(M ** j, M ** (j + 1), 12))
        for x in cand:
            tot = sinc(x) ** (2 * k)
            for n in range(0, 9):
                tot += q ** n * V(x / M ** (n + 1)) * sinc(x / M ** (n + 1)) ** (2 * k)
            if tot > best: best, bx = tot, x
        xs.append(M ** j); vals.append(best)
        print(f"   band j={j}: max E|mu^(x e1)|^2 = {best:.3e} at x={bx:.1f}")
    sl = -np.polyfit(np.log(xs), np.log(vals), 1)[0]
    print(f"   fitted exponent of E|mu^|^2 along the axis: {sl:.3f}   (k=1 prediction min(2,t)={min(2,t):.3f}; order-k prediction min(2k,t)={min(2*k,t):.3f})")
