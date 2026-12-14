"""E4. Explicit words in the exhaustive tables (n <= 18), and the doubling ("mass production") table.

(i)  exact F (carried / strict) of explicit low-autocorrelation words (Legendre, m-sequence,
     Rudin-Shapiro, Barker 13) against the distribution over all words of the same length.
     Finite-size only: says nothing about asymptotics.
(ii) F(uu) and F(uuu) against F(u) for all u: how much does a second copy cost?
"""
import os, sys, numpy as np
here = os.path.dirname(os.path.abspath(__file__)); DATA = os.path.join(here, '..', '..', 'fold-compress', 'data')
NMAX = max(int(f.split('_')[2].split('.')[0]) for f in os.listdir(DATA) if f.startswith('F_strict_'))
tab = {(v, n): np.fromfile(os.path.join(DATA, 'F_%s_%d.bin' % (v, n)), dtype=np.uint8) for v in ('carried', 'strict') for n in range(1, NMAX + 1)}
def code(w):                      # w: list of +1 (M) / -1 (V); table bit set = V, bit i = site i+1
    return sum(1 << i for i, v in enumerate(w) if v < 0)
def F(w, v='carried'): return int(tab[(v, len(w))][code(w)])
def maxac(w):
    n = len(w); return max(abs(sum(w[i] * w[i + l] for i in range(n - l))) for l in range(1, n))
def legendre(p): 
    qr = {(x * x) % p for x in range(1, p)}; return [1 if (i in qr or i == 0) else -1 for i in range(p)]
def mseq(taps, L):
    st = [1] * L; out = []
    for _ in range(2 ** L - 1):
        out.append(1 if st[-1] else -1); fb = 0
        for t in taps: fb ^= st[t - 1]
        st = [fb] + st[:-1]
    return out
def rs(n): return [1 if bin(x & (x >> 1)).count('1') % 2 == 0 else -1 for x in range(n)]
def tm(n): return [1 if bin(x).count('1') % 2 == 0 else -1 for x in range(n)]
def pf(n): return [1 if ((x // (x & -x)) % 4 == 1) else -1 for x in range(1, n + 1)]
words = [('Barker 13', [1,1,1,1,1,-1,-1,1,1,-1,1,-1,1]), ('Legendre p=7', legendre(7)), ('Legendre p=11', legendre(11)),
         ('Legendre p=13', legendre(13)), ('Legendre p=17', legendre(17)), ('m-sequence 7', mseq([3, 2], 3)), ('m-sequence 15', mseq([4, 3], 4)),
         ('Rudin-Shapiro 16', rs(16)), ('Rudin-Shapiro 18', rs(18)), ('Thue-Morse 16', tm(16)), ('paperfolding 15', pf(15)), ('uniform 16', [1] * 16), ('uniform 18', [1] * 18)]
print('(i) word, n, max|autocorrelation|, F carried / strict, [mean, max over all words], fraction of words with F <= this (carried)')
for name, w in words:
    n = len(w)
    if n > NMAX: continue
    t = tab[('carried', n)]; f = F(w)
    print('   %-18s n=%2d  maxAC=%2d  F=%2d / %2d   [mean %.2f, max %d]  quantile %.3f' % (name, n, maxac(w), f, F(w, 'strict'), t.mean(), t.max(), (t <= f).mean()))
print('(ii) doubling: all u of length L; D2 = F(uu) - F(u), D3 = F(uuu) - F(u)   (carried)')
for L in range(2, NMAX // 2 + 1):
    t1 = tab[('carried', L)]; t2 = tab[('carried', 2 * L)]
    u = np.arange(1 << L); d2 = t2[u | (u << L)].astype(int) - t1
    line = '   L=%d  F(u): mean %.2f max %d | F(uu): mean %.2f max %d | D2 min %d mean %.2f max %d | share with F(uu) <= F(u)+1: %.3f' % (L, t1.mean(), t1.max(), t2[u | (u << L)].mean(), t2[u | (u << L)].max(), d2.min(), d2.mean(), d2.max(), (d2 <= 1).mean())
    if 3 * L <= NMAX:
        t3 = tab[('carried', 3 * L)]; d3 = t3[u | (u << L) | (u << 2 * L)].astype(int) - t1
        line += ' | D3 mean %.2f max %d' % (d3.mean(), d3.max())
    print(line)
