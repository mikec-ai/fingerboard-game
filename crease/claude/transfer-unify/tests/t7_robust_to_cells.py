"""T7. Theorem B recipe on a concrete robust avoider (LP check).
Pattern: closed eps-approximate 3-APs, y_i in [a + i*lam - eps*lam, a + i*lam + eps*lam], lam > 0, eps = 0.3.
E = C_q (two end intervals of ratio 1/q).  C_9 has h <= 1/8 < 1/2 - eps with room for a thickening eta = 0.03,
so the recipe (occupied cells at scale q^-n, one residue class mod K, K >= 1 + 1/eta) must give a cell avoider.
Controls: C_6 has h <= 1/5 = 1/2 - eps, so it avoids open hits but no thickening; its cells (0,5,30) carry the closed hit (0,6,30).
No thinning (K=1) fails for every set, because adjacent cells share small-scale patterns."""
import itertools
from collections import Counter
from scipy.optimize import linprog
eps = 0.3

def hit(labels):
    # variables y0,y1,y2,a,lam
    A = []; ub = []
    for i, b in enumerate(labels):
        r = [0] * 5; r[i] = 1; A.append(r); ub.append(b + 1)
        r = [0] * 5; r[i] = -1; A.append(r); ub.append(-b)
        r = [0] * 5; r[i] = 1; r[3] = -1; r[4] = -i - eps; A.append(r); ub.append(0)
        r = [0] * 5; r[i] = -1; r[3] = 1; r[4] = i - eps; A.append(r); ub.append(0)
    res = linprog([0] * 5, A_ub=A, b_ub=ub, bounds=[(None, None)] * 4 + [(1e-7, None)], method="highs")
    return res.status == 0

def recipe(q, n, K):
    left = [0]
    for _ in range(n): left = [q * a + dgt for a in left for dgt in (0, q - 1)]
    occ = sorted(set(left) | {a + 1 for a in left})          # cells [b,b+1) meeting C_q at scale q^-n
    r = Counter(b % K for b in occ).most_common(1)[0][0]
    return [b for b in occ if b % K == r], len(occ)

for q, n, K, name in ((9, 6, 35, "C_9 (robust), K as in Theorem B"), (9, 6, 8, "C_9, coarser thinning K=8"), (6, 6, 5, "C_6 control (avoids open hits only), K=5"), (9, 6, 1, "C_9 without thinning, control")):
    D, nocc = recipe(q, n, K)
    D = D[:16]
    bad = sum(hit(l) for l in itertools.product(D, repeat=3) if len(set(l)) > 1)
    print(f"T7 {name}: occupied cells {nocc}, K={K}, digits tested {len(D)}: label triples with a closed hit = {bad}")
