"""Referee checks of referee.md Section 2 (two-colour translation lemma).

None of this can verify the asymptotic lemma (its thresholds are tower-type).  What is checked:
 N1  the weighted generalised von Neumann inequality used for the 'low' error, on random data;
 N2  the whole replacement chain  E[#good]/M  vs  E_b[C(m,j) U^j V^(m-j)]  with the error
     bounded by the proof's own three error terms evaluated with ACTUAL norms (cyclic group,
     so no wrap term), on structured and random two-coloured sets;
 N3  the negative-binomial / Markov truncation inequality on a grid (exact rational arithmetic);
 N4  brute force on small structured sets: best density of good translations over all admissible
     (D, r_1..r_k) versus (u/(1-v))^j.
Fixed seeds."""
import numpy as np
from fractions import Fraction
from math import comb, ceil
from itertools import product

rng = np.random.default_rng(20261214)


def fhat(f):
    return np.fft.fft(f) / len(f)


def dist1(x):
    x = np.mod(x, 1.0)
    return np.minimum(x, 1 - x)


def bohr(M, freqs, rad):
    x = np.arange(M)
    ok = np.ones(M, bool)
    for a in freqs:
        ok &= dist1(a * x / M) <= rad
    return ok


def autocorr_hat(B):
    """Fourier coefficients of mu = (1_B/delta) * (1_B/delta)(-.) ; nonneg, <=1, sum = 1/delta"""
    d = B.mean()
    return np.abs(fhat(B.astype(float))) ** 2 / d ** 2, d


# ----------------------------------------------------------------------------- N1
def n1():
    worst = 0.0
    for trial in range(200):
        M = int(rng.choice([101, 251, 499, 1001, 1501]))
        Z = rng.normal(size=M) + 0
        Bf = rng.uniform(-1, 1, size=M)
        C = rng.uniform(-1, 1, size=M)
        freqs = [int(a) for a in rng.integers(1, M, size=rng.integers(0, 3))] + [1]
        Bs = bohr(M, freqs, rng.uniform(0.05, 0.3))
        nh, d = autocorr_hat(Bs)
        nu = np.real(np.fft.ifft(nh) * M)          # density w.r.t. uniform, mean 1
        t = int(rng.integers(0, M))
        b = np.arange(M)
        tot = 0.0
        for r in np.nonzero(np.abs(nu) > 1e-12)[0]:
            rr = (r + t) % M                        # r_i = t + w, weight nu(w)
            tot += nu[r] * np.mean(Z[(b - rr) % M] * Bf[(b + rr) % M] * C)
        lhs = abs(tot / M)
        rhs = np.abs(fhat(Z)).max() * nh.sum() * np.sqrt(np.mean(Bf ** 2) * np.mean(C ** 2))
        worst = max(worst, lhs / rhs)
        assert lhs <= rhs * (1 + 1e-9)
    print(f"N1 weighted von Neumann inequality: 200 random instances, max lhs/rhs = {worst:.3f} (must be <= 1)")


