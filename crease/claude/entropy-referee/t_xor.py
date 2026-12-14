"""The 0/4/11 XOR tile source of entropy-tiles.md section 2, by exact enumeration.

Process: uniform shift s in {0,1,2}; for every integer x = s mod 3 the sites x, x+4, x+11 carry
(U, V, U xor V), fresh fair bits per x.  ({0,4,11} has residues 0,1,2 mod 3: the tiles partition Z.)
The law of a window [0, n) given s is uniform on the affine subspace cut out by the parity checks
of the tiles lying wholly inside the window (a tile with at most two sites inside contributes
independent fair bits).  We enumerate all 2^n words for n <= N and mix the three shifts exactly.
"""
import numpy as np, math, sys
from fractions import Fraction
N = 22 if '--quick' not in sys.argv else 18
assert sorted(d % 3 for d in (0, 4, 11)) == [0, 1, 2]


def law(n):
    w = np.arange(1 << n, dtype=np.int64)
    pr = np.zeros(1 << n)
    for s in range(3):
        ok = np.ones(1 << n, dtype=bool); c = 0
        for x in range(s - 12, n):               # starts congruent to s mod 3
            if x % 3 == s and 0 <= x and x + 11 < n:
                ok &= (((w >> x) ^ (w >> (x + 4)) ^ (w >> (x + 11))) & 1) == 0; c += 1
        assert ok.sum() == 1 << (n - c)
        pr += ok / (3.0 * (1 << (n - c)))
    return pr


H = [0.0]
for n in range(1, N + 1):
    pr = law(n); nz = pr[pr > 0]
    H.append(float(-(nz * np.log2(nz)).sum()))
    if n <= 11:
        assert np.allclose(pr, 2.0 ** -n), n      # every window of length <= 11 exactly uniform
pr = law(12); w = np.arange(1 << 12)
even = pr[(((w) ^ (w >> 4) ^ (w >> 11)) & 1) == 0].sum()
assert abs(even - 2 / 3) < 1e-12
print('t_xor: all windows of length <= 11 exactly uniform (2,048 eleven-bit words equiprobable, alignment mixed in)')
print(f't_xor: P(X0 xor X4 xor X11 = 0) = {Fraction(even).limit_denominator(1000)}')
print('n : H(X_1..X_n)  conditional H(X_n | past)   H/n')
for n in range(10, N + 1):
    print(f'{n:2d}: {H[n]:8.4f}   {H[n] - H[n - 1]:.4f}   {H[n] / n:.4f}')
# Exact rate: given the shift the window is a bijective image of n - c(n) fair bits, c(n) = number of whole tiles
# = floor((n-12-s)/3)+1, so 2n/3 + O(1) <= H_n <= 2n/3 + O(1) + lg 3 and h = 2/3 exactly.
for n in range(12, N + 1):
    cs = [sum(1 for x in range(n) if x % 3 == s and x + 11 < n) for s in range(3)]
    lo = sum(n - c for c in cs) / 3
    assert lo - 1e-9 <= H[n] <= lo + math.log2(3) + 1e-9
print(f't_xor: H_n within [mean(n - c_s), + lg 3] for 12 <= n <= {N}; hence h = lim H_n/n = 2/3 exactly (conditional entropies decrease towards it)')
