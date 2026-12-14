"""Referee numerics for referee.md Section 3 (price, integral) and thresholds."""
from math import log2, log, ceil, sqrt, floor
import numpy as np

H = lambda p: 0.0 if p in (0, 1) else -p * log2(p) - (1 - p) * log2(1 - p)


def quad(fn, a, b, n=400000):
    """midpoint rule after u = a + (b-a) t^3 (removes the log singularity at a)"""
    t = (np.arange(n) + 0.5) / n
    u = a + (b - a) * t ** 3
    return float(np.sum(fn(u) * 3 * t ** 2) * (b - a) / n)


print("== integrals ==")
print("int_0^1/2 lg(1/u) du =", round(quad(lambda u: np.log2(1 / u), 0, 0.5), 9), " closed form 1/2+1/(2 ln 2) =", round(0.5 + 1 / (2 * log(2)), 9))
worst = 0
for p in [i / 200 for i in range(1, 101)]:
    val = quad(lambda u: np.log2((1 - p + u) / u), 0, p)
    worst = max(worst, abs(val - H(p)))
print("max_p |int_0^p lg((1-p+u)/u) du - H2(p)| over p=0.005..0.5 (numerical quadrature):", f"{worst:.2e}", "; H2(1/2) =", H(0.5))
print("price a(u,p)=lg((1-p+u)/u) is >=1 on 0<u<=p<=1/2; grid minimum:", min(log2((1 - p + u) / u) for p in [i / 100 for i in range(1, 51)] for u in [p * t / 20 for t in range(1, 21)]))

print("\n== discrete replay of the accounting (ideal batches, no existence question) ==")
# lane of N sites, minority density p; each batch at active density u resolves j*2^d*r sites at
# cost r+k+1+d with the text's parameter rules; below eta the dyadic rule 2^-d, d=floor(lg(P/lg(1/u)))
def replay(Lv, p, J, xi, eta, kcost, rfac=1.0):
    s = floor(log2(Lv)) + 1
    P = Lv - Lv // floor(sqrt(s))
    r = s * s
    u = p
    cost = 0.0   # per site of the lane, in turns
    step = 1e-4 * p
    while u > Lv ** -2:
        if u >= eta:
            a = log2((1 - p + u) / u)
            d = floor(log2((1 - xi) * Lv / (J * a)))
            if d < 1:
                return None
            j = 2 * floor((1 - xi) * Lv / (2 * a * 2 ** d))
            price = (r + kcost + 1 + d) / (r * j * 2 ** d)
        else:
            a0 = log2(1 / u)
            d = floor(log2(P / a0))
            if d < 1:
                price = 1.0
            else:
                price = (r + 1 + d) / (r * 2 ** d)
        du = min(step, u)
        cost += price * du
        u -= du
    cost += u
    return cost * Lv   # coefficient of N/L

for Lv in (10 ** 4, 10 ** 6, 10 ** 9, 10 ** 12, 10 ** 15):
    row = []
    for (J, xi, eta, k) in ((8, 0.05, 0.02, 4), (64, 0.02, 0.005, 32), (1000, 0.01, 0.001, 500), (1000, 0.01, 0.001, 10 ** 9)):
        c = replay(Lv, 0.5, J, xi, eta, k)
        row.append("n/a" if c is None else f"{c:.4f}")
    print(f"L=lg n={Lv:.0e}: coefficient of n/lg n at p=1/2 for (J,xi,eta,k)=(8,.05,.02,4),(64,.02,.005,32),(1000,.01,.001,500),(1000,.01,.001,1e9):", row)
print("(these assume every batch exists; k is the number of setup radii, at most K0/2)")

print("\n== limiting coefficient 1/((1-2/J)(1-xi)) + 2 int_0^eta lg(1/u)du, text's constraints ==")
def tailint(eta):
    return 2 * eta * (log2(1 / eta) + 1 / log(2))

def params(xi, eta):
    beta = eta * (1 - 2 ** (-xi / 8)) / 2
    J = 8
    while True:
        K0 = ceil(64 * (2 * J + 1) / beta)
        if log2(64 * K0 / beta) <= xi * J / 8:
            break
        J += 2 if J < 200 else max(2, (J // 200) * 2)
    coef = 1 / ((1 - 2 / J) * (1 - xi)) + tailint(eta)
    lg_eps = log2(beta) + 2 * J * log2(eta - beta) - log2(128 * K0)
    lg_gamma = lg_eps - log2(100 * K0) - K0            # gamma = eps/(100 K0 2^K0)
    return dict(xi=xi, eta=eta, beta=beta, J=J, K0=K0, coef=coef, lg_inv_eps=-lg_eps, lg_inv_gamma=-lg_gamma)

best = {}
for target in (2.15, 1.7815, 1.5, 1.2214, 1.1, 1.01):
    cand = None
    for xi in [x / 1000 for x in range(2, 100, 1)]:
        for eta in [10 ** (-e / 8) for e in range(3, 60)]:
            if eta >= 0.5:
                continue
            pr = params(xi, eta)
            if pr["coef"] < target and (cand is None or pr["K0"] < cand["K0"]):
                cand = pr
    best[target] = cand
    c = cand
    print(f"target coefficient < {target}: cheapest admissible parameters xi={c['xi']}, eta={c['eta']:.4g}, beta={c['beta']:.3g}, "
          f"J={c['J']}, K0={c['K0']:.3e}, limit coef={c['coef']:.4f}")
    lgig = c["lg_inv_gamma"]
    # best case of the regularity step: band index l=0, tau_0=1: K=ceil(100/gamma)^4, P=ceil(100 K0^2/gamma)^4,
    # q >= 1000 P/zeta, K'=q^5, need 1/M <= tau_1 = gamma/(2(K+K'))
    zeta_lg = -(c["lg_inv_eps"]) - log2(100 * (c["K0"] ** 2 + 1))
    lgP = 4 * (log2(100) + 2 * log2(c["K0"]) + lgig)
    lgq = log2(1000) + lgP - zeta_lg
    lgM = 5 * lgq + lgig + 1
    print(f"    lg(1/eps)={c['lg_inv_eps']:.3e}  lg(1/gamma)={lgig:.3e}  number of threshold bands ceil(gamma^-2)=2^{2*lgig:.3e}")
    print(f"    Lemma threshold, BEST case (first band already quiet): lg N >= lg(1/tau_1) ~ {lgM:.3e}")
    print(f"    Lemma threshold, as proved (worst band): tau_(l+1)^-1 >= (100/gamma)^(4/tau_l^2), iterated up to 2^{2*lgig:.3e} times: a tower of that height")
    # amortisation of k<=K0/2 setup turns: overhead (k+1+d)/r
    k = c["K0"] / 2
    print(f"    setup amortisation: k can be as large as K0/2={k:.3e}; with only the stated r>=s^2, 1% overhead needs lg lg n >= {sqrt(100*k):.3e};"
          f" with r ~ xi*L/8 (what Section 4 of the tex really gives) it needs lg n >= {800*k/c['xi']:.3e}")
    print(f"    d>=1 at density eta needs lg n >= 2*J*lg(1/eta)/(1-xi) = {2*c['J']*log2(1/c['eta'])/(1-c['xi']):.3e}")

print("\n== comparison ==")
print("1.8 proof (previous report): bound below n/2 from lg n ~ 2,714; coefficient 1.98 at lg n = 2^99.")
print("n/2 is beaten by any c*n/lg n bound once lg n > 2c; at the sizes above this is irrelevant.")
