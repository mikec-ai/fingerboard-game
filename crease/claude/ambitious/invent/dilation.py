"""E3. "Dilation spectrum" record-structure detector + column transform, benchmarked against
oracle-stride shuffles and existing heuristics.  Synthetic data only (generated here, seeded).

S(q) = (1/q) * sum over residues r of min(H0(x[r::q]), H0(delta x[r::q]))  [bits/byte]
     + model cost;  the detector returns argmin S over candidate strides proposed by an FFT
autocorrelation of the bytes (one FFT) and of random +-1 projections (match probability).
"""
import numpy as np, lzma, subprocess, time, sys, os, zlib

# ---------------------------------------------------------------- transform
def H0cols(m):
    """order-0 entropy (bits/byte) of each column of a uint8 matrix."""
    rows, q = m.shape
    off = (np.arange(q, dtype=np.int64) * 256)[None, :]
    c = np.bincount((m.astype(np.int64) + off).ravel(), minlength=256 * q).reshape(q, 256).astype(np.float64)
    p = c / rows
    with np.errstate(divide='ignore', invalid='ignore'):
        h = -(np.where(p > 0, p * np.log2(p), 0)).sum(axis=1)
    return h

def col_stats(x, q):
    rows = len(x) // q
    m = x[:rows * q].reshape(rows, q)
    d = np.empty_like(m); d[0] = m[0]; d[1:] = m[1:] - m[:-1]
    return m, d, H0cols(m), H0cols(d)

def spectrum(x, q):
    """estimated bits/byte after the stride-q column transform, incl. a crude model cost."""
    rows = len(x) // q
    if rows < 8: return 9.0
    _, _, hr, hd = col_stats(x, q)
    h = np.minimum(hr, hd)
    # model cost: a histogram with k used symbols costs ~ (k/2) log2 rows bits; approximate k by 2^h
    model = (np.minimum(2.0 ** h, 256) * 0.5 * np.log2(rows)).sum() / (rows * q)
    return float(h.mean() + model)

