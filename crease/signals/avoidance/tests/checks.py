"""Exact finite controls. Run with python3 checks.py."""
from fractions import Fraction as Q
from itertools import combinations, permutations, product

def check_margins():
    tested = zeros = touching = 0
    for arity in range(2, 6):
        for windows in combinations(combinations(range(7), 2), arity):
            u = min(r for l, r in windows)
            v = max(l for l, r in windows)
            if u > v or min(l for l, r in windows) or max(r for l, r in windows) != 6:
                continue
            oracle = max((max(0, min(b[0]-a[1], c[0]-b[1]))
                          for a, b, c in permutations(windows, 3)), default=0)
            assert oracle == max(max(0, min(l-u, v-r)) for l,r in windows)
            tested += 1
            zeros += oracle == 0
            touching += u == v
    return tested, zeros, touching

def check_fourier():
    coeffs = {0:Q(3,4), 1:Q(1,4), -1:Q(1,4), 2:Q(-1,8), -2:Q(-1,8)}
    p = coeffs[0]
    assert 64*p**15 < 1 < 64*p**14
    assert sum(map(abs, coeffs.values())) / p == 2
    assert 64 > 5**2
    terms = 0
    for digs in product(coeffs, repeat=6):
        freq = sum(k*64**i for i, k in enumerate(digs))
        if any(digs):
            j = max(i for i, k in enumerate(digs) if k)
            assert 63*abs(freq) >= 61*64**j
            terms += 1
    return terms, 64*p**15, 64*p**14

if __name__ == "__main__":
    print("templates, zero margin, touching", *check_margins())
    print("nonconstant terms, union factors at 15 and 14", *check_fourier())
