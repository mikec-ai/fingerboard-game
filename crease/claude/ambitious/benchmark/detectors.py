"""Detector battery.  Every detector returns either a code length in bits per symbol (a valid
lossless code, including parameter costs) or a test statistic.  Provenance of each detector
(blind / arithmetic-aware / generator-informed) is recorded in PROVENANCE and reported.
"""
import bz2, lzma, math, os, shutil, subprocess, zlib
import numpy as np
from scipy.special import gammaln

LN2 = math.log(2.0)
PROVENANCE = {
    # off-the-shelf or textbook; nothing about folding went into them
    'gzip': 'blind', 'bzip2': 'blind', 'xz': 'blind', 'zstd': 'blind', 'brotli': 'blind',
    'markov': 'blind', 'monobit_z': 'blind', 'runs_z': 'blind', 'acf_max_z': 'blind', 'spec_max': 'blind',
    'lc_frac': 'blind', 'mlp': 'blind (generic online MLP; hyper-parameters fixed before the final run)',
    'gru': 'blind (generic GRU, train-prefix/test-suffix)',
    'portmanteau_z': 'blind class (textbook Box-Pierce); the horizon set was chosen by the author',
    'port_long_z': 'blind class (Box-Pierce without lags < 16); the cut was added after seeing that twins share short lags',
    # generic model classes, but chosen/implemented here because arithmetic structure was suspected
    'stride': 'arithmetic-aware', 'greedy': 'arithmetic-aware',
    # designed after reading the generators (row width + per-column lag = the mosaic/CRT layout)
    'column': 'generator-informed', 'apc1': 'generator-lab (Codex codec, positive control)',
}

# ------------------------------------------------------------------ general compressors
def _cli(cmd, data):
    try:
        return len(subprocess.run(cmd, input=data, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, check=True).stdout)
    except Exception:
        return None

def compressors(x):
    n = len(x); packed = np.packbits(x).tobytes(); ascii_ = (x + 48).astype(np.uint8).tobytes()
    out = {}
    def put(name, sizes):
        sizes = [s for s in sizes if s is not None]
        if sizes: out[name] = min(1.0 + 1e-9 if False else 8.0 * min(sizes) / n, 9.0)
    put('gzip', [len(zlib.compress(d, 9)) for d in (packed, ascii_)])
    put('bzip2', [len(bz2.compress(d, 9)) for d in (packed, ascii_)])
    put('xz', [len(lzma.compress(d, preset=9 | lzma.PRESET_EXTREME)) for d in (packed, ascii_)])
    if shutil.which('zstd'):
        put('zstd', [_cli(['zstd', '-19', '--long=27', '-T1', '-q', '-c'], d) for d in (packed, ascii_)])
    if shutil.which('brotli'):
        put('brotli', [_cli(['brotli', '-q', '11', '-w', '24', '-c'], d) for d in (packed, ascii_)])
    return out

# ------------------------------------------------------------------ KT context models
def kt_bits(a, b):
    """Krichevsky-Trofimov code length (bits) of sequences with a zeros and b ones, summed."""
    a = np.asarray(a, dtype=np.float64); b = np.asarray(b, dtype=np.float64)
    return float(-(gammaln(a + .5) + gammaln(b + .5) - 2 * gammaln(.5) - gammaln(a + b + 1)).sum() / LN2)

def ctx_cost(ctx, y, nctx):
    """KT cost of predicting y from integer context ids ctx (< nctx)."""
    if nctx <= (1 << 22):
        c = np.bincount((ctx << 1) | y, minlength=2 * nctx)
        return kt_bits(c[0::2], c[1::2])
    u, inv = np.unique(ctx, return_inverse=True)
    c = np.bincount((inv << 1) | y, minlength=2 * len(u))
    return kt_bits(c[0::2], c[1::2])

def markov(x, kmax=24):
    """Best single-order adaptive Markov (KT) code, orders 0..kmax; + log2(kmax+1) bits for the order."""
    n = len(x); xi = x.astype(np.int64); best = (float('inf'), -1); prof = []
    ctx = np.zeros(n, dtype=np.int64)
    for k in range(0, kmax + 1):
        if k > 0:
            ctx[k:] = (ctx[k:] << 1) | xi[:n - k]            # adds x[t-k]
        L = k + ctx_cost(ctx[k:], xi[k:], 1 << k)            # first k symbols raw
        prof.append(L / n)
        if L < best[0]: best = (L, k)
    return {'markov': (best[0] + math.log2(kmax + 1)) / n, 'markov_k': best[1], 'markov_profile': prof}

