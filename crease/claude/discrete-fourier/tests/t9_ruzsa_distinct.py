# T9: Ruzsa's digit sets for x1 + d(x2+..+xk) = y1 + d(y2+..+yk): integers with base-(d^2 k) digits in {0..d-1}
# contain no solution in 2k DISTINCT integers (every solution has x1 = y1).  Exhaustive on truncations.
import itertools
def digit_set(d, k, L, extra=0):
    B = d*d*k
    return sorted(sum(c*B**i for i, c in enumerate(cs)) for cs in itertools.product(range(d+extra), repeat=L))
def check(A, d, k):
    """returns (#solutions with x1 != y1, #solutions in 2k distinct elements) by meet in the middle"""
    from collections import defaultdict
    side = defaultdict(list)
    for t in itertools.permutations(A, k):
        side[t[0] + d*sum(t[1:])].append(t)
    neq = dist = 0
    for v, L in side.items():
        for s in L:
            for t in L:
                if s[0] != t[0]: neq += 1
                if not set(s) & set(t): dist += 1
    return neq, dist
print("T9  Ruzsa digit sets (k=3):  (#solutions with x1!=y1, #solutions in 6 distinct elements)")
for d, L in ((2, 3), (3, 2)):
    A = digit_set(d, 3, L); r = check(A, d, 3)
    C = digit_set(d, 3, L, extra=1); rc = check(C, d, 3)
    import math
    print(f"    d={d}, {L} digits base {d*d*3}: |A|={len(A)}: {r};   control digits 0..{d}: |A|={len(C)}: {rc};"
          f"   exponent log d/log(d^2 k) = {math.log(d)/math.log(d*d*3):.3f}")
    assert r == (0, 0) and rc[1] > 0
import math
print(f"    k=4, d=5: exponent log5/log100 = {math.log(5)/math.log(100):.4f} > 1/3 = 1/(k-1)")
