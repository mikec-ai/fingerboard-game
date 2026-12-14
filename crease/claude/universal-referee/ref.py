"""Referee replays for Model A, written from the model statement only (no import of foldlib.replay).

A program is a list of phases; a phase is a list of turns (H, sense) or (H, sense, side) with H an
integer world hinge, sense = +1/-1 and side = 'L' (default: everything with world position < H is
reflected) or 'R'.  Three independent implementations:

  literal()  the model verbatim on a long finite piece of the line: material -W..n+1+W as an array of
             world positions, no formula for the rays.  Only valid while W exceeds every distance that
             can occur; the caller chooses W (small tests only).
  seg()      exact on the infinite line.  The state is a list of maximal straight pieces
             (lo, hi, X, PX, D): material lo..hi, world(j) = PX + D*(j - X); lo = -INF / hi = +INF for
             the two rays.  Pure Python.
  seg_np()   the same with numpy arrays (for phases with very many pieces).

Rules: a phase starts flat (world(j) = j).  At a turn every material point on the hinge whose two
neighbours are on opposite sides (straight) is creased; it must be a site 1..n, else Illegal.  It gets
sense if its layer is rising (world(j-1) < world(j)), else -sense; last write wins.  A point on the
hinge whose neighbours coincide (a tip, folded earlier in the phase) is not written (carried); with
strict=True it is Illegal.  A turn that creases nothing is Illegal unless allow_idle.
"""
import numpy as np
INF = 1 << 60
class Illegal(Exception): pass

def _turn(t):
    if len(t) == 2: return t[0], t[1], 'L'
    return t

def literal(n, program, W, strict=False, ink=None, allow_idle=False):
    ink = dict(ink or {})
    for phase in program:
        mat = np.arange(-W, n + 2 + W, dtype=np.int64)      # material coordinates
        p = mat.copy()
        for t in phase:
            H, s, side = _turn(t)
            if H != int(H): raise Illegal('non-integer hinge')
            if abs(H - p[W]) >= W or abs(H - p[W + n + 1]) >= W: raise RuntimeError('W too small for the literal referee')
            idx = np.nonzero(p[1:-1] == H)[0] + 1
            fresh = 0
            for i in idx:
                if p[i - 1] == p[i + 1]:
                    if strict: raise Illegal('old tip on hinge')
                    continue
                j = int(mat[i])
                if not 1 <= j <= n: raise Illegal('crease outside 1..n')
                ink[j] = s if p[i - 1] < p[i] else -s; fresh += 1
            if not fresh and not allow_idle: raise Illegal('turn creases nothing')
            mv = p < H if side == 'L' else p > H
            p = np.where(mv, 2 * H - p, p)
    return ink

def seg(n, program, strict=False, ink=None, allow_idle=False, stats=None, on_crease=None):
    ink = {} if ink is None else ink
    for pi, phase in enumerate(program):
        S = [(-INF, INF, 0, 0, 1)]
        for t in phase:
            H, s, side = _turn(t)
            if H != int(H): raise Illegal('non-integer hinge')
            T = []; fresh = 0; tips = 0
            for (lo, hi, X, PX, D) in S:
                j = X + D * (H - PX)
                if lo < j < hi:
                    if not 1 <= j <= n: raise Illegal(f'crease outside 1..n at material {j}')
                    ink[j] = s * D; fresh += 1
                    if on_crease: on_crease(pi, j)
                    T.append((lo, j, j, H, D)); T.append((j, hi, j, H, D))
                else:
                    if j == lo or j == hi: tips += 1
                    T.append((lo, hi, X, PX, D))
            if tips and strict: raise Illegal('old tip on hinge')
            if not fresh and not allow_idle: raise Illegal('turn creases nothing')
            if stats is not None: stats['tip_touches'] = stats.get('tip_touches', 0) + tips // 2; stats['turns'] = stats.get('turns', 0) + 1; stats['maxseg'] = max(stats.get('maxseg', 0), len(T))
            S = []
            for (lo, hi, X, PX, D) in T:
                e = 1 if hi > X else -1                      # doubled world coordinate of a point half a step inside
                left = 2 * PX + D * e < 2 * H
                if left == (side == 'L'): S.append((lo, hi, X, 2 * H - PX, -D))
                else: S.append((lo, hi, X, PX, D))
    return ink

def seg_np(n, program, strict=False, ink=None, allow_idle=False):
    """ink is a numpy int8 array of length n+2 (index = site)."""
    if ink is None: ink = np.zeros(n + 2, dtype=np.int8)
    for phase in program:
        lo = np.array([-INF]); hi = np.array([INF]); X = np.array([0]); PX = np.array([0]); D = np.array([1])
        for t in phase:
            H, s, side = _turn(t)
            if H != int(H): raise Illegal('non-integer hinge')
            j = X + D * (H - PX)
            inter = (lo < j) & (j < hi)
            if strict and (((j == lo) | (j == hi)).any()): raise Illegal('old tip on hinge')
            jj = j[inter]
            if len(jj) == 0 and not allow_idle: raise Illegal('turn creases nothing')
            if len(jj) and (jj.min() < 1 or jj.max() > n): raise Illegal('crease outside 1..n')
            ink[jj] = (s * D[inter]).astype(np.int8)
            # split
            lo2 = np.concatenate([lo[~inter], lo[inter], jj]); hi2 = np.concatenate([hi[~inter], jj, hi[inter]])
            X2 = np.concatenate([X[~inter], jj, jj]); PX2 = np.concatenate([PX[~inter], np.full(2 * len(jj), H, dtype=np.int64)])
            D2 = np.concatenate([D[~inter], D[inter], D[inter]])
            e = np.where(hi2 > X2, 1, -1)
            left = 2 * PX2 + D2 * e < 2 * H
            mv = left if side == 'L' else ~left
            PX2 = np.where(mv, 2 * H - PX2, PX2); D2 = np.where(mv, -D2, D2)
            lo, hi, X, PX, D = lo2, hi2, X2, PX2, D2
    return ink

def cost(program): return sum(len(ph) for ph in program)
def as_word(ink, n): return [ink.get(j, 0) for j in range(1, n + 1)]
