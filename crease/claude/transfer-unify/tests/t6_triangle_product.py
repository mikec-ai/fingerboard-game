"""T6. Product digits for exact homothetic copies of a triangle in R^2 (Theorem 9), checked by linear programming.
K = {p0,p1,p2}.  In each coordinate the three values are distinct, so one is a strict convex combination of the others.
1D digits D1 = s*D' where D' has only constant solutions of the two coordinate equations, s > ||c||_1/2.
Claim: for b0,b1,b2 in D1 x D1 not all equal there are no a in R^2, lambda in R with a + lambda p_i in b_i + [0,1]^2.
Controls: unscaled D'; a triangle with a repeated coordinate value; and a non-product check."""
import itertools, numpy as np
from scipy.optimize import linprog

def feasible(K, labels):
    A = []; ub = []
    for p, b in zip(K, labels):
        for j in range(2):
            row = [0, 0, 0]; row[j] = 1; row[2] = p[j]
            A.append(row); ub.append(b[j] + 1)
            A.append([-x for x in row]); ub.append(-b[j])
    r = linprog([0, 0, 0], A_ub=A, b_ub=ub, bounds=[(None, None)] * 3, method="highs")
    return r.status == 0

def only_constant(Dp, eqs):
    for c in eqs:
        for x in itertools.product(Dp, repeat=3):
            if len(set(x)) > 1 and sum(ci * xi for ci, xi in zip(c, x)) == 0: return False
    return True

def greedy(eqs, top):
    Dp = []
    for x in range(top):
        if only_constant(Dp + [x], eqs): Dp.append(x)
    return Dp

def count(K, D1):
    D = list(itertools.product(D1, repeat=2)); bad = 0; tot = 0
    for lab in itertools.product(D, repeat=3):
        if len(set(lab)) == 1: continue
        tot += 1; bad += feasible(K, lab)
    return bad, tot

# triangle (0,0),(3,1),(1,2): coordinate 1 values 0,3,1 -> 3*x2 = 2*x0 + x1 ; coordinate 2 values 0,1,2 -> 2*x1 = x0 + x2
K = [(0, 0), (3, 1), (1, 2)]
eqs = [(2, 1, -3), (1, -2, 1)]
Dp = greedy(eqs, 30)[:4]; s = 4                       # ||c||_1/2 = 3 < 4
D1 = [s * x for x in Dp]
print(f"T6: D' = {Dp}, D1 = {D1}; product digits: (feasible, tested) = {count(K, D1)}")
print(f"T6 control, unscaled D': (feasible, tested) = {count(K, Dp)}")
K2 = [(0, 0), (1, 0), (0, 1)]                         # coordinate values 0,1,0: no convex relation with full support
print(f"T6 control, triangle (0,0),(1,0),(0,1) in the standard basis with the same D1: (feasible, tested) = {count(K2, D1)}")
# the same triangle after the linear change u = x + 2y, v = 2x + y: images (0,0),(1,2),(2,1); both coordinates give 3-AP relations
K3 = [(0, 0), (1, 2), (2, 1)]
Dp3 = greedy([(1, -2, 1), (1, 1, -2)], 30)[:4]; D13 = [3 * x for x in Dp3]
print(f"T6: same triangle in adapted coordinates, D1 = {D13}: (feasible, tested) = {count(K3, D13)}")
