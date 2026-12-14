"""Referee's own implementation of Sections 2-5 of all-words.tex (not Codex's code).

Everything is parametrised so the mechanism can be made to fire at runnable sizes:
C (cells), s, R (neighbourhood radius in cells; the tex uses 9), P or a forced depth,
minimum number of offsets, number of recursion levels.  Every inequality the tex
asserts along the way is checked with assert or recorded in the log.
"""
import math, random
import numpy as np
from packet import phase_r2l, phase_l2r, sep_ok, tail_ok

FLIP = {"M": "V", "V": "M"}


def depth_from_density(N, m, P):
    """largest d with 2^d * lg(N/m) <= P  (exact integers)."""
    d, a, b = 0, N, m
    while a * a <= (b * b) << P:
        a, b, d = a * a, b * b, d + 1
    return d  # this is floor(lg(P/lg(N/m))) when >=1 ; 0 also if (N/m)^2 > 2^P


def find_cube(S, N, d, C, s, R=9, pick="max", rng=None, log=None):
    """Section 3.  S sorted int array within [0,N).  Returns (A, gaps) or None."""
    A = np.asarray(S, dtype=np.int64)
    lo, M = 0, N
    gaps, widths = [], []
    while len(gaps) < d:
        m = len(A)
        if m < 2 or M <= 1:
            return None
        w = -(-M // C)
        cell = (A - lo) // w
        cnt = np.bincount(cell)
        J = int(np.argmax(cnt))
        v = int(cnt[J])
        assert v * C >= m                       # tex: v >= m/C
        near = int(np.count_nonzero(np.abs(cell - J) <= R))
        if near * s > m:
            # concentration
            assert v * (2 * R + 1) * s > m      # tex: v > m/(19 s)
            if log is not None:
                log.append(("conc", M, m, w, v))
            if M >= C:
                # density gain >= C/(2(2R+1)s)
                assert v * M * 2 * (2 * R + 1) * s >= C * m * w
            if w == M:
                return None
            A = A[cell == J]
            lo, M = lo + J * w, w
            continue
        out = m - near
        assert out * s >= (s - 1) * m           # at least (1-1/s) m outside
        thr = -(-(v * out) // (M + w))          # ceil(v*out/(M+w))
        if thr < 1:
            return None
        # counts[h] = #{x in J : x+h in A}, by FFT correlation over the interval
        Lf = 1 << (2 * M + 2).bit_length()
        ia = np.zeros(Lf); ia[A - lo] = 1
        ij = np.zeros(Lf); ij[A[cell == J] - lo] = 1
        corr = np.rint(np.fft.irfft(np.fft.rfft(ia) * np.conj(np.fft.rfft(ij)), Lf)).astype(np.int64)
        hs = np.concatenate([np.arange(0, M), np.arange(-M, 0)])
        cts = np.concatenate([corr[:M], corr[Lf - M:]])
        okm = (np.abs(hs) >= (R - 1) * w) & (cts >= thr)
        # the averaging claim of the tex: some |h|>=R*w+1 (pairs with outside points only) reaches thr
        io = np.zeros(Lf); io[A[np.abs(cell - J) > R] - lo] = 1
        corr_o = np.rint(np.fft.irfft(np.fft.rfft(io) * np.conj(np.fft.rfft(ij)), Lf)).astype(np.int64)
        assert corr_o.sum() == v * out
        cto = np.concatenate([corr_o[:M], corr_o[Lf - M:]])
        nz = hs[cto > 0]
        assert len(nz) and np.abs(nz).min() >= R * w + 1 - (w - 1) - 0 and np.abs(nz).min() > (R - 1) * w
        assert len(np.unique(nz)) <= M + w      # tex: at most M+w signed differences
        assert cto.max() >= thr                 # averaging bound holds
        assert okm.any()
        cand = np.nonzero(okm)[0]
        if pick == "max":
            k = cand[np.argmax(cts[cand])]
        elif pick == "neg":
            k = cand[np.argmin(hs[cand])]
        elif pick == "near":
            k = cand[np.argmin(np.abs(hs[cand]) * 2 + (hs[cand] < 0))]
        else:
            k = rng.choice(cand.tolist())
        h = int(hs[k])
        X = A[cell == J]
        present = np.zeros(M + 1, dtype=bool); present[A - lo] = True
        tgt = X + h - lo
        good = (tgt >= 0) & (tgt < M)
        good[good] &= present[tgt[good]]
        lower = X[good] + min(0, h)
        mp = len(lower)
        assert mp == cts[k] and mp >= thr
        # tex display: m' >= v(1-1/s)m/(M+w)
        assert mp * (M + w) * s >= v * (s - 1) * m
        # density bound: rho' >= (1-1/s) rho^2 / ((1+C/M)(1+w/M))
        assert mp * s * (M + C) * (M + w) >= w * (s - 1) * m * m
        if log is not None:
            log.append(("pair", M, m, w, v, h, mp))
        A = np.sort(lower)
        lo, M = lo + J * w + min(0, h), w
        assert A.min() >= lo and A.max() < lo + w
        gaps.append(abs(h)); widths.append((lo, w))
    # Separation (end of Section 3): all later subset sums applied to final bases stay in each interval
    for i, (l, w) in enumerate(widths):
        later = sum(gaps[i + 1:])
        assert A.min() >= l and A.max() + later <= l + w - 1
        assert gaps[i] >= (R - 1) * w
    return A, gaps


def fan(A):
    """'Choosing the offsets' (Section 4).  Returns (indices starting with pivot b, side),
    side=+1: chosen points below b (right-to-left phase), -1: above b."""
    A = np.sort(np.asarray(A, dtype=np.int64))
    rec = {1: [], -1: []}
    nbis = 0
    size0 = len(A)
    while len(A) > 1:
        lo, hi = int(A[0]), int(A[-1])
        mid = (lo + hi) // 2
        k = int(np.searchsorted(A, mid, side="right"))
        nbis += 1
        if k >= len(A) - k:
            rec[-1].append(hi); A = A[:k]
        else:
            rec[1].append(lo); A = A[k:]
    b = int(A[0])
    assert (1 << nbis) >= size0                      # at least lg|A| bisections
    side = 1 if len(rec[1]) >= len(rec[-1]) else -1
    shift = 2 if side == 1 else 1
    idx, prev, last_acc, cand_i = [b], shift, -1, 0
    lst = rec[side][::-1]                            # nearest to farthest
    assert all(abs(x - b) < abs(y - b) for x, y in zip(lst, lst[1:]))
    for ci, i in enumerate(lst):
        jump = 6 * abs(i - idx[-1])
        if jump > prev:
            idx.append(i); prev = jump
            assert ci - last_acc <= 3                # tex: within three further candidates
            last_acc = ci
    assert len(lst) - 1 - last_acc < 3
    assert len(idx) >= 1 + -(-len(lst) // 3)
    assert 2 * len(lst) >= nbis
    return idx, side


class Compiler:
    def __init__(self, word, C, s, R=9, P=None, depth=None, tails=1, levels=3, thr_num=0,
                 pick="max", seed=0, minlen=24, max_batches=None):
        self.max_batches = max_batches
        self.word, self.n = word, len(word)
        self.C, self.s, self.R, self.P, self.depth = C, s, R, P, depth
        self.tails, self.levels, self.pick = tails, levels, pick
        self.rng = random.Random(seed)
        self.minlen = minlen
        self.program = []          # list of phases (global coordinates)
        self.meta = []             # per phase: dict(kind, origin, scale, hits(global set) ...)
        self.stats = dict(batches=0, singles=0, background=0, conc=0, pair=0, negshift=0,
                          r2l=0, l2r=0, maxd=0, maxr=0, fail_cube=0, fail_tails=0, sites_by_batch=0,
                          hist={})
        self.log = []

    def put(self, origin, scale, phase, **meta):
        self.program.append([(origin + scale * h, side, face) for h, side, face in phase])
        meta.update(origin=origin, scale=scale)
        self.meta.append(meta)

    def single(self, g):
        self.program.append([(g, "R", self.word[g - 1])])
        self.meta.append(dict(kind="single", origin=0, scale=1))
        self.stats["singles"] += 1

    def lane(self, origin, scale, m, f):
        X = lambda i: f + 6 * i
        count = len(range(f, m + 1, 6))
        N = len(range(f, m - 3, 6))          # X(i)+4 <= m
        if count > N:
            self.single(origin + scale * X(N))
        if N == 0:
            return
        tgt = np.array([self.word[origin + scale * X(i) - 1] == "M" for i in range(N)])
        maj = "M" if 2 * int(tgt.sum()) >= N else "V"
        mino = FLIP[maj]
        j = 0
        while j < N:
            e = (N - j).bit_length() - 1
            H = [6 << i for i in reversed(range(e))]
            Bc = X(j) + 2
            assert sep_ok(H, [2]) and Bc - 2 >= 1 and Bc + sum(H) + 2 <= m
            self.put(origin, scale, phase_r2l(Bc, H, [2], maj), kind="background",
                     lane=f, fwd=[X(j + k) for k in range(1 << e)])
            self.stats["background"] += 1
            j += 1 << e
        edge = 2 * (-(-N // self.C)) + 1
        bad = np.nonzero(tgt != (maj == "M"))[0]
        inner = bad[(bad >= edge) & (bad <= N - 1 - edge)]
        outer = bad[(bad < edge) | (bad > N - 1 - edge)]
        S = inner.copy()
        while len(S):
            mS = len(S)
            if self.max_batches is not None and self.stats['batches'] >= self.max_batches:
                break
            d = self.depth if self.depth is not None else depth_from_density(N, mS, self.P)
            if d < 1:
                break
            lg = []
            got = find_cube(S, N, d, self.C, self.s, self.R, self.pick, self.rng, lg)
            for rec in lg:
                self.stats[rec[0]] += 1
                if rec[0] == "pair" and rec[5] < 0:
                    self.stats["negshift"] += 1
            if got is None:
                self.stats["fail_cube"] += 1
                break
            A, gaps = got
            idx, side = fan(A)
            if len(idx) < self.tails:
                self.stats["fail_tails"] += 1
                break
            b = idx[0]
            H = [6 * g for g in gaps]
            if side == 1:
                Bc = X(b) + 2
                t = [2 + 6 * (b - i) for i in idx]
            else:
                Bc = X(b) - 1
                t = [1 + 6 * (i - b) for i in idx]
            D, T = sum(H), t[-1]
            # Section 5 claims
            assert sep_ok(H, t), (H, t)
            assert tail_ok(t), t
            assert 1 <= Bc - T and Bc + D + T <= m, (Bc, T, D, m)
            hits = np.array(sorted(i + u for i in idx for u in _sums(gaps)), dtype=np.int64)
            assert len(hits) == len(idx) << d and len(np.unique(hits)) == len(hits)
            assert np.isin(hits, S).all()
            ph = (phase_r2l if side == 1 else phase_l2r)(Bc, H, t, mino)
            self.put(origin, scale, ph, kind="batch", lane=f, d=d,
                     fwd=[X(int(i)) for i in hits], r=len(idx))
            S = np.setdiff1d(S, hits, assume_unique=True)
            st = self.stats
            st["batches"] += 1; st["sites_by_batch"] += len(hits)
            st["r2l" if side == 1 else "l2r"] += 1
            st["maxd"] = max(st["maxd"], d); st["maxr"] = max(st["maxr"], len(idx))
            st["hist"][d] = st["hist"].get(d, 0) + 1
        for i in list(outer) + list(S):
            self.single(origin + scale * X(int(i)))

    def visit(self, origin, scale, m, level):
        if m < 2 or level == self.levels or m < self.minlen:
            for i in range(1, m + 1):
                self.single(origin + scale * i)
            return
        for f in (2, 5):
            self.lane(origin, scale, m, f)
        self.visit(origin, 3 * scale, m // 3, level + 1)
        self.visit(origin - 2 * scale, 3 * scale, (m + 2) // 3, level + 1)

    def compile(self):
        self.visit(0, 1, self.n, 0)
        return self.program


def _sums(g):
    out = [0]
    for x in g:
        out += [y + x for y in out]
    return out
