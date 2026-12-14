#!/usr/bin/env python3
"""Check of the k-point criterion (Lemma C) against brute-force LP feasibility.

Lemma C: b_0<...<b_{k-1} is a closed (k,eps)-AP  iff
     max_{i<j} (b_j-b_i)/(j-i+2eps)  <=  min_{i<j} (b_j-b_i)/(j-i-2eps)      (0<eps<1/2).
For k=3 this is |b_0-2b_1+b_2| <= 2eps(b_2-b_0).
Brute force: LP feasibility in (a,Delta): |b_i-a-i*Delta| <= eps*Delta, Delta>=1e-9  (scipy/HiGHS).
Borderline tuples (exact margin 0) are counted separately and skipped in the LP comparison.
Negative control: a deliberately wrong criterion (adjacent pairs only) must disagree with the LP.
"""
import random, itertools, sys
from fractions import Fraction as Fr
import numpy as np
from scipy.optimize import linprog

def crit(b, eps):
    k = len(b)
    lo = max(Fr(b[j] - b[i]) / (j - i + 2 * eps) for i in range(k) for j in range(i + 1, k))
    hi = min(Fr(b[j] - b[i]) / (j - i - 2 * eps) for i in range(k) for j in range(i + 1, k))
    return (lo < hi) - (lo > hi)        # +1 strict hit, 0 borderline, -1 no hit

def wrong(b, eps):
    k = len(b)
    lo = max(Fr(b[i + 1] - b[i]) / (1 + 2 * eps) for i in range(k - 1))
    hi = min(Fr(b[i + 1] - b[i]) / (1 - 2 * eps) for i in range(k - 1))
    return lo <= hi

def lp(b, eps):
    k = len(b); e = float(eps)
    A = []; ub = []
    for i in range(k):
        A.append([-1, -i - e]); ub.append(-b[i])     # b_i - a - i D <= e D
        A.append([1, i - e]); ub.append(b[i])        # a + i D - b_i <= e D
    res = linprog([0, 0], A_ub=np.array(A, float), b_ub=np.array(ub, float), bounds=[(None, None), (1e-9, None)], method='highs')
    return res.status == 0

def main(trials=4000, seed=1):
    rnd = random.Random(seed)
    tot = agree = border = wrongdis = 0
    for _ in range(trials):
        k = rnd.choice([3, 4, 5, 6])
        eps = Fr(rnd.randint(1, 49), 100)
        b = sorted(rnd.sample(range(0, 60), k))
        c = crit(b, eps)
        if c == 0:
            border += 1
            continue
        tot += 1
        f = lp(b, eps)
        agree += (f == (c > 0))
        wrongdis += (wrong(b, eps) != f)
    # k=3 closed form, exhaustive
    ok3 = True
    for eps in (Fr(1, 6), Fr(1, 10), Fr(3, 20), Fr(2, 5), Fr(1, 50)):
        for b in itertools.combinations(range(0, 26), 3):
            c = crit(b, eps)
            w = abs(b[0] - 2 * b[1] + b[2]); r = 2 * eps * (b[2] - b[0])
            if ((w <= r) != (c >= 0)) or ((w < r) != (c > 0)):
                ok3 = False
    print(f"criterion vs LP: {agree}/{tot} agree ({border} exact-borderline tuples skipped); k=3 closed form exhaustive: {ok3}; "
          f"negative control (adjacent-gaps-only criterion) disagrees with LP on {wrongdis} tuples")
    assert agree == tot and ok3 and wrongdis > 0

if __name__ == "__main__":
    main()
