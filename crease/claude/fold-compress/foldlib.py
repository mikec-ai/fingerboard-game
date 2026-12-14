"""Model A tools (infinite integer line, sites 1..n, all layers, complete resets, last write wins).

replay()        dense full-line referee, written from the model statement only; it does NOT use the
                half-line normal form, so it is an independent check of everything built on that.
half_phase()    the half-line normal form of one phase (REPORT Lemma 1).
stamp_plan()    hinge list of a stamp phase (REPORT Lemma 4).
universal()     the O(n / log n) construction (REPORT Theorem 2), carried variant.
Signs: +1 = M (mark true in Reset.lean: sense agrees with a rising layer), -1 = V, 0 = blank.
A program is a list of phases; a phase is a list of turns (H, sense) with H an absolute world
position; every turn reflects the part of the paper to the LEFT of H (moving the other side gives a
mirror image and nothing new).
"""
import numpy as np

class Illegal(Exception): pass

def replay(n, program, strict=False, ink=None):
    """Returns ink[1..n] after running the program from blank (or from `ink`). Raises Illegal."""
    if ink is None: ink = np.zeros(n + 2, dtype=np.int8)
    for phase in program:
        p = np.arange(n + 2, dtype=np.int64)          # p[0], p[n+1] are the first points of the two rays
        for (H, s) in phase:
            if H != int(H): raise Illegal('non-integer hinge')
            # the two rays {p0 + t(p0-p1)}, {p[n+1] + t(p[n+1]-p[n])}, t >= 0, must miss the hinge
            if (H - p[0]) * (p[0] - p[1]) >= 0: raise Illegal('crease outside 1..n (left ray)')
            if (H - p[n + 1]) * (p[n + 1] - p[n]) >= 0: raise Illegal('crease outside 1..n (right ray)')
            at = np.nonzero(p[1:n + 1] == H)[0] + 1
            straight = p[at - 1] != p[at + 1]
            if strict and not straight.all(): raise Illegal('old tip on the hinge (strict)')
            at = at[straight]
            if len(at) == 0: raise Illegal('turn creases nothing')
            rising = p[at - 1] < p[at]
            ink[at] = np.where(rising, s, -s)
            p = np.where(p < H, 2 * H - p, p)
    return ink

def half_phase(hinges, senses, D):
    """One phase seen from its centre: material distance d = 0..D, tip at 0. Returns signs on the
    right arm (site c+d gets z[d]); the left arm site c-d gets -z[d]."""
    p = np.arange(D + 2, dtype=np.int64); z = np.zeros(D + 2, dtype=np.int8); last = 0
    for H, s in zip(hinges, senses):
        assert H > last; last = H
        for d in np.nonzero(p[1:D + 1] == H)[0] + 1:
            if p[d - 1] != p[d + 1]:
                assert z[d] == 0
                z[d] = s if p[d - 1] < p[d] else -s
        p = np.where(p < H, 2 * H - p, p)
    return z[:D + 1]

