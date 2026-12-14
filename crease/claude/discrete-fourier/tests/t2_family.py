# T2: the countable family F_v(N) of Liang-Pramanik: m0 x0 = sum m_i x_i, m_i positive integers, m0 = sum m_i.
# Claim: ANY v+1 distinct integers contain a zero with distinct entries. Hence r(N) <= v, delta = 0.
from fractions import Fraction as F
import itertools, math
def weights(x0, others):
    """positive rationals t_i, sum 1, sum t_i*others_i = x0 (x0 strictly between min and max)."""
    lo, hi = min(others), max(others)
    mids = [y for y in others if y not in (lo, hi)]
    th = F(1, 10**6)
    while True:
        rest = 1 - th*len(mids); target = x0 - th*sum(mids)
        # a*lo + b*hi = target, a+b = rest
        b = (target - rest*lo) / F(hi - lo); a = rest - b
        if a > 0 and b > 0: break
        th /= 10
    t = {lo: a, hi: b}; t.update({y: th for y in mids}); return [t[y] for y in others]
cnt = 0
for v in (2, 3, 4):
    for S in itertools.combinations(range(1, 12), v+1):
        x0 = sorted(S)[1]; others = [y for y in S if y != x0]
        t = weights(F(x0), others)
        assert all(ti > 0 for ti in t) and sum(t) == 1 and sum(ti*y for ti, y in zip(t, others)) == x0
        L = math.lcm(*[ti.denominator for ti in t]); m = [int(ti*L) for ti in t]
        assert all(mi >= 1 for mi in m) and sum(m)*x0 == sum(mi*y for mi, y in zip(m, others))
        cnt += 1
print(f"T2  every (v+1)-subset of [1..11], v=2,3,4, is a nontrivial zero of some f in F_v(N): {cnt} subsets, 0 failures")
# negative control 1: an extreme point can never be x0
bad = 0
for S in itertools.combinations(range(1, 9), 3):
    x0 = min(S); a, b = [y for y in S if y != x0]
    # t*a+(1-t)*b = x0 with 0<t<1 is impossible since a,b > x0
    bad += any(0 < F(x0 - b, a - b) < 1 for _ in [0])
print(f"    control: x0 = minimum is never a strict convex combination: {bad} of 56")
# negative control 2: the triple (0,1,sqrt2) is a zero of no rational equation: exact arithmetic in Z[sqrt2]
# m0*x0 = m1*x1 + m2*x2 with {x} = {0,1,r}, r = sqrt2: needs a rational ratio among differences.
hits = 0
for m1 in range(1, 60):
    for m2 in range(1, 60):
        m0 = m1 + m2
        for (p0, p1, p2) in itertools.permutations([(0,0),(1,0),(0,1)]):   # a + b*sqrt2 as (a,b)
            lhs = (m0*p0[0], m0*p0[1]); rhs = (m1*p1[0]+m2*p2[0], m1*p1[1]+m2*p2[1])
            hits += (lhs == rhs)
print(f"    control: zeros of f in F_2 with weights < 60 on the triple (0,1,sqrt2): {hits}")
assert hits == 0 and bad == 0