def lag_cost(x, lags, extra_ctx=None, extra_n=1):
    """KT cost (bits, whole string; the first max(lags) symbols cost 1 bit each) with context =
    bits at the given lags (+ optional extra integer context)."""
    n = len(x); xi = x.astype(np.int64); m = max(lags) if lags else 0
    if m >= n: return float(n)
    ctx = np.zeros(n - m, dtype=np.int64)
    for l in lags: ctx = (ctx << 1) | xi[m - l:n - l]
    nctx = 1 << len(lags)
    if extra_ctx is not None:
        ctx = ctx * extra_n + extra_ctx[m:]; nctx *= extra_n
    return m + ctx_cost(ctx, xi[m:], nctx)

# ------------------------------------------------------------------ autocorrelation / spectrum
def acf_z(x):
    """z_d = sum_t s_t s_{t+d} / sqrt(n-d) for d = 0..n-1, s = +-1 with the mean removed."""
    n = len(x); s = 2.0 * x - 1.0; s -= s.mean()
    N = 1 << (2 * n - 1).bit_length()
    f = np.fft.rfft(s, N); r = np.fft.irfft(f * np.conj(f), N)[:n]
    return r / np.sqrt(np.maximum(1, n - np.arange(n)))

def classical(x, z=None):
    n = len(x); out = {}
    ones = int(x.sum())
    out['monobit_z'] = abs(2 * ones - n) / math.sqrt(n)
    pi = ones / n; V = 1 + int((x[1:] != x[:-1]).sum())
    out['runs_z'] = abs(V - 2 * n * pi * (1 - pi)) / (2 * math.sqrt(n) * pi * (1 - pi) + 1e-12)
    if z is None: z = acf_z(x)
    D = n // 2
    out['acf_max_z'] = float(np.abs(z[1:D]).max()); out['acf_argmax'] = int(np.abs(z[1:D]).argmax() + 1)
    # Box-Pierce portmanteau, standardised (Q-D)/sqrt(2D), best of several horizons
    cs = np.cumsum(z[1:D] ** 2); best = -1e9
    for Dh in (16, 64, 256, 1024, 4096, 16384, D - 1):
        if Dh <= D - 1: best = max(best, (cs[Dh - 1] - Dh) / math.sqrt(2 * Dh))
    out['portmanteau_z'] = float(best)
    best = -1e9; h0 = 16; cl = np.cumsum(z[h0:D] ** 2)            # the same without lags < 16 (those are
    for Dh in (64, 256, 1024, 4096, 16384, D - h0):                # fixed by 13-mer counts, i.e. shared with the controls)
        if Dh <= D - h0: best = max(best, (cl[Dh - 1] - Dh) / math.sqrt(2 * Dh))
    out['port_long_z'] = float(best)
    # MDL estimate of what a sparse linear lag-predictor could save (bits/symbol): each lag d pays
    # log2(D) + 0.5 log2(n) bits and gains z_d^2 / (2 ln 2).  An estimate, not a realised code.
    gain = z[1:D] ** 2 / (2 * LN2) - (math.log2(D) + 0.5 * math.log2(n))
    out['lin2_mdl'] = float(np.maximum(gain, 0).sum() / n)
    s = 2.0 * x - 1.0; s -= s.mean()
    P = np.abs(np.fft.rfft(s)[1:]) ** 2 / n
    out['spec_max'] = float(P.max())                   # ~ Exp(1) maximum: null value ~ ln(n/2)
    return out

def berlekamp_massey(bits):
    """Linear complexity over GF(2) (Python big-int implementation)."""
    n = len(bits); C = 1; B = 1; L = 0; m = 1; S = 0   # S: bit i = s_{t-i} reversed window
    for t in range(n):
        S = (S << 1) | int(bits[t])                    # bit j of S is s_{t-j}
        d = bin(C & S).count('1') & 1
        if d:
            T = C; C ^= B << m
            if 2 * L <= t: L = t + 1 - L; B = T; m = 1
            else: m += 1
        else: m += 1
    return L

def lincomp(x, prefix=8192):
    p = min(prefix, len(x))
    return {'lc_frac': berlekamp_massey(x[:p]) / p}

# ------------------------------------------------------------------ arithmetic-aware context models
STRIDE_TEMPLATES = [(1, 0), (2, 0), (3, 0), (4, 0), (2, 3), (4, 4), (8, 0)]

