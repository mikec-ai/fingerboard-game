# Referee of the "separate finite-end extension" (012/reset-audit.md): arithmetic part.
# The geometric inequalities claimed for a k-turn phase on a finite strip are
#     d <= 2^(k-1)   and   d <= M + k        (d = L - M, wrong counts before/after)
# (they are tested on every phase and every transition by exact.c).  Here:
#   1. the exact optimum f(n) of the abstract game defined by those two inequalities
#      (dynamic programme), compared with g(n+1) - 4, g(n+1) - 8 and m(m+1)/2 - 3;
#   2. every step of the written excess argument, tested for all y < x <= X.
# g is the polygonal interpolant through (2^j, j(j+1)/2).  Exact rational arithmetic.
import sys
from fractions import Fraction as F
N = int(sys.argv[1]) if len(sys.argv) > 1 else 1 << 13
def g(x):
    j = x.bit_length() - 1; a = 1 << j
    return F(j * (j + 1), 2) + F((j + 1) * (x - a), a)
def kmin(L, M):                      # least k with L - M <= 2^(k-1) and L - M <= M + k
    d = L - M; k = max(1, d - M)
    while (1 << (k - 1)) < d: k += 1
    return k
# 1. abstract optimum.  f(L) = min over M < L of f(M) + kmin(L, M)
f = [0] * (N + 1)
for L in range(1, N + 1):
    best = None
    for M in range(L - 1, -1, -1):
        d = L - M
        if d > M + 40: break         # k would exceed 40: never optimal here
        c = f[M] + kmin(L, M)
        if best is None or c < best: best = c
    f[L] = best
worst = min((f[n] - g(n + 1), n) for n in range(1, N + 1))
print("abstract optimum f(n) for n=1..31:", f[1:32])
print("min over n<=%d of f(n) - g(n+1) = %s (at n=%d)  -> claim f(n) > g(n+1) - 4: %s" % (N, worst[0], worst[1], all(f[n] > g(n + 1) - 4 for n in range(1, N + 1))))
m = 1
rows = []
while (1 << m) - 1 <= N:
    n = (1 << m) - 1; rows.append((m, n, f[n], m * (m + 1) // 2, m * (m + 1) // 2 - 3)); m += 1
print("m, n=2^m-1, abstract optimum, m(m+1)/2, claimed bound m(m+1)/2-3:")
for r in rows: print("  ", r, "claim holds" if r[2] >= r[4] else "CLAIM FAILS")
# end-free game for comparison: d <= 2^(k-1), d <= M + 1
fa = [0] * (N + 1)
for L in range(1, N + 1):
    fa[L] = min(fa[M] + max(1, (L - M - 1).bit_length() + 1 if L - M > 1 else 1) for M in range(max(0, (L - 1 + 1) // 2 - 0), L) if L - M <= M + 1)
print("end-free abstract optimum (d<=M+1) at n=2^m-1:", [fa[(1 << q) - 1] for q in range(1, m)], "= m(m+1)/2:", all(fa[(1 << q) - 1] == q * (q + 1) // 2 for q in range(1, m)))
# 2. the excess argument, line by line
X = min(N, 1 << 12)
bad = {"E>0 needs k>=j+2": 0, "E>0 needs x>2y": 0, "short bound E<=(j+1)(j+2)/(2a)": 0, "sharp bound E<=j(j+1)/(2a)": 0}
first = {}
maxE = {}
for y in range(1, X):
    j = y.bit_length() - 1; a = 1 << j
    for x in range(y + 1, X + 1):
        k = kmin(x - 1, y - 1)       # L = x-1, M = y-1
        E = g(x) - g(y) - k
        if E <= 0: continue
        maxE[j] = max(maxE.get(j, 0), E)
        for name, ok in (("E>0 needs k>=j+2", k >= j + 2), ("E>0 needs x>2y", x > 2 * y),
                         ("short bound E<=(j+1)(j+2)/(2a)", E <= F((j + 1) * (j + 2), 2 * a)),
                         ("sharp bound E<=j(j+1)/(2a)", E <= F(j * (j + 1), 2 * a))):
            if not ok:
                bad[name] += 1; first.setdefault(name, (y, x, k, str(E)))
print("steps of the excess argument, all 1 <= y < x <= %d with the least admissible k:" % X)
for name in bad: print("   %-36s violations: %d %s" % (name, bad[name], ("first (y,x,k,E) = %s" % (first[name],)) if bad[name] else ""))
tot = sum(maxE.values())
print("largest positive excess per j:", {j: str(v) for j, v in sorted(maxE.items())})
print("sum over j of the largest excess = %s = %.4f  (claimed < 4; sum of j(j+1)/2^(j+1) = 4)" % (tot, float(tot)))
