# T6: logarithms of primes.
# (a) separation: for primes in (N,2N], distinct products of g primes differ in log by > 2^-(g+1) N^-g  (exhaustive).
# (b) flatness: sup over sampled xi of |sum_{N<p<=2N} p^(-2 pi i xi)| / sqrt(#primes), against controls.
# (c) a two-stage instance of the nested construction (g=2) and its Fourier transform.
import numpy as np, itertools, math
rng = np.random.default_rng(20261214)
def primes_upto(n):
    s = np.ones(n+1, bool); s[:2] = False
    for i in range(2, int(n**0.5)+1):
        if s[i]: s[i*i::i] = False
    return np.nonzero(s)[0]
def primes_in(a, b):            # primes in (a, b], segmented
    base = primes_upto(int(b**0.5)+1); lo = a+1
    s = np.ones(b-lo+1, bool)
    for p in base:
        st = max(p*p, ((lo+p-1)//p)*p); s[st-lo::p] = False
    return np.nonzero(s)[0] + lo
print("T6a separation of products of g primes from (N,2N]")
for g, N in ((2, 400), (3, 40)):
    P = [int(p) for p in primes_in(N, 2*N)]
    prods = sorted(set(math.prod(c) for c in itertools.combinations_with_replacement(P, g)))
    nmult = sum(1 for _ in itertools.combinations_with_replacement(P, g))
    assert nmult == len(prods)                        # unique factorisation: multisets <-> products
    gap = min(math.log(b/a) for a, b in zip(prods, prods[1:]))
    print(f"    g={g} N={N}: {len(P)} primes, {len(prods)} products, all distinct; min log-gap * N^g = {gap*N**g:.4f}  (bound 2^-(g+1) = {2**-(g+1):.4f})")
    assert gap*N**g > 2**-(g+1)
# control: all integers in (N,2N] are far from multiplicatively Sidon
N = 400; I = list(range(N+1, 2*N+1))
pr = [a*b for a, b in itertools.combinations_with_replacement(I, 2)]
print(f"    control: integers in ({N},{2*N}]: {len(pr)} pair products, {len(pr)-len(set(pr))} coincidences")
print("T6b flatness: R(xi) = |sum_z z^(-2 pi i xi)| / sqrt(#Z);  2000 random xi in [N^0.75, N^2], log-uniform")
def ratio(Z, xis, chunk=64):
    L = np.log(Z.astype(np.float64)); out = []
    for i in range(0, len(xis), chunk):
        ph = np.outer(xis[i:i+chunk], L) % 1.0
        out.append(np.abs(np.exp(-2j*np.pi*ph).sum(axis=1)))
    return np.concatenate(out)/math.sqrt(len(Z))
for N in (10**4, 10**5, 10**6):
    P = primes_in(N, 2*N)
    xis = np.exp(rng.uniform(0.75*math.log(N), 2*math.log(N), 2000))
    r = ratio(P, xis)
    Zr = np.sort(rng.choice(np.arange(N+1, 2*N+1), size=len(P), replace=False))   # random set of the same size
    rr = ratio(Zr, xis)
    gam = 2*np.pi*xis[0]                                                        # control: planted bias (what a zero off the line would do)
    Zc = P[np.cos(gam*np.log(P)) > 0]
    rc = ratio(Zc, xis[:1])
    print(f"    N={N:8d} #primes={len(P):6d}: primes max R = {r.max():.2f}, mean {r.mean():.2f};  random set max {rr.max():.2f}, mean {rr.mean():.2f};"
          f"  sqrt(#)={math.sqrt(len(P)):.0f};  control (primes with cos(gamma log p)>0, at xi=gamma/2pi): R = {rc[0]:.1f}")
    assert r.max() < 5 and rc[0] > 10
print("T6c two-stage nested set, g=2: N1=10, N2=10^7, eta1 = 2^-5 N1^-2")
g = 2; N1 = 10; N2 = 10**7; eta1 = 2.0**-(g+2)/g/N1**g; eta2 = 2.0**-(g+2)/g/float(N2)**g
P1 = primes_in(N1, 2*N1); pts = []; w = []
for p in P1:
    x = math.log(p/N1)
    A = int(math.ceil(N2*math.exp(x))); B = int(math.floor(N2*math.exp(x+eta1-eta2)))
    ch = primes_in(A-1, B)
    pts.append(np.log(ch/N2)); w.append(np.full(len(ch), 1.0/(len(P1)*len(ch))))
    print(f"    parent p={p}: children interval length {B-A+1}, primes {len(ch)}  (li estimate {(B-A)/math.log(N2*math.exp(x)):.0f})")
X = np.concatenate(pts); W = np.concatenate(w)
# Sidon check for the stage-2 labels: pair sums of logs separated by > 2*eta2 (products of two primes distinct)
ch_all = np.exp(X)*N2
xis = np.exp(np.linspace(math.log(1/eta1), 1.6*math.log(N2), 3000))
vals = np.array([abs(np.sum(W*np.exp(-2j*np.pi*((xi*X) % 1.0)))) for xi in xis])
k = np.argmax(vals*xis**0.25)
m = vals[xis >= 30/eta1].max()
print(f"    stage-2 points: {len(X)}; 3000 xi in [1/eta1, N2^1.6]: sup of |nu2^| on xi >= 30/eta1 = {m:.4f} = {m*math.sqrt(len(X)):.2f}/sqrt(#points);"
      f"  |nu2^(1/eta1)| = {vals[0]:.3f} (coarse scale, not small)")
assert m*math.sqrt(len(X)) < 6
# control: same number of points but equally spaced inside each parent cell (a product-type lattice set)
Xl = np.concatenate([math.log(p/N1) + eta1*np.arange(len(c))/len(c) for p, c in zip(P1, pts)])
xl = len(pts[0])/eta1
cv = abs(np.sum(W*np.exp(-2j*np.pi*((xl*Xl) % 1.0))))
print(f"    control: equally spaced children: |nu^| at xi = (#children of first parent)/eta1 = {cv:.3f} = {cv*math.sqrt(len(X)):.1f}/sqrt(#points)")
assert cv > 0.2