def forward(x, q):
    """returns (header bytes, payload bytes). q=1 => no reshaping but delta choice still applies."""
    m, d, hr, hd = col_stats(x, q)
    mask = hd < hr
    out = np.where(mask[None, :], d, m)
    payload = out.T.tobytes() + x[len(x) // q * q:].tobytes()
    hdr = len(x).to_bytes(8, 'little') + q.to_bytes(4, 'little') + np.packbits(mask).tobytes()
    return hdr, payload

def inverse(hdr, payload):
    n = int.from_bytes(hdr[:8], 'little'); q = int.from_bytes(hdr[8:12], 'little')
    mask = np.unpackbits(np.frombuffer(hdr[12:], np.uint8))[:q].astype(bool)
    rows = n // q
    a = np.frombuffer(payload, np.uint8)
    out = a[:rows * q].reshape(q, rows).T.copy()
    out[:, mask] = np.cumsum(out[:, mask], axis=0, dtype=np.uint8)
    return np.concatenate([out.ravel(), a[rows * q:]])

# ---------------------------------------------------------------- detector
def candidates(x, qmax=4096, sample=1 << 18, top=8, seed=0):
    s = x[:sample]
    n = len(s); qmax = min(qmax, n // 8)
    N = 1 << int(np.ceil(np.log2(2 * n)))
    rng = np.random.default_rng(seed)
    score = []
    sigs = [s.astype(np.float64) - s.mean()]
    for _ in range(4):
        t = rng.choice([-1.0, 1.0], size=256)
        sigs.append(t[s])
    cands = set([1])
    for g in sigs:
        f = np.fft.rfft(g, N)
        ac = np.fft.irfft(f * np.conj(f), N)[:qmax + 1]
        ac = ac / (ac[0] + 1e-9) * n / (n - np.arange(qmax + 1))
        z = ac.copy(); z[:2] = -1
        # local maxima only, strongest first
        loc = np.nonzero((z[1:-1] >= z[:-2]) & (z[1:-1] >= z[2:]))[0] + 1
        loc = loc[np.argsort(-z[loc])][:top]
        cands.update(int(v) for v in loc)
    # closure: gcds and small divisors (a peak at 3W should also propose W)
    c = sorted(cands)
    for a in list(c):
        for b in list(c):
            g = int(np.gcd(a, b))
            if g > 1: cands.add(g)
        for k in (2, 3, 4, 5, 6, 8):
            if a % k == 0 and a // k > 1: cands.add(a // k)
    return sorted(cands)

def detect(x, qmax=4096, sample=1 << 18):
    s = x[:sample]
    best = (spectrum(s, 1), 1)
    for q in candidates(x, qmax, sample):
        if q == 1: continue
        v = spectrum(s, q)
        if v < best[0] - 1e-9: best = (v, q)
    return best[1]

# ---------------------------------------------------------------- compressors
def xz(b): return len(lzma.compress(b, preset=9))
def zs(b): return len(subprocess.run(['zstd', '-19', '-c', '--single-thread'], input=b, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL).stdout)

def shuffle(x, q, delta):
    rows = len(x) // q
    m = x[:rows * q].reshape(rows, q)
    if delta:
        d = np.empty_like(m); d[0] = m[0]; d[1:] = m[1:] - m[:-1]; m = d
    return m.T.tobytes() + x[rows * q:].tobytes()

def pack(x, q):
    hdr, payload = forward(x, q)
    assert np.array_equal(inverse(hdr, payload), x)        # lossless
    return hdr, payload

def segmented(x, block=1 << 16):
    """per-block detection for drifting strides; one stream, per-block headers."""
    hdrs, pay = b'', b''
    qs = []
    for a in range(0, len(x), block):
        seg = x[a:a + block]
        q = detect(seg, qmax=1024, sample=block)
        h, p = pack(seg, q); hdrs += h; pay += p; qs.append(q)
    return hdrs, pay, qs

# ---------------------------------------------------------------- synthetic data
def walk(rng, n, step, dtype, base=0):
    return (base + np.cumsum(rng.normal(0, step, n))).astype(dtype)

def records(rng, rows, layout):
    """layout: list of field kinds -> structured little-endian records, returns bytes matrix."""
    cols = []
    t = np.arange(rows)
    for kind in layout:
        if kind == 'ts':   v = (1_700_000_000_000 + 10 * t + rng.integers(0, 3, rows).cumsum()).astype('<u8')
        elif kind == 'ctr': v = (t & 0xFFFF).astype('<u2')
        elif kind == 'i16': v = (walk(rng, rows, 9, np.float64) + 800 * np.sin(t / rng.uniform(20, 200)) + rng.normal(0, 3, rows)).astype('<i2')
        elif kind == 'i24': v = None
        elif kind == 'f32': v = (20 + np.cumsum(rng.normal(0, 0.01, rows))).astype('<f4')
        elif kind == 'f64': v = (1e3 + np.cumsum(rng.normal(0, 0.5, rows))).round(2).astype('<f8')
        elif kind == 'flag': v = (rng.random(rows) < 0.02).astype('u1') * rng.integers(1, 8, rows).astype('u1')
        elif kind == 'enum': v = np.repeat(rng.integers(0, 5, rows // 50 + 1), 50)[:rows].astype('u1')
        elif kind == 'noise': v = rng.integers(0, 256, rows).astype('u1')
        elif kind == 'adc12': v = (2048 + 300 * np.sin(t / 7.3) + rng.normal(0, 20, rows)).clip(0, 4095).astype('<u2')
        if kind == 'i24':
            w = (walk(rng, rows, 300, np.float64)).astype('<i4')
            cols.append(w.view('u1').reshape(rows, 4)[:, :3]); continue
        cols.append(v.view('u1').reshape(rows, -1))
    return np.concatenate(cols, axis=1)

def datasets(seed=7):
    rng = np.random.default_rng(seed); out = {}
    L1 = ['ts', 'ctr', 'i16', 'i16', 'i16', 'i24', 'f32', 'flag', 'enum', 'adc12']           # 8+2+6+3+4+1+1+2 = 27
    m = records(rng, 60000, L1); out['sensors W=27'] = (m.ravel().copy(), [m.shape[1]])
    L2 = ['ctr', 'i16', 'i16', 'adc12', 'adc12', 'i24', 'flag']                               # 2+4+4+3+1 = 14
    m = records(rng, 16 * 6000, L2); W = m.shape[1]
    fr = m.reshape(6000, 16 * W)
    hdr = np.concatenate([np.tile(np.frombuffer(b'\x1a\xcf\xfc\x1d', np.uint8), (6000, 1)),
                          np.arange(6000).astype('<u4').view('u1').reshape(6000, 4),
                          rng.integers(0, 256, (6000, 4)).astype('u1')], axis=1)
    x = np.concatenate([hdr, fr], axis=1); out[f'nested W={W} in frames of {x.shape[1]}'] = (x.ravel().copy(), [W, x.shape[1]])
    parts = []; ws = []
    for lay in (['ts', 'i16', 'i16', 'f32', 'flag'], ['ts', 'i16', 'i16', 'i16', 'i24', 'f32', 'flag', 'adc12', 'enum'], ['ts', 'ctr', 'i16', 'f32', 'f32', 'enum', 'flag']):
        m = records(rng, 25000, lay); parts.append(m.ravel()); ws.append(m.shape[1])
    out[f'drift W={ws}'] = (np.concatenate(parts), ws)
    m = records(rng, 3000, ['ts'] + ['f32'] * 150 + ['i16'] * 60 + ['flag'] * 11)             # 8+600+120+11 = 739
    out['wide W=739'] = (m.ravel().copy(), [m.shape[1]])
    # controls with no record structure
    words = [bytes(rng.integers(97, 123, rng.integers(2, 9)).astype('u1')) for _ in range(3000)]
    idx = rng.zipf(1.3, 250000) % 3000
    out['control: zipf text'] = (np.frombuffer(b' '.join(words[i] for i in idx), np.uint8).copy(), [1])
    out['control: random bytes'] = (rng.integers(0, 256, 1 << 20).astype('u1'), [1])
    return out

def apc1(x):
    sys.path.insert(0, '/Users/collier/projects/fingerboard-game-signals/crease/signals')
    try:
        import codec
        t = time.time(); r = codec.trials(x.tobytes()); return len(r['full']), time.time() - t
    except Exception as e:
        return None, 0.0

def main():
    print('sizes in bytes; every "mine"/"oracle+cols" figure includes its header; all transforms round-trip checked')
    for name, (x, ws) in datasets().items():
        n = len(x); res = {}
        t = time.time(); res['xz -9 raw'] = xz(x.tobytes()); txz = time.time() - t
        res['zstd -19 raw'] = zs(x.tobytes())
        # blosc/bitshuffle-style fixed strides, best of 2/4/8 x {plain, delta}: favourable (post hoc best)
        res['xz best fixed shuffle 2/4/8 +-delta'] = min(xz(shuffle(x, q, d)) for q in (2, 4, 8) for d in (0, 1))
        res['zstd best fixed shuffle 2/4/8 +-delta'] = min(zs(shuffle(x, q, d)) for q in (2, 4, 8) for d in (0, 1))
        # oracle stride, conventional shuffle with global delta on/off
        res['xz ORACLE stride, global +-delta'] = min(xz(shuffle(x, q, d)) for q in ws for d in (0, 1))
        res['zstd ORACLE stride, global +-delta'] = min(zs(shuffle(x, q, d)) for q in ws for d in (0, 1))
        # oracle stride with my per-column delta chooser
        o = [pack(x, q) for q in ws]
        res['xz ORACLE stride + per-column delta'] = min(len(h) + xz(p) for h, p in o)
        res['zstd ORACLE stride + per-column delta'] = min(len(h) + zs(p) for h, p in o)
        t = time.time(); q = detect(x); tdet = time.time() - t
        h, p = pack(x, q)
        res[f'xz MINE detected q={q}'] = len(h) + xz(p)
        res[f'zstd MINE detected q={q}'] = len(h) + zs(p)
        t = time.time(); hs, ps, qs = segmented(x); tseg = time.time() - t
        res['xz MINE segmented 64KiB blocks'] = len(hs) + xz(ps)
        res['zstd MINE segmented 64KiB blocks'] = len(hs) + zs(ps)
        res['xz MINE auto (smaller of global/segmented, +1 byte)'] = 1 + min(len(h) + xz(p), len(hs) + xz(ps))
        if len(ws) == 3:      # drift: oracle that knows the true segment boundaries and widths
            hh, pp = b'', b''
            for i, w in enumerate(ws):
                seg = x[sum(25000 * v for v in ws[:i]):sum(25000 * v for v in ws[:i + 1])]
                h2, p2 = pack(seg, w); hh += h2; pp += p2
            res['xz ORACLE true segments+strides, per-column delta'] = len(hh) + xz(pp)
            res['zstd ORACLE true segments+strides, per-column delta'] = len(hh) + zs(pp)
        a, ta = apc1(x)
        if a: res['APC1 (Codex codec, xz inside)'] = a
        print(f'\n== {name}: n={n}  true strides {ws}  detected {q}  segment strides {sorted(set(qs))}')
        print(f'   time: xz-9 {txz:.2f}s  detector {tdet:.3f}s  segmented detector+transform {tseg:.2f}s  APC1 {ta:.1f}s')
        for k, v in res.items(): print(f'   {v:>9d}  {v / n:6.3f}  {k}')

if __name__ == '__main__': main()