def stamp_plan(xs, G, rho):
    """Half-line hinges of a stamp phase with centres xs (multiples of 2G, gaps >= 4G, xs[0] >= 2G)
    and arm length rho < G.  Returns (hinges, number_of_stacking_hinges)."""
    hs = []; e = 0; k = len(xs)
    for i in range(k):
        P = xs[i]
        if i < k - 1:
            y = xs[i + 1]
            lim = (xs[i + 2] - y - G) if i + 2 < k else None
            while lim is not None and P - e > lim:            # compaction (corridor halving on the grid)
                h = e + ((P - G - e) // (2 * G)) * G
                assert h > e
                hs.append(h); e = h
            hs.append((P + y) // 2); e = (P + y) // 2           # chain hinge
        else:
            hs.append(P); e = P                                # fold the stack about its common centre
    st = len(hs)
    hs += [xs[-1] + t for t in range(1, rho + 1)]               # unit roll
    return hs, st

def mono_chains(X):
    """Constructive cups-and-caps: returns (c_inc, c_dec), a chain with nondecreasing gaps and one
    with nonincreasing gaps, with C(len(c_inc)+len(c_dec)-2, len(c_inc)-1) >= len(X)."""
    if len(X) <= 2: return list(X), list(X)
    a, b = X[0], X[-1]; mid = (a + b) / 2
    L = [x for x in X if x <= mid]; Rr = [x for x in X if x > mid]
    il, dl = mono_chains(L); ir, dr = mono_chains(Rr)
    inc = max([il + [b], ir], key=len); dec = max([[a] + dr, dl], key=len)
    return inc, dec

def universal(w, G=4, kmin=3, kmax=64, chain='mono', stats=None):
    """w: sequence of +1/-1 (index 0 = site 1). Returns a program (carried variant) writing w."""
    n = len(w); prog = []
    if stats is None: stats = {}
    for key in ('stamp_phases', 'stamp_turns', 'stamps', 'singles', 'compactions'): stats.setdefault(key, 0)
    def single(site):
        prog.append([(site, int(w[site - 1]))]); stats['singles'] += 1
    def solve(a, q, m):                      # sites a, a+q, ..., a+(m-1)q ; normalised index i <-> a+(i-1)q
        A = lambda i: a + (i - 1) * q
        if m <= 0: return
        if m < 12 * G:
            for i in range(1, m + 1): single(A(i))
            return
        c = (m + 2) // 2; R = m - c
        v = lambda d: w[A(c + d) - 1]
        pools = {}
        x = 2 * G
        while x + G - 1 <= R:
            pools.setdefault((x % (4 * G), tuple(v(x + t) for t in range(1, G))), []).append(x); x += 2 * G
        done = set()
        for (res, u), X in pools.items():
            X = list(X)
            while len(X) >= kmin:
                if chain == 'mono':
                    inc, dec = mono_chains(X); ch = max([inc, dec], key=len)[:kmax]
                else:
                    ch = X[:kmax]
                if len(ch) < kmin: break
                hs, st = stamp_plan(ch, G, G - 1)
                if chain == 'mono':     # turn bound used in the proof of Theorem 2
                    import math
                    assert st - len(ch) <= 2 * len(ch) + 3 * math.log2(R / G + 2) + 1
                ph = [(A(c), 1)] + [(A(c) + q * h, 1) for h in hs[:st]] + [(A(c) + q * h, int(s)) for h, s in zip(hs[st:], u)]
                prog.append(ph); stats['stamp_phases'] += 1; stats['stamp_turns'] += len(ph); stats['stamps'] += len(ch)
                stats['compactions'] += st - len(ch)
                for xx in ch:
                    for t in range(1, G): done.add(xx + t)
                S = set(ch); X = [xx for xx in X if xx not in S]
        junk = [0] + list(range(G, 2 * G))
        for d in range(1, R + 1):
            if d % (2 * G) not in junk and d not in done: single(A(c + d))
        for r in junk:                       # residue classes d = r mod 2G, d >= 1: recursive, dilated
            d0 = r if r >= 1 else 2 * G
            if d0 <= R: solve(A(c + d0), q * 2 * G, (R - d0) // (2 * G) + 1)
        single(A(c))
        solve(a, q, c - 1)
    solve(1, 1, n)
    return prog

def cost(program): return sum(len(ph) for ph in program)

def pf_phase(c, q, j, sense0=1, sense=1):
    """Paperfolding phase at scale q: centre c, half-line hinges q(2^j - 2^(j-i)), i = 1..j.
    Writes every site c + q d, 0 < |d| < 2^j, and c."""
    return [(c, sense0)] + [(c + q * (2 ** j - 2 ** (j - i)), sense) for i in range(1, j + 1)]

def pf_majority(w):
    """F(w) <= n/2 + log2(n+1)^2 in BOTH variants (Prop. 3; the all-layers bound of Ito, Kiyomi,
    Imahori, Uehara 2009 transplanted to model A): cut 1..n into blocks of length 2^k - 1, fold each
    block in half k-1 times choosing every sense by majority, then repair single sites."""
    n = len(w); prog = []; a = 1
    while a <= n:
        k = 1
        while 2 ** (k + 1) - 1 <= n - a + 1: k += 1
        L = 2 ** k - 1; c = a + 2 ** (k - 1) - 1; j = k - 1
        hs = [2 ** j - 2 ** (j - i) for i in range(1, j + 1)]
        base = half_phase(hs, [1] * j, 2 ** j - 1) if j else [0]
        senses = []
        for i in range(1, j + 1):
            sc = sum(base[d] * (w[c + d - 1] - w[c - d - 1]) for d in range(1, 2 ** j) if (d >> (j - i)) & 1 and d % (2 ** (j - i)) == 0)
            senses.append(1 if sc >= 0 else -1)
        prog.append([(c, int(w[c - 1]))] + [(c + h, s) for h, s in zip(hs, senses)])
        for d in range(1, 2 ** j):
            i = j - ((d & -d).bit_length() - 1); s = senses[i - 1] * base[d]
            if s != w[c + d - 1]: prog.append([(c + d, int(w[c + d - 1]))])
            if -s != w[c - d - 1]: prog.append([(c - d, int(w[c - d - 1]))])
        a += L
    return prog