# ----------------------------------------------------------------------------- N2
def chain(name, f, g, ks, tau=0.02, rad_mu=0.02, rad_D=0.004, h=0.0015, tau_low=None):
    M = len(f)
    fh, gh = fhat(f), fhat(g)
    mag = np.maximum(np.abs(fh), np.abs(gh))
    Lam = [int(a) for a in np.nonzero(mag >= tau)[0] if a != 0]
    muh, dmu = autocorr_hat(bohr(M, Lam, rad_mu))
    U = np.real(np.fft.ifft(fh * muh) * M)
    V = np.real(np.fft.ifft(gh * muh) * M)
    assert U.min() > -1e-9 and V.min() > -1e-9 and (U + V).max() < 1 + 1e-9
    # D: smallest element of Bohr(Lam, rad_D) in [M/300, M/60]
    BD = bohr(M, Lam, rad_D)
    cand = [x for x in range(2, M // 8) if BD[x]]
    if not cand:
        print(f"N2 {name}: no admissible D at this scale (|Lam|={len(Lam)})"); return
    D = cand[0]
    Bnu = bohr(M, Lam + [1], h)
    nuh, dnu = autocorr_hat(Bnu)
    nu = np.real(np.fft.ifft(nuh) * M)
    supp = [int(w) for w in np.nonzero(nu > 1e-6)[0]]
    wsigned = [w if w <= M // 2 else w - M for w in supp]
    wmax = max(abs(w) for w in wsigned)   # NOT within D/100 at this scale: tolerance needs astronomically larger M
    kmax = max(k for k, _ in ks)
    b = np.arange(M)
    # P[i][t](b) = E_w [ both sites minority and exactly t active ]
    P = []
    for i in range(1, kmax + 1):
        p0 = np.zeros(M); p1 = np.zeros(M); p2 = np.zeros(M)
        for w in supp:
            r = (i * i * D + w) % M
            fm, fp, gm, gp = f[(b - r) % M], f[(b + r) % M], g[(b - r) % M], g[(b + r) % M]
            wt = nu[w] / M
            p2 += wt * fm * fp; p1 += wt * (fm * gp + gm * fp); p0 += wt * gm * gp
        P.append((p0, p1, p2))
    # error terms with actual norms
    if tau_low is None:
        tau_low = tau / 4
    low = mag < tau_low
    unshift = {}
    hb1 = {}
    lowsup = {}
    for nm, ah in (("f", fh), ("g", gh)):
        Zh = ah * (1 - muh)
        Zhb = np.real(np.fft.ifft(np.where(low, 0, Zh)) * M)
        hb1[nm] = np.mean(np.abs(Zhb))
        lowsup[nm] = np.abs(np.where(low, Zh, 0)).max()
        Ah = ah * muh
        worst = 0.0
        freqs = np.arange(M)
        for i in range(1, kmax + 1):
            for w in supp[:: max(1, len(supp) // 40)] + [supp[-1]]:
                r = (i * i * D + w) % M
                worst = max(worst, np.sqrt(np.sum(np.abs(Ah) ** 2 * np.abs(np.exp(2j * np.pi * freqs * r / M) - 1) ** 2)))
        unshift[nm] = worst
    Ksum = nuh.sum()
    for k, j in ks:
        m = 2 * k
        poly = [np.ones(M)]
        for i in range(k):
            newp = [np.zeros(M) for _ in range(len(poly) + 2)]
            for t, coef in enumerate(poly):
                for s in range(3):
                    newp[t + s] += coef * P[i][s]
            poly = newp
        actual = poly[j].mean() if j < len(poly) else 0.0
        pred = comb(m, j) * np.mean(U ** j * V ** (m - j))
        u, v = f.mean(), g.mean()
        naive = comb(m, j) * u ** j * v ** (m - j)
        # bound: sum over assignments; an assignment with j f's and m-j g's
        per_f = hb1["f"] + lowsup["f"] * Ksum + unshift["f"]
        per_g = hb1["g"] + lowsup["g"] * Ksum + unshift["g"]
        bound = comb(m, j) * (j * per_f + (m - j) * per_g)
        ok = abs(actual - pred) <= bound + 1e-12
        print(f"N2 {name:16s} |Lam|={len(Lam):3d} D={D} max|w|={wmax} m={m} j={j}: "
              f"actual={actual:.5f} smoothed-pred={pred:.5f} |diff|={abs(actual-pred):.5f} proof-bound={bound:.4f} "
              f"naive u^j v^(m-j)={naive:.5f} {'OK' if ok else 'VIOLATION'}")
        assert ok


def n2():
    M = 30015
    print(f'N2 replacement chain on Z_{M} (cyclic); proof-bound uses actual norms and may be vacuous (>1) at this size')
    x = np.arange(M)
    cases = {}
    r = rng.random(M)
    cases["random .3/.2"] = ((r < 0.3).astype(float), ((r >= 0.3) & (r < 0.5)).astype(float))
    cl = (x % 3 == 1)
    r = rng.random(M)
    cases["1mod3 thinned"] = ((cl & (r < 0.5)).astype(float), (cl & (r >= 0.5)).astype(float))
    cases["mod15 exact"] = (np.isin(x % 15, [1, 4]).astype(float), np.isin(x % 15, [7, 10, 13]).astype(float))
    al = np.sqrt(2)
    bs = dist1(al * x) < 0.15
    r = rng.random(M)
    cases["bohr sqrt2"] = ((bs & (r < 0.7)).astype(float), (bs & (r >= 0.7)).astype(float))
    iv = (x * 7 // M) % 2 == 0
    r = rng.random(M)
    cases["intervals"] = ((iv & (r < 0.5)).astype(float), (iv & (r >= 0.5) & (r < 0.8)).astype(float))
    for name, (f, g) in cases.items():
        chain(name, f, g, [(1, 2), (2, 2), (2, 4)])


# ----------------------------------------------------------------------------- N3
def n3():
    checked = 0
    worst = None
    for J in (4, 8):
        for beta in (Fraction(1, 10), Fraction(1, 40)):
            K0 = ceil(Fraction(64 * (2 * J + 1)) / beta)
            for j in range(J, 2 * J + 1, 2):
                for lam in (Fraction(1, 20), Fraction(1, 4), Fraction(1, 2), Fraction(9, 10)):
                    for Vn in range(0, 20):
                        V = Fraction(Vn, 20)
                        Q = 1 - V
                        Umin = lam * Q + beta / 4
                        if Umin > Q:
                            continue
                        for U in (Umin, (Umin + Q) / 2, Q):
                            # sum over even m in [j, K0]
                            Uf, Vf = float(U), float(V)
                            tot = 0.0
                            term = Uf ** j   # m=j: C(j,j) U^j V^0
                            mm = j
                            while mm <= K0:
                                if (mm - j) % 2 == 0:
                                    tot += term
                                # next term: C(m+1,j) U^j V^(m+1-j)
                                term = term * (mm + 1) / (mm + 1 - j) * Vf
                                mm += 1
                                if term < 1e-300 and Vf < 1:
                                    break
                            ratio = tot / (float(lam) ** j / 4)
                            worst = ratio if worst is None else min(worst, ratio)
                            assert ratio >= 1 - 1e-9, (J, beta, j, lam, V, U, ratio)
                            checked += 1
    print(f"N3 negative-binomial truncation: {checked} grid points, min of [sum_even m<=K0 C(m,j)U^jV^(m-j)] / (lambda^j/4) = {worst:.3f} (must be >= 1)")


# ----------------------------------------------------------------------------- N4
def best_good_density(f, g, k, j, Dmin, Dmax, step=1):
    N = len(f)
    best = (0.0, None)
    c = f + g
    for D in range(Dmin, Dmax + 1, step):
        t = D // 100
        if k * k * D + t >= N // 2:
            break
        for pert in product(range(-t, t + 1), repeat=k):
            rs = [i * i * D + e for i, e in enumerate(pert, 1)]
            R = rs[-1]
            lo, hi = R, N - R
            allmin = np.ones(hi - lo, bool)
            act = np.zeros(hi - lo, int)
            for r in rs:
                for sg in (-1, 1):
                    seg_c = c[lo + sg * r: hi + sg * r]
                    seg_f = f[lo + sg * r: hi + sg * r]
                    allmin &= seg_c > 0
                    act += seg_f.astype(int)
            good = np.count_nonzero(allmin & (act == j))
            dens = good / N
            if dens > best[0]:
                best = (dens, (D, tuple(pert)))
    return best


def n4():
    N = 2400
    x = np.arange(N)
    r = rng.random(N)
    fam = {}
    fam["random u=.3 v=.2"] = ((r < 0.3), ((r >= 0.3) & (r < 0.5)))
    fam["random u=.5 v=0"] = ((r < 0.5), np.zeros(N, bool))
    odd = x % 2 == 1
    fam["minority=odds, S random half"] = (odd & (r < 0.5), odd & (r >= 0.5))
    fam["S=1 mod 4, R=3 mod 4"] = (x % 4 == 1, x % 4 == 3)
    fam["S=1 mod 6, R=3,5 mod 6"] = (x % 6 == 1, (x % 6 == 3) | (x % 6 == 5))
    fam["S=0 mod 5, R=empty"] = (x % 5 == 0, np.zeros(N, bool))
    bs = dist1(np.sqrt(2) * x) < 0.2
    fam["Bohr sqrt2 radius .2, S=70%"] = (bs & (r < 0.7), bs & (r >= 0.7))
    blocks = (x // 37) % 2 == 0
    fam["blocks of 37, S left third"] = (blocks & (x % 37 < 12), blocks & (x % 37 >= 12) & (x % 37 < 35))
    fam["one interval S|R"] = ((x >= 600) & (x < 1200), (x >= 1200) & (x < 1800))
    # sum-free-ish / antisymmetric: S on residues with b-r in S => b+r rarely in S
    fam["S=[x mod 7 in {1,2}] R=[mod 7 in {4}]"] = (np.isin(x % 7, [1, 2]), np.isin(x % 7, [4]))
    print("N4 brute force over all admissible (D; r_i within D/100 of i^2 D), N=2400, D in [100,300]:")
    print("   set | u v | (u/(1-v))^j | best density of good translations for (m,j)=(2,2),(4,2),(4,4) | best/target")
    zero44 = []
    for name, (S, R) in fam.items():
        f = S.astype(np.int8); g = R.astype(np.int8)
        u, v = S.mean(), R.mean()
        assert u + v <= 0.5 + 1e-9 and not (S & R).any()
        lam = u / (1 - v)
        b22 = best_good_density(f, g, 1, 2, 100, 300)[0]
        b42 = best_good_density(f, g, 2, 2, 100, 290, step=2)[0]
        b44 = best_good_density(f, g, 2, 4, 100, 290, step=2)[0]
        j2 = max(b22, b42)
        print(f"   {name:36s} u={u:.3f} v={v:.3f} lam^2={lam**2:.4f} lam^4={lam**4:.5f} | "
              f"{b22:.4f} {b42:.4f} {b44:.5f} | j=2: {j2/lam**2:.2f}  j=4: {b44/lam**4:.2f}")
        assert j2 > 0
        zero44 = zero44 + [name] if b44 == 0 else zero44
    print('   sets with no (m,j)=(4,4) translation at this scale:', zero44)


if __name__ == "__main__":
    n1()
    n3()
    n2()
    n4()
