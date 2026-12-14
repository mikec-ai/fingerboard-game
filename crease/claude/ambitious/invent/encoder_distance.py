"""E1d. Error tolerance of a fold-made track vs a standard m-sequence track of the same length.
d(L) = minimum Hamming distance between two different length-L windows (d>=1 <=> unique position,
d>=3 <=> one read error correctable).  usage: encoder_distance.py track.npy"""
import numpy as np, sys
def mseq(deg, taps):
    s = [1] * deg; out = []
    for _ in range((1 << deg) - 1):
        out.append(s[-1]); b = 0
        for t in taps: b ^= s[t - 1]
        s = [b] + s[:-1]
    return np.array(out, dtype=np.int8)
def dmin(w, L):
    n = len(w); k = n - L + 1
    eq = (w[:, None] != w[None, :])                      # n x n mismatch matrix
    c = np.zeros((n + 1, n + 1), dtype=np.int32)         # diagonal prefix sums
    c[1:, 1:] = eq
    for i in range(1, n + 1): c[i, 1:] += c[i - 1, :-1]
    d = c[L:, L:] - c[:-L, :-L]                          # d[i,j] = mismatches of windows i, j
    d = d[:k, :k] + np.eye(k, dtype=np.int32) * 10 ** 6
    return int(d.min())
w = np.load(sys.argv[1]); n = len(w)
deg = (n + 1).bit_length() - 1
taps = {10: (10, 7), 12: (12, 6, 4, 1)}[deg]
m = mseq(deg, taps); assert len(set(tuple(np.roll(m, -i)[:deg]) for i in range(n))) == n
rng = np.random.default_rng(0); r = rng.integers(0, 2, n).astype(np.int8)
print(f'n={n}; fold track symbols: M {int((w==1).sum())}, V {int((w==-1).sum())}, blank {int((w==0).sum())}')
print(' L   fold-track  m-sequence  random-binary')
for L in (deg, deg + 2, 16, 20, 24, 32, 48):
    print(f'{L:3d}   {dmin(w, L):6d}   {dmin(m, L):8d}   {dmin(r, L):8d}')
