"""Fold-structured word generators with certificates (model A).

Every fold family here is produced as  program -> referee replay -> word,  so the program is a
certificate by construction: F(word) <= cost(program) = number of turns.  Bits: M = 1, V = 0.
A program is a list of phases, a phase a list of turns (H, sense), sense = +1 (M) / -1 (V); a turn
reflects everything strictly left of world position H (see replay.c / replay_py).
"""
import ctypes, math, os, subprocess, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
_LIB = None

def build_lib():
    so = os.path.join(HERE, 'build', 'replay.so'); src = os.path.join(HERE, 'replay.c')
    if not os.path.exists(so) or os.path.getmtime(so) < os.path.getmtime(src):
        os.makedirs(os.path.dirname(so), exist_ok=True)
        tmp = so + '.%d.tmp' % os.getpid()
        subprocess.check_call(['cc', '-O3', '-shared', '-fPIC', '-o', tmp, src])
        os.replace(tmp, so)
    return so

def _lib():
    global _LIB
    if _LIB is None:
        _LIB = ctypes.CDLL(build_lib())
        _LIB.replay.restype = ctypes.c_int
    return _LIB

class Illegal(Exception): pass

def replay_py(n, program, strict=False):
    """Dense full-line referee in numpy (slow, no windowing). Independent of replay.c."""
    ink = np.zeros(n + 2, dtype=np.int8)
    for phase in program:
        p = np.arange(n + 2, dtype=np.int64)
        for (H, s) in phase:
            if (H - p[0]) * (p[0] - p[1]) >= 0: raise Illegal(1)
            if (H - p[n + 1]) * (p[n + 1] - p[n]) >= 0: raise Illegal(2)
            at = np.nonzero(p[1:n + 1] == H)[0] + 1
            straight = p[at - 1] != p[at + 1]
            if strict and not straight.all(): raise Illegal(3)
            at = at[straight]
            if len(at) == 0: raise Illegal(4)
            ink[at] = np.where(p[at - 1] < p[at], s, -s)
            p = np.where(p < H, 2 * H - p, p)
    return ink

def replay_c(n, program, strict=False, window=True):
    phlen = np.array([len(ph) for ph in program], dtype=np.int32)
    tot = int(phlen.sum())
    H = np.empty(tot, dtype=np.int64); S = np.empty(tot, dtype=np.int8); k = 0
    for ph in program:
        for (h, s) in ph:
            H[k] = h; S[k] = s; k += 1
    ink = np.zeros(n + 2, dtype=np.int8); nw = ctypes.c_int64(0)
    P = ctypes.POINTER
    rc = _lib().replay(ctypes.c_int(n), ctypes.c_int(len(program)),
                       phlen.ctypes.data_as(P(ctypes.c_int32)), H.ctypes.data_as(P(ctypes.c_int64)),
                       S.ctypes.data_as(P(ctypes.c_int8)), ink.ctypes.data_as(P(ctypes.c_int8)),
                       ctypes.c_int(int(strict)), ctypes.c_int(int(window)), ctypes.byref(nw))
    if rc: raise Illegal(rc)
    return ink, nw.value

def cost(program): return sum(len(ph) for ph in program)

def word_of(n, program, strict=False):
    ink, nw = replay_c(n, program, strict=strict)
    assert (ink[1:n + 1] != 0).all(), 'program leaves blank sites'
    return (ink[1:n + 1] == 1).astype(np.uint8), nw

# ---------------------------------------------------------------- building blocks
def pf_phase(c, q, j, senses):
    """Dilated generalised paperfolding phase: centre c, stride q, j halving turns, senses[0..j].
    Writes c + q d for |d| < 2^j (2^(j+1)-1 sites, j+1 turns)."""
    return [(c, int(senses[0]))] + [(c + q * (2 ** j - 2 ** (j - i)), int(senses[i])) for i in range(1, j + 1)]

def tiles(m):
    """Greedy tiling of m consecutive progression elements by lengths 2^(j+1)-1: [(offset, j)]."""
    out = []; off = 0
    while m > 0:
        j = (m + 1).bit_length() - 2
        out.append((off, j)); L = 2 ** (j + 1) - 1; off += L; m -= L
    return out

def prog_phases(a, q, m, sense_fn):
    """Phases writing sites a, a+q, ..., a+(m-1)q; sense_fn(chunk_index, j) -> j+1 senses."""
    ph = []
    for ci, (off, j) in enumerate(tiles(m)):
        ph.append(pf_phase(a + q * (off + 2 ** j - 1), q, j, sense_fn(ci, j)))
    return ph