def cand_lags(z, n, small, top, maxlag=None):
    D = min(len(z) - 1, n // 4 if maxlag is None else maxlag)
    order = np.argsort(-np.abs(z[1:D]))[:top] + 1
    return sorted(set(range(1, min(small, D) + 1)) | set(int(v) for v in order))

def stride(x, z, small=256, top=64):
    """Best pooled strided template: context = x[t-d], x[t-2d], ..., x[t-rd] plus s local bits.
    d ranges over 1..small and the `top` largest |autocorrelation| lags; parameter cost included."""
    n = len(x); cands = cand_lags(z, n, small, top); best = (float(n), None)
    for d in cands:
        for (r, s) in STRIDE_TEMPLATES:
            if r * d >= n // 2: continue
            lags = [j * d for j in range(1, r + 1)] + [l for l in range(1, s + 1) if l % d]
            L = lag_cost(x, lags)
            if L < best[0]: best = (L, (d, r, s))
    L = min(float(n), best[0]) + math.log2(len(cands) * len(STRIDE_TEMPLATES) + 1)
    return {'stride': L / n, 'stride_arg': best[1]}

def greedy(x, z, small=64, top=128, maxk=12):
    """Greedy forward selection of context lags (any lags, not multiples of one stride)."""
    n = len(x); cands = cand_lags(z, n, small, top); chosen = []; cur = float(n)
    for step in range(maxk):
        best = (cur, None)
        for l in cands:
            if l in chosen: continue
            L = lag_cost(x, chosen + [l])
            if L < best[0]: best = (L, l)
        if best[1] is None or best[0] > cur - 4: break
        cur = best[0]; chosen.append(best[1])
    L = cur + (len(chosen) + 1) * math.log2(len(cands) + 1)
    return {'greedy': min(L, n + 1.0) / n, 'greedy_lags': chosen}

def column(x, z, Kmax=128, J=64, topK=6):
    """Generator-informed: row width K, and for every column its own lag j*K with a 3-deep strided
    context.  K chosen from the periodic energy of the autocorrelation; all parameters are paid for."""
    n = len(x); xi = x.astype(np.int64); z2 = z ** 2; scores = []
    for K in range(2, Kmax + 1):
        js = np.arange(1, min(J, (n // 8) // K) + 1) * K
        if len(js) < 2: continue
        scores.append((float(np.sort(z2[js])[-8:].mean()), K))
    scores.sort(reverse=True); best = (float(n), None)
    for _, K in scores[:topK]:
        Jk = min(J, (n // 8) // K); col = np.arange(n) % K
        percol = np.full((Jk + 1, K), np.inf)
        c = np.bincount((col << 1) | xi, minlength=2 * K)        # j = 0: order-0 per column
        a = c[0::2].astype(float); b = c[1::2].astype(float)
        percol[0] = -(gammaln(a + .5) + gammaln(b + .5) - 2 * gammaln(.5) - gammaln(a + b + 1)) / LN2
        for j in range(1, Jk + 1):
            d = j * K; m = 3 * d
            if m >= n // 2: break
            ctx = (xi[m - d:n - d] << 2) | (xi[m - 2 * d:n - 2 * d] << 1) | xi[0:n - 3 * d]
            idx = (((col[m:] << 3) | ctx) << 1) | xi[m:]
            c = np.bincount(idx, minlength=16 * K).reshape(K, 8, 2).astype(float)
            cost = -(gammaln(c[:, :, 0] + .5) + gammaln(c[:, :, 1] + .5) - 2 * gammaln(.5) - gammaln(c.sum(2) + 1)).sum(1) / LN2
            percol[j] = cost + np.bincount(col[:m], minlength=K)   # first m symbols raw
        L = percol.min(0).sum() + K * math.log2(Jk + 1) + math.log2(Kmax)
        if L < best[0]: best = (L, K)
    return {'column': min(best[0], n + 1.0) / n, 'column_K': best[1]}

# ------------------------------------------------------------------ optional positive control
def apc1(x, codec_path):
    """Codex's codec (same lab as the W(n) generator): positive control only."""
    import tempfile, sys
    if not codec_path or not os.path.exists(codec_path): return {}
    best = None
    with tempfile.TemporaryDirectory() as td:
        for name, data in (('p', np.packbits(x).tobytes()), ('a', (x + 48).astype(np.uint8).tobytes())):
            fi = os.path.join(td, name + '.bin'); fo = os.path.join(td, name + '.apc')
            open(fi, 'wb').write(data)
            try:
                subprocess.run([sys.executable, '-B', codec_path, 'c', fi, fo], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=600)
                s = os.path.getsize(fo); best = s if best is None else min(best, s)
            except Exception:
                pass
    return {} if best is None else {'apc1': 8.0 * best / len(x)}
