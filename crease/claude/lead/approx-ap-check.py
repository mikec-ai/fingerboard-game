"""Lead reviewer's direct test of a prediction reported by Codex (14 Dec 2026): at tolerance
1/6 the largest subset of {1..N} avoiding approximate 3-term progressions has size of order
sqrt(N) (dimension 1/2).

Definition (Fraser, Saito, Yu, arXiv 1705.03335): b0 < b1 < b2 is a (3, eps)-AP if some
arithmetic progression a0, a0+D, a0+2D with D > 0 has |a_i - b_i| <= eps*D for all i.
For three points the best fit equioscillates, giving the exact criterion
    |b0 - 2 b1 + b2| <= 2*eps*(b2 - b0),
i.e. at eps = 1/6: b1 lies in the closed middle third of [b0, b2]. (Derived by the lead; the
script also verifies it against a brute-force search over (a0, D) on a rational grid.)

Computes r(N) = max size of A in {1..N} with no such triple, exactly, by 0/1 programming,
and fits the growth exponent. Usage: python3 approx-ap-check.py [Nmax]
"""
import sys, math, itertools
from fractions import Fraction as Fr
import numpy as np
from scipy.optimize import milp, LinearConstraint, Bounds
from scipy.sparse import csr_matrix

EPS = Fr(1, 6)
def bad(b0, b1, b2, eps=EPS): return abs(b0 - 2*b1 + b2) <= 2*eps*(b2 - b0)

def bad_brute(b0, b1, b2, eps=EPS, grid=48):
    # search D and a0 on a fine rational grid around the least-squares fit
    for dn in range(1, 4*grid*(b2-b0)+1):
        D = Fr(dn, 4*grid)
        lo = max(b0 - eps*D, b1 - D - eps*D, b2 - 2*D - eps*D)
        hi = min(b0 + eps*D, b1 - D + eps*D, b2 - 2*D + eps*D)
        if lo <= hi: return True
    return False

# criterion check on all triples up to 14
mism = sum(bad(*t) != bad_brute(*t) for t in itertools.combinations(range(1, 15), 3))
print(f'closed-form criterion vs brute-force fit on all triples in 1..14: {mism} mismatches')

def r(N):
    rows, cols, m = [], [], 0
    for b0 in range(1, N+1):
        for b2 in range(b0+2, N+1):
            for b1 in range(b0+1, b2):
                if bad(b0, b1, b2):
                    rows += [m, m, m]; cols += [b0-1, b1-1, b2-1]; m += 1
    if m == 0: return N, list(range(1, N+1))
    A = csr_matrix((np.ones(len(rows)), (rows, cols)), shape=(m, N))
    res = milp(c=-np.ones(N), constraints=LinearConstraint(A, ub=2), integrality=np.ones(N),
               bounds=Bounds(0, 1), options={'mip_rel_gap': 0.0, 'time_limit': 900})
    assert res.status == 0, res.message
    S = [i+1 for i in range(N) if res.x[i] > 0.5]
    assert not any(bad(*t) for t in itertools.combinations(S, 3))
    return len(S), S

Nmax = int(sys.argv[1]) if len(sys.argv) > 1 else 60
data = []
for N in [4, 6, 9, 12, 16, 20, 25, 30, 36, 42, 49, 56, 64, 72, 81, 90, 100]:
    if N > Nmax: break
    k, S = r(N); data.append((N, k))
    print(f'N={N:4d}  r(N)={k:3d}  r/sqrt(N)={k/math.sqrt(N):.3f}  log r/log N={math.log(k)/math.log(N):.3f}  example {S}')
xs = np.log([d[0] for d in data[3:]]); ys = np.log([d[1] for d in data[3:]])
slope, icpt = np.polyfit(xs, ys, 1)
print(f'least-squares exponent over N >= {data[3][0]}: {slope:.3f}  (prediction 0.5; self-similar two-piece Cantor set gives log2/log5 = {math.log(2)/math.log(5):.3f}; published bounds at k=3, eps=1/6: 0.301 <= d <= 0.8155)')