def rs(rng, k): return rng.choice(np.array([-1, 1]), size=k)

def background(n, rng):
    """Generalised paperfolding word on n = 2^m - 1 sites, m turns, random senses."""
    m = (n + 1).bit_length() - 1
    assert n == 2 ** m - 1
    return [pf_phase(2 ** (m - 1), 1, m - 1, rs(rng, m))]

# ---------------------------------------------------------------- families (each returns program, meta)
def fam_gpf(n, rng, **kw):
    return background(n, rng), {}

def fam_comb(n, rng, r=2, qlo=33, qhi=257, **kw):
    """Comb on paperfolding (fold-compress/separate.py family, fresh strides and senses)."""
    prog = background(n, rng); c0 = (n + 1) // 2; qs = []
    while len(qs) < r:
        q = int(rng.integers(qlo // 2, qhi // 2)) * 2 + 1
        if all(math.gcd(q, x) == 1 for x in qs): qs.append(q)
    for q in qs:
        j = 0
        while q * (2 ** (j + 1) - 1) <= c0 - 1: j += 1
        prog.append(pf_phase(c0, q, j, rs(rng, j + 1)))
    return prog, {'qs': qs}

def fam_mosaic(n, rng, K=32, mbar=1, **kw):
    """K columns; column c has modulus m_c; every progression (c, y mod m_c), stride K*m_c, carries
    an independent chunked generalised paperfolding sequence.  mbar=1 is the plain dilated family."""
    if mbar <= 1: mods = [1]
    else:
        cand = [p for p in range(max(2, int(mbar * 0.6)), int(mbar * 1.6) + 3) if all(p % d for d in range(2, int(p ** .5) + 1))]
        mods = cand[:8] if len(cand) >= 1 else [mbar]
    colmod = [mods[int(i)] for i in rng.integers(0, len(mods), size=K)]
    prog = []
    for c in range(K):
        mc = colmod[c]
        for y in range(mc):
            a = y * K + c + 1
            if a > n: continue
            q = K * mc; m = (n - a) // q + 1
            prog += prog_phases(a, q, m, lambda ci, j: rs(rng, j + 1))
    return prog, {'colmod': colmod}

def _coprime_moduli(n, rng):
    """Pairwise coprime moduli (small prime powers, random choice/order) with K * prod >= n."""
    pool = [2, 3, 4, 5, 7, 8, 9, 11, 13, 16, 17, 19, 23, 25, 27, 29, 31]
    while True:
        order = [int(v) for v in rng.permutation(pool[:11])]
        mods = []; P = 1
        for m in order:
            if all(math.gcd(m, x) == 1 for x in mods):
                mods.append(m); P *= m
                r = max((x - 1).bit_length() for x in mods)
                K = r + 5 + sum(2 + max(1, (x - 1).bit_length()) for x in mods)
                if K * P >= n: return mods, K, r
        # not enough: retry with another order

def fam_wprime(n, rng, **kw):
    """W(n)-style residue word (HARD.md section 1, fresh instance): rows of width K = marker +
    one field per modulus; field = pilot 01 + binary digits of (row mod m); each field (and the
    marker) is complemented row-wise by a flip that is common to its columns.  Moduli are a random
    pairwise-coprime set, field order random, chunk senses random."""
    mods, K, r = _coprime_moduli(n, rng)
    rows = n // K
    layout = []                                   # (modulus, [bit pattern as function of y])
    col = 0; fields = []
    marker = [0] + [1] * (r + 3) + [0]
    fields.append((1, col, [marker])); col += len(marker)
    for m in mods:
        k = max(1, (m - 1).bit_length())
        pats = [[0, 1] + [(y >> (k - 1 - b)) & 1 for b in range(k)] for y in range(m)]
        fields.append((m, col, pats)); col += 2 + k
    assert col == K
    prog = []
    for (m, c0, pats) in fields:
        for y in range(m):
            cnt = (rows - y + m - 1) // m if rows > y else 0
            if cnt <= 0: continue
            base = [rs(rng, j + 1) for (off, j) in tiles(cnt)]
            for b, bit in enumerate(pats[y]):
                sg = 1 if bit else -1
                prog += prog_phases(y * K + c0 + b + 1, K * m, cnt, lambda ci, j: sg * base[ci])
    for t in range(rows * K + 1, n + 1):          # clipped last row: singletons
        prog.append([(t, int(rs(rng, 1)[0]))])
    return prog, {'moduli': mods, 'K': K}

def fam_rfp(n, rng, k=64, **kw):
    """Random fold program: paperfolding background + random phases totalling ~k extra turns.
    Half the phases are dilated paperfolding stamps, half have uniformly random increasing hinges."""
    prog = background(n, rng); extra = 0
    while extra < k:
        c = int(rng.integers(2, n))
        reach = min(c - 1, n - c)
        if reach < 1: continue
        t = int(rng.integers(1, 9)); t = min(t, k - extra - 1) if k - extra > 1 else 0
        if rng.random() < 0.5:
            j = t
            while j > 0 and 2 ** j - 1 > reach: j -= 1
            qmax = reach // (2 ** j - 1) if j > 0 else 1
            q = int(math.exp(rng.uniform(0, math.log(qmax)))) if qmax > 1 else 1
            ph = pf_phase(c, q, j, rs(rng, j + 1))
        else:
            t = min(t, reach)
            hs = sorted(int(v) for v in rng.choice(np.arange(c + 1, c + reach + 1), size=t, replace=False)) if t > 0 else []
            s = rs(rng, t + 1)
            ph = [(c, int(s[0]))] + [(h, int(s[i + 1])) for i, h in enumerate(hs)]
        prog.append(ph); extra += len(ph)
    return prog, {}

def cube_gaps(k, limit, rng):
    """Random superdecreasing positive integer gaps (g_1 > g_2+...+g_k, ...) with total <= limit.
    The span T is drawn in [limit/2, limit] and the smallest gap uniformly in [1, T / 2^(k+1)], so
    the lags 2*g_k are spread as widely as the span constraint allows (hardest case for pooled-lag
    detectors); for k close to log2(limit) this necessarily degenerates to a dilated paperfolding."""
    for _ in range(1000):
        T = rng.uniform(limit / 2, limit)
        gk = int(rng.integers(1, max(1, int(T / 2 ** (k + 1))) + 1))
        ubar = max(0.0, (T / (2 * gk)) ** (1.0 / max(1, k - 1)) - 2)
        g = [gk]; S = gk
        for i in range(k - 1):
            gi = S + 1 + int(rng.uniform(0, 2 * ubar) * S)
            g.append(gi); S += gi
        if S <= limit: return g[::-1]
    g = [2 ** i for i in range(k)][::-1]
    assert sum(g) <= limit
    return g

def cube_offsets(g):
    """Right-arm offsets d > 0 of the sites written by a cube phase with gaps g (centre excluded)."""
    h = np.cumsum(np.asarray(g, dtype=np.int64)); out = []
    for i in range(len(h)):
        D = np.array([h[i]], dtype=np.int64)
        for j in range(i - 1, -1, -1): D = np.concatenate([D, 2 * h[j] - D])
        out.append(D)
    return np.concatenate(out)

def gamma_bits(v): return 2 * int(v).bit_length() - 1          # Elias gamma, v >= 1

def fam_cube(n, rng, k=8, lam=4.0, mid=True, bgK=32, **kw):
    """Dilated-paperfolding background (mosaic K=bgK, 1 modulus; a plain paperfolding background
    leaves a detectable period-4 line in the spectrum wherever it shows through), then random 'cube' phases: k turns after the centre fold, with
    random superdecreasing gaps, so the 2^(k+1)-1 written sites form a non-arithmetic rank-k
    reflection orbit with a generalised-paperfolding sign pattern.  Last write wins.
    mid=True : spans <= n/4, centres uniform; the TEST STRING is the middle half
               word[(n+1)/4 : 3(n+1)/4], where the coverage is uniform (a phase can only reach
               min(c-1, n-c) sites, so the two ends of any fold word are necessarily covered by
               small, dense, easily detected phases).  Phases are added until the middle half has
               received lam writes per site.
    mid=False: spans <= n/2, the test string is the whole word (ends stay mostly background).
    meta['code_bits'] is the length of an explicit prefix code for the program: background at the
    naive rate; per cube: centre (ceil log2 n), k+1 senses, Elias-gamma(g_k), and Elias-gamma of the
    slack g_i - (g_{i+1}+...+g_k) for the other gaps."""
    prog, _ = fam_mosaic(n, rng, K=bgK, mbar=1)     # background without a strong common period
    limit = (n + 1) // 4 - 2 if mid else (n - 1) // 2 - 1
    lo, ln = ((n + 1) // 4, (n + 1) // 2) if mid else (0, n)
    target = lam * ln; got = 0; L = math.ceil(math.log2(n)); bits = cost(prog) * (L + 3) + 64
    while got < target:
        g = cube_gaps(k, limit, rng); S = sum(g)
        c = int(rng.integers(S + 1, n - S + 1))
        s = rs(rng, k + 1); hs = np.cumsum(g)
        prog.append([(c, int(s[0]))] + [(c + int(h), int(s[i + 1])) for i, h in enumerate(hs)])
        off = cube_offsets(g); sites = np.concatenate([[c], c + off, c - off]) - 1      # 0-based
        assert len(sites) == 2 ** (k + 1) - 1
        got += int(((sites >= lo) & (sites < lo + ln)).sum())
        tail = 0; b = L + k + 1
        for i in range(k - 1, -1, -1):
            b += gamma_bits(g[i] - tail); tail += g[i]
        bits += b
    return prog, {'window': [lo, ln], 'code_bits': bits, 'lam': lam}

FOLD_FAMILIES = {'gpf': fam_gpf, 'comb': fam_comb, 'mosaic': fam_mosaic, 'wprime': fam_wprime,
                 'rfp': fam_rfp, 'cube': fam_cube}

# ---------------------------------------------------------------- reference (non-certified) families
def ref_iid(n, rng, **kw): return rng.integers(0, 2, size=n).astype(np.uint8)

def ref_lfsr(n, rng, **kw):
    x = np.zeros(n + 31, dtype=np.uint8); x[:31] = rng.integers(0, 2, size=31); x[0] = 1
    for t in range(31, n + 31): x[t] = x[t - 31] ^ x[t - 28]
    return x[31:]

def ref_thue(n, rng, **kw):
    t = np.arange(n, dtype=np.uint64); v = np.zeros(n, dtype=np.uint8)
    while t.any(): v ^= (t & np.uint64(1)).astype(np.uint8); t >>= np.uint64(1)
    return v

def ref_toeplitz(n, rng, **kw):
    """Toeplitz word from a random pattern of length q in {3,5,6,7} with one or two holes."""
    q = int(rng.choice([3, 5, 6, 7])); pat = rng.integers(0, 2, size=q).astype(np.int8)
    holes = rng.choice(q, size=int(rng.integers(1, 3)), replace=False); pat[holes] = -1
    w = np.full(n, -1, dtype=np.int8); idx = np.arange(n)
    while len(idx):
        vals = pat[np.arange(len(idx)) % q]
        w[idx] = vals; idx = idx[vals < 0]
        if len(idx) < 4: w[idx] = 0; break
    return w.astype(np.uint8)

REF_FAMILIES = {'iid': ref_iid, 'lfsr': ref_lfsr, 'thue': ref_thue, 'toeplitz': ref_toeplitz}

def generate(family, n, seed, **params):
    """-> (bits uint8[n], program or None, meta).  Deterministic in (family, n, seed, params)."""
    ss = np.random.SeedSequence([seed, n, abs(hash_str(family + repr(sorted(params.items())))) % (2 ** 31)])
    rng = np.random.default_rng(ss)
    if family in FOLD_FAMILIES:
        prog, meta = FOLD_FAMILIES[family](n, rng, **params)
        bits, nw = word_of(n, prog)
        meta = dict(meta); meta['cost'] = cost(prog); meta['phases'] = len(prog); meta['writes'] = int(nw)
        meta['parent_n'] = n
        if 'window' in meta:
            lo, ln = meta['window']; bits = bits[lo:lo + ln].copy()
        nt = len(bits)
        meta['fold_rate'] = fold_rate(meta['cost'], n) * n / nt        # naive turn code, per test symbol
        if 'code_bits' in meta: meta['code_rate'] = meta['code_bits'] / nt
        return bits, prog, meta
    return REF_FAMILIES[family](n, rng, **params), None, {}

def hash_str(s):
    h = 2166136261
    for ch in s.encode(): h = ((h ^ ch) * 16777619) & 0xFFFFFFFF
    return h

def fold_rate(cost_turns, n):
    """Bits per symbol of the naive fold-program code: each turn = hinge site (ceil log2 n) + sense
    + new-phase flag + side (3 bits, as in HARD.md section 3)."""
    return cost_turns * (math.ceil(math.log2(n)) + 3) / n
