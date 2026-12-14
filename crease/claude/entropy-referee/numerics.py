"""Small exact / numerical checks of formulas quoted in the chain."""
import math, random, itertools
rng = random.Random(3)
lg = math.log2
H2 = lambda p: 0.0 if p <= 0 or p >= 1 else -p * lg(p) - (1 - p) * lg(1 - p)

# 1. Price identity: types in decreasing frequency, F_i = p_1+...+p_{i-1};
#    sum_{i>=2} int_0^{p_i} lg((F_i+u)/u) du = H(p).   (closed form + midpoint quadrature)
worst = 0
for trial in range(300):
    m = rng.choice((2, 4, 8, 16, 64))
    p = sorted((rng.random() ** 3 for _ in range(m)), reverse=True); s = sum(p); p = [x / s for x in p]
    F, tot, quad = p[0], 0.0, 0.0
    for x in p[1:]:
        tot += (F + x) * lg(F + x) - F * lg(F) - x * lg(x)
        if trial < 20:
            Nq = 20000
            quad += sum(lg((F + (i + .5) * x / Nq) / ((i + .5) * x / Nq)) for i in range(Nq)) * x / Nq
        F += x
    H = -sum(x * lg(x) for x in p)
    worst = max(worst, abs(tot - H))
    if trial < 20: assert abs(quad - H) < 2e-3, (quad, H)
print(f'numerics: price integral telescopes to H(p) on 300 random laws with up to 64 types (max error {worst:.1e})')

# 2. Stopping law of entropy.md section 1 with non-identical draws: q_i = P(not R) >= g, s_i = P(S | not R) >= lam,
#    K >= 32 j / g.  P(j-th non-R draw occurs by K and all j of them are in S) >= lam^j / 2.   Exact DP.
worst = 9
for trial in range(2000):
    g = rng.uniform(0.05, 0.6); lam = rng.uniform(0.05, 0.5); j = rng.randint(1, 5)
    K = math.ceil(32 * j / g) if rng.random() < .5 else math.ceil(2 * j / g) + 1
    corner = trial % 4 == 0
    q = [g if corner or rng.random() < .3 else rng.uniform(g, 1) for _ in range(K)]
    s = [lam if corner or rng.random() < .3 else rng.uniform(lam, 1) for _ in range(K)]
    dp = [1.0] + [0.0] * j                      # dp[c] = P(c non-R so far, all in S, not yet stopped)
    done = 0.0
    for i in range(K):
        nd = [0.0] * (j + 1)
        for c in range(j):
            nd[c] += dp[c] * (1 - q[i])
            if c + 1 == j: done += dp[c] * q[i] * s[i]
            else: nd[c + 1] += dp[c] * q[i] * s[i]
        dp = nd
    worst = min(worst, done / (lam ** j / 2))
    assert done >= lam ** j / 2 - 1e-12
print(f'numerics: stopping-law bound P >= lambda^j / 2 holds on 2000 random non-identical laws (min ratio {worst:.3f})')

# 3. Counting: sum_{i<=T} (8n)^i <= 2 (8n)^T, so lg(#words with <= T turns) <= T (lg n + 3) + 1;
#    with T = c n / lg n this is c n (1 + 3 / lg n) + 1 = c n + o(n), for both tip rules.  (Identity; nothing to compute.)

# 4. Symmetric Markov chain, samples at gaps g_1..g_{k-1}: H = 1 + sum H2((1-(1-2e)^g)/2); contiguous: 1 + (k-1) H2(e).
def exact_joint(e, gaps):
    pos = [0]
    for g in gaps: pos.append(pos[-1] + g)
    n = pos[-1] + 1; law = {}
    for w in itertools.product((0, 1), repeat=n):
        sw = sum(w[i] != w[i + 1] for i in range(n - 1)); pr = 0.5 * e ** sw * (1 - e) ** (n - 1 - sw)
        key = tuple(w[i] for i in pos); law[key] = law.get(key, 0) + pr
    return -sum(v * lg(v) for v in law.values() if v > 0)
for e in (0.1, 0.3):
    for gaps in ((1, 1, 1), (1, 2, 3), (2, 5), (1, 4, 7), (3, 3, 4)):
        f = 1 + sum(H2((1 - (1 - 2 * e) ** g) / 2) for g in gaps)
        assert abs(exact_joint(e, gaps) - f) < 1e-9
e = 0.1
print('numerics: Markov sampling formula exact on 10 gap lists; per-bit entropy with gaps g_j = j, e = 0.1: ' +
      ', '.join(f'k={k}: {(1 + sum(H2((1 - (1 - 2 * e) ** g) / 2) for g in range(1, k))) / k:.3f}' for k in (2, 4, 8, 16, 64)) + f'  (h = {H2(e):.3f})')

# 5. Strict tile of section 4 (k a power of two, d_i = k i + i(i+1)/2): residues distinct, jumps increasing, span 3k(k-1)/2;
#    and for k not a power of two the residues collide.
for k in (2, 4, 8, 16, 32, 64, 128, 256):
    d = [k * i + i * (i + 1) // 2 for i in range(k)]
    assert sorted(x % k for x in d) == list(range(k)) and d[-1] == 3 * k * (k - 1) // 2
    seq = [0] + [1 + x for x in d]; j = [b - a for a, b in zip(seq, seq[1:])]
    assert all(a < b for a, b in zip(j, j[1:]))
badk = [k for k in range(2, 40) if len({(k * i + i * (i + 1) // 2) % k for i in range(k)}) < k]
print(f'numerics: strict tile d_i = k i + i(i+1)/2 admissible for k = 2..256 (powers of two); residues collide for k in {badk[:8]}...')
