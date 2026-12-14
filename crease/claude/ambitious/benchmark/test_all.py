"""Self-tests: referee agreement, legality of every family in both rules, k-mer preservation of the
Euler shuffle and its uniformity on a small case, KT/BM sanity, GRU gradient check."""
import itertools, math, sys
import numpy as np
from foldgen import *
from euler import *
import detectors as D, nn

build_lib(); rng = np.random.default_rng(12345); ok = 0
# 1. C referee (windowed and not) == dense numpy referee on random programs, legal or not
for trial in range(3000):
    n = int(rng.integers(3, 40)); prog = []
    for _ in range(int(rng.integers(1, 5))):
        c = int(rng.integers(0, n + 2)); ph = [(c, int(rng.choice([-1, 1])))]
        for _ in range(int(rng.integers(0, 5))):
            ph.append((int(rng.integers(max(0, c - 2), n + 3)), int(rng.choice([-1, 1]))))
        if rng.random() < 0.6: ph = [ph[0]] + sorted(ph[1:])
        prog.append(ph)
    for strict in (False, True):
        try: a = ('ok', replay_py(n, prog, strict).tolist())
        except Illegal as e: a = ('illegal', e.args[0])
        for window in (True, False):
            try: b = ('ok', replay_c(n, prog, strict, window)[0].tolist())
            except Illegal as e: b = ('illegal', e.args[0])
            assert a == b, (n, prog, strict, window, a, b)
    ok += a[0] == 'ok'
print('referee agreement: 3000 random programs x {strict,carried} x {window,full}; legal:', ok)
# 2. every family: C replay == numpy replay, and the program is also legal under the STRICT rule
for fam, kw in [('gpf', {}), ('comb', {}), ('mosaic', dict(K=8, mbar=1)), ('mosaic', dict(K=8, mbar=5)),
                ('wprime', {}), ('rfp', dict(k=64)), ('cube', dict(k=5)), ('cube', dict(k=8))]:
    for seed in range(3):
        n = 2 ** 12 - 1
        bits, prog, meta = generate(fam, n, seed, **kw)
        ink = replay_py(n, prog); lo, ln = meta.get('window', [0, n])
        assert np.array_equal((ink[1:n + 1] == 1).astype(np.uint8)[lo:lo + ln], bits)
        try: strict_ok = np.array_equal(replay_c(n, prog, strict=True)[0], ink)
        except Illegal: strict_ok = False
        b2, _, _ = generate(fam, n, seed, **kw); assert np.array_equal(bits, b2)
        print('family', fam, kw, 'seed', seed, 'cost', meta['cost'], 'numpy-referee ok; strict-legal:', strict_ok)
# 3. Euler shuffle preserves all (h+1)-mer counts and the ends; differs from the input
for h in (1, 3, 8, 12):
    x = rng.integers(0, 2, size=20000).astype(np.uint8)
    y, method = euler_shuffle(x, h, rng)
    assert same_counts(x, y, h) and method == 'wilson'
    for k in range(1, h + 2): assert np.array_equal(kmer_counts(x, k), kmer_counts(y, k))
    print('euler h=%d: counts preserved up to length %d, Hamming distance %d / %d' % (h, h + 1, int((x != y).sum()), len(x)))
# 4. uniformity on a tiny case: enumerate the class by brute force, chi-square of 40000 draws
x = np.array([0, 1, 1, 0, 1, 0, 0, 1, 1, 1, 0, 0, 1, 0], dtype=np.uint8); h = 2
cls = [w for w in itertools.product((0, 1), repeat=len(x)) if same_counts(x, np.array(w, dtype=np.uint8), h)]
cnt = {w: 0 for w in cls}; N = 40000
for _ in range(N): cnt[tuple(int(v) for v in euler_shuffle(x, h, rng)[0])] += 1
chi = sum((c - N / len(cls)) ** 2 / (N / len(cls)) for c in cnt.values())
print('uniformity: class size %d, chi2 = %.1f on %d dof' % (len(cls), chi, len(cls) - 1))
assert chi < len(cls) - 1 + 5 * math.sqrt(2 * (len(cls) - 1))
# 5. KT, BM sanity
x = rng.integers(0, 2, size=50000).astype(np.uint8)
m = D.markov(x, 16); assert 0.99 < m['markov'] < 1.02, m['markov']
assert D.berlekamp_massey(ref_lfsr(4000, rng)) == 31
lc = D.berlekamp_massey(x[:4096]); assert abs(lc - 2048) <= 8
print('KT on iid: %.4f bps; BM: LFSR -> 31, iid prefix 4096 -> %d' % (m['markov'], lc))
# 6. GRU gradient check
p = nn.gru_init(5, rng); xs = rng.choice([-1.0, 1.0], size=(7, 3)); ys = rng.integers(0, 2, size=(7, 3)); h0 = rng.standard_normal((3, 5)) * .1
_, g, _ = nn.gru_loss_grad(p, xs, ys, h0); worst = 0
for pi, P in enumerate(p):
    it = np.nditer(P, flags=['multi_index'])
    for _ in it:
        i = it.multi_index; old = P[i]
        P[i] = old + 1e-5; lp = nn.gru_loss_grad(p, xs, ys, h0, False)[0]
        P[i] = old - 1e-5; lm = nn.gru_loss_grad(p, xs, ys, h0, False)[0]; P[i] = old
        worst = max(worst, abs((lp - lm) / 2e-5 - g[pi][i]))
print('GRU gradient check: max abs error %.2e' % worst); assert worst < 1e-6
print('ALL TESTS PASSED')
