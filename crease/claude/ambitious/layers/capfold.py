"""K-capped folding in model A (infinite integer line, sites 1..n, whole-side all-layers turns,
complete free resets, last write wins, CARRIED tips).

The cap.  A turn may crease at most K straight layers ("crease cap"): the number of sites that
lie on the hinge and are straight there.  Old tips lying on the hinge are not bent again and do
not count.  A second, stricter measure is only *reported*: the peak stack thickness (largest number
of layers over any unit interval at any time).

Contents
  replay()          dense referee written from the model statement, with the cap and thickness
  stack_units()     hinges (in panel units) that pile N equal panels in <= 2 lg N turns
  group_phase()     ONE phase that performs a roll of radius rho about N centres spaced 2P apart
  uniform()         program for M^n with at most K straight layers per turn  (Theorem U)
  twist()           uniform program -> pleat program (same hinges, same layer counts)
  majority()        heuristic for arbitrary words: pile N panels, roll by majority, repair singly
  lower_bound()     exact optimum of the counting game (Theorem L): a rigorous lower bound
A program is a list of phases; a phase is a list of (H, sense); every turn reflects the part of
the paper to the LEFT of H.  Signs: +1 = M, -1 = V.
"""
import sys, math
from functools import lru_cache
import numpy as np

sys.setrecursionlimit(100000)

class Illegal(Exception):
    pass

# ----------------------------------------------------------------------------- referee
def replay(n, program, K=None, strict=False, thickness=False):
    """Full-line dense replay.  Returns (ink[0..n+1], stats).  Raises Illegal on any violation,
    including a turn that creases more than K straight layers."""
    ink = np.zeros(n + 2, dtype=np.int8)
    st = dict(turns=0, phases=0, max_straight=0, max_tips=0, peak_thickness=1, writes=0)
    for phase in program:
        st['phases'] += 1
        p = np.arange(n + 2, dtype=np.int64)
        for (H, s) in phase:
            if H != int(H): raise Illegal('non-integer hinge')
            if s not in (1, -1): raise Illegal('bad sense')
            if (H - p[0]) * (p[0] - p[1]) >= 0: raise Illegal('crease outside 1..n (left ray)')
            if (H - p[n + 1]) * (p[n + 1] - p[n]) >= 0: raise Illegal('crease outside 1..n (right ray)')
            at = np.nonzero(p[1:n + 1] == H)[0] + 1
            straight = p[at - 1] != p[at + 1]
            tips = int((~straight).sum())
            if strict and tips: raise Illegal('old tip on the hinge (strict)')
            at = at[straight]
            if len(at) == 0: raise Illegal('turn creases nothing')
            if K is not None and len(at) > K: raise Illegal(f'cap exceeded: {len(at)} straight layers > K={K}')
            st['max_straight'] = max(st['max_straight'], len(at)); st['max_tips'] = max(st['max_tips'], tips)
            st['writes'] += len(at); st['turns'] += 1
            rising = p[at - 1] < p[at]
            ink[at] = np.where(rising, s, -s)
            p = np.where(p < H, 2 * H - p, p)
            if thickness:
                lo = np.minimum(p[:-1], p[1:]); lo = lo - lo.min()
                cnt = np.bincount(lo)
                # the two rays: after any turn both lie beyond every simulated point on the right
                st['peak_thickness'] = max(st['peak_thickness'], int(cnt.max()))
    return ink, st

def word(s):
    return np.array([1 if ch == 'M' else -1 for ch in s], dtype=np.int8)

def cost(program):
    return sum(len(ph) for ph in program)

# ----------------------------------------------------------------------------- building blocks
def stack_units(N):
    """Hinge distances (in panel units, from the phase centre) that pile panels 1..N of the
    half-line onto [N-1, N].  Even: fold in half.  Odd: one accordion step.  <= 2 lg N turns."""
    a = 0; out = []
    while N > 1:
        if N % 2 == 0: a += N // 2; N //= 2
        else: a += 1; N -= 1
        out.append(a)
    return out

def group_phase(y0, N, P, inner, roll_senses=None, stack_senses=None, c_sense=1):
    """One phase.  Centres y0, y0+2P, ..., y0+2(N-1)P.  `inner` is a roll radius rho (meaning the
    hinge offsets 1..rho) or an explicit increasing list of offsets in 1..P-1.
    Effect (Lemma S): whatever the single-centre phase "fold at y, then at y+h for h in inner"
    writes about y, this phase writes about every centre; besides that only the lattice sites
    y0 + jP, 0 <= j <= 2(N-1), are creased.  Turns: 1 + len(stack_units(N)) + len(inner)."""
    if isinstance(inner, int): inner = list(range(1, inner + 1))
    assert all(0 < h < P for h in inner)
    c = y0 + (N - 1) * P
    su = stack_units(N)
    if roll_senses is None: roll_senses = [1] * len(inner)
    if stack_senses is None: stack_senses = [1] * len(su)
    ph = [(c, c_sense)]
    ph += [(c + u * P, s) for u, s in zip(su, stack_senses)]
    ph += [(c + (N - 1) * P + h, sg) for h, sg in zip(inner, roll_senses)]
    return ph

def strict_schedule(P, c=3.0, w=6):
    """Cell schedule for the STRICT rule: moves (e, D) with D strictly convex from 0 (gaps
    g, g+1, g+2, ...), so no hinge ever meets a tip.  Offsets 0..b of the cell are right before
    a move; the move makes e+t right for every t in D (it needs e-t right: t <= e <= b)."""
    done = [False] * P; done[0] = done[1] = True; b = 1; moves = []
    while b < P - 1:
        g = max(1, int(round(c * math.sqrt(b)))); m = max(1, g // w)
        progressed = False
        for e in range(b, max(b - g - m, 0), -1):
            D = []; t = 0
            for j in range(m):
                t += g + j
                if t > e or e + t > P - 1: break
                D.append(t)
            if not any(not done[e + t] for t in D): continue
            while D and done[e + D[-1]]: D.pop()
            moves.append((e, D)); progressed = True
            for t in D: done[e + t] = True
        nb = b
        while nb < P - 1 and done[nb + 1]: nb += 1
        if nb == b:                                  # fallback: one site with a single inner hinge
            t = 1
            while not (t <= b and b + t <= P - 1 and not done[b + t]): t += 1
            moves.append((b, [t])); done[b + t] = True
            while nb < P - 1 and done[nb + 1]: nb += 1
        b = nb
    return moves

# ----------------------------------------------------------------------------- uniform word
class Uniform:
    """Planner + generator for M^m under crease cap K (carried).  T(m) is the planned cost; the
    generated program has exactly that many turns (asserted)."""
    def __init__(self, K, base_limit=600, N=None, Pmax=None, rhomax=None, strict=False):
        self.K = K; self.Pmax = Pmax; self.rhomax = rhomax      # rhomax bounds every roll (thickness)
        self.strict = strict; self._sched = {}
        self.kap = N if N is not None else max(1, K // 2)     # panels piled = centres per group
        if strict: self.kap = 1 << (self.kap.bit_length() - 1)   # strict piles are pure halvings
        self.base_limit = base_limit
        self._base = {}; self._teeth = {}; self._plan = {}
        self._build_base()

    # --- base: split / capped halving cascade (algorithm C of exact-constant, re-derived here)
    def _cascade(self, k):
        """Halving phase on 2^k - 1 sites, all senses M; returns (phase, teeth) where teeth are
        the arithmetic progressions (first, step, count) of sites left V."""
        if k in self._teeth: return self._teeth[k]
        m = 2 ** k - 1; c = 2 ** (k - 1); j = k - 1
        ph = [(c, 1)] + [(c + 2 ** j - 2 ** (j - i), 1) for i in range(1, j + 1)]
        ink, st = replay(m, [ph], strict=True)        # the cascade is legal under both rules
        assert (ink[1:m + 1] != 0).all()
        wrong = [i for i in range(1, m + 1) if ink[i] == -1]
        teeth = []
        for v in range(k - 1):
            t = [i for i in wrong if (i - c) % 2 ** (v + 1) == 2 ** v]
            if not t: continue
            step = t[1] - t[0] if len(t) > 1 else 1
            assert all(b - a == step for a, b in zip(t, t[1:]))
            teeth.append((t[0], step, len(t)))
        assert sum(t[2] for t in teeth) == len(wrong)
        self._teeth[k] = (ph, teeth, st['max_straight'])
        return self._teeth[k]

    def _build_base(self):
        U = self._base; how = self._how = {}
        U[0] = 0; U[1] = 1; how[1] = ('one',)
        for m in range(2, self.base_limit + 1):
            best = None
            k = m.bit_length()
            if 2 ** k - 1 == m:
                ph, teeth, layers = self._cascade(k)
                if layers <= self.K:
                    cst = k + sum(U[cnt] for _, _, cnt in teeth)
                    best = (cst, ('cascade', k))
            for a in range(1, m // 2 + 1):
                cst = U[a] + U[m - a]
                if best is None or cst < best[0]: best = (cst, ('split', a))
            U[m], how[m] = best

    def _emit_base(self, a, s, m, out):
        if m == 0: return
        h = self._how[m]
        if h[0] == 'one': out.append([(a + s, 1)]); return
        if h[0] == 'split':
            self._emit_base(a, s, h[1], out); self._emit_base(a + s * h[1], s, m - h[1], out); return
        ph, teeth, _ = self._cascade(h[1])
        out.append([(a + s * H, sg) for H, sg in ph])
        for first, step, cnt in teeth:
            self._emit_base(a + s * (first - step), s * step, cnt, out)

    # --- the capped scheme
    def steps(self, P):
        """Cell schedule: list of moves (e, inner hinge offsets).  Before a move offsets 0..e of
        every cell are right; after it e+t is right for every inner offset t.
        Carried: unit rolls, doubling.  Strict: strict_schedule()."""
        if P in self._sched: return self._sched[P]
        if self.strict:
            best = None
            for c in (2.0, 3.0, 4.5):
                for w in (3, 6, 12):
                    mv = strict_schedule(P, c, w)
                    cst = sum(1 + len(stack_units(self.kap)) + len(D) for _, D in mv)
                    if best is None or cst < best[0]: best = (cst, mv)
            out = best[1]
        else:
            b = 1; out = []
            while b < P - 1:
                rho = min(b, P - 1 - b)
                if self.rhomax: rho = min(rho, self.rhomax)
                out.append((b, list(range(1, rho + 1)))); b += rho
        self._sched[P] = out
        return out

    def _groups(self, cells):
        """Split a run of same-parity cells into groups (any size <= kap; powers of two if strict)."""
        out = []; i = 0
        while i < len(cells):
            g = min(self.kap, len(cells) - i)
            if self.strict: g = 1 << (g.bit_length() - 1)
            out.append(cells[i:i + g]); i += g
        return out

    def _scheme_cost(self, m, P):
        q = m // P
        tot = 0
        sizes = [len(g) for par in (0, 1) for g in self._groups(list(range(par, q, 2)))]
        over = sum(1 + len(stack_units(g)) for g in sizes)
        for (e, D) in self.steps(P):
            tot += over + len(sizes) * len(D)
        return tot

    def _candidates(self, m):
        c = set()
        P = 3
        if self.strict and m > 200000: P = 48
        while P <= m // 2:
            c.add(P); c.add(P + P // 2)
            P *= 2
        for q in (2 * self.kap, 4 * self.kap, 8 * self.kap):
            if q >= 2 and m // q >= 3: c.add(m // q)
        if self.Pmax: c = {x for x in c if x <= self.Pmax} | ({self.Pmax} if self.Pmax <= m // 2 else set())
        return sorted(x for x in c if 3 <= x <= m // 2)

    def T(self, m):
        if m in self._plan: return self._plan[m][0]
        best = (self._base[m], ('base',)) if m <= self.base_limit else None
        if self.K >= 4:
            for P in self._candidates(m):
                q = m // P
                cst = self._scheme_cost(m, P) + 2 * self.T(q) + self.T(m - q * P)
                if best is None or cst < best[0]: best = (cst, ('scheme', P))
        if m > self.base_limit:                           # two halves (F(uv) <= F(u) + F(v))
            cst = self.T(m // 2) + self.T(m - m // 2)
            if best is None or cst < best[0]: best = (cst, ('half',))
        if best is None or best[0] > m:                   # never worse than m single folds
            best = (m, ('singles',))
        self._plan[m] = best
        return best[0]

    def emit(self, a, s, m, out):
        """Append phases writing M on sites a + s*i, i = 1..m (forward time order)."""
        if m == 0: return
        self.T(m); how = self._plan[m][1]
        if how[0] == 'base': self._emit_base(a, s, m, out); return
        if how[0] == 'singles':
            for i in range(1, m + 1): out.append([(a + s * i, 1)])
            return
        if how[0] == 'half':
            self.emit(a, s, m // 2, out); self.emit(a + s * (m // 2), s, m - m // 2, out); return
        P = how[1]; q = m // P
        A = lambda i: a + s * i
        self.emit(A(q * P), s, m - q * P, out)                       # tail
        for (e, D) in reversed(self.steps(P)):
            for par in (1, 0):
                for grp in self._groups(list(range(par, q, 2))):
                    y0 = grp[0] * P + 1 + e
                    ph = group_phase(y0, len(grp), P, D)
                    out.append([(A(H), sg) for H, sg in ph])
        self.emit(A(2 - P), s * P, q, out)                           # seeds: offset 1 ...
        self.emit(A(1 - P), s * P, q, out)                           # ... and offset 0

def uniform(n, K, **kw):
    U = Uniform(K, **kw); out = []
    U.emit(0, 1, n, out)
    assert cost(out) == U.T(n)
    return out

def twist(program):
    """M^n program -> pleat (site i gets (-1)^(i+1)): flip the sense of every turn at an even hinge.
    All sites creased by a turn at H are congruent to H mod 2, so this is exact."""
    return [[(H, s if H % 2 else -s) for H, s in ph] for ph in program]

# ----------------------------------------------------------------------------- arbitrary words
def _effects(N, P, rho):
    """Sign pattern of group_phase(y0, N, P, rho) with all senses +1, as a list per turn of
    (offset from y0, sign)."""
    y0 = (2 * P) + rho + 2; span = y0 + 2 * (N - 1) * P + rho + 2 * P + 2
    ph = group_phase(y0, N, P, rho)
    eff = []
    for i in range(len(ph)):
        ink, _ = replay(span, [ph[:i + 1]])
        prev, _ = replay(span, [ph[:i]]) if i else (np.zeros(span + 2, dtype=np.int8), None)
        new = np.nonzero((ink != 0) & (prev == 0))[0]
        eff.append([(int(j) - y0, int(ink[j])) for j in new])
    return eff

def majority(w, K, N=None, P=None):
    """Heuristic for an arbitrary word under crease cap K: tile by groups of N centres (2N <= K),
    roll radius P-1, every sense by majority over the layers it creases, then single repairs."""
    n = len(w); kap = max(1, K // 2)
    if K < 2: return [[(i, int(w[i - 1]))] for i in range(1, n + 1)]
    best = None
    Ns = [N] if N else sorted({x for x in (1, 2, 3, 4, 6, 8, 12, 16) if x <= kap})
    Ps = [P] if P else [4, 8, 16, 32, 64]
    for N_ in Ns:
        for P_ in Ps:
            if 2 * N_ * P_ > n and (best is not None): continue
            prog = _majority_once(w, N_, P_)
            if best is None or cost(prog) < cost(best[0]): best = (prog, N_, P_)
    return best[0]

def _majority_once(w, N, P):
    n = len(w); rho = P - 1
    span = 2 * N * P - 1                  # sites y0-rho .. y0+2(N-1)P+rho
    prog = []; fixed = np.zeros(n + 2, dtype=np.int8)
    eff = _effects(N, P, rho) if span <= n else None
    a = 1
    while eff is not None and a + span - 1 <= n:
        y0 = a + rho
        base = group_phase(y0, N, P, rho)
        ph = []
        for (H, _), e in zip(base, eff):
            sc = sum(sg * int(w[y0 + off - 1]) for off, sg in e)
            s = 1 if sc >= 0 else -1
            ph.append((H, s))
            for off, sg in e: fixed[y0 + off] = s * sg
        prog.append(ph)
        a += span + 1                     # one site between groups is left for a single
    for i in range(1, n + 1):
        if fixed[i] != w[i - 1]: prog.append([(i, int(w[i - 1]))])
    return prog

# ----------------------------------------------------------------------------- lower bound
def capacity(t, kap):
    """Most sites a t-turn phase can OWN when the target is uniform: 1 + sum min(2^(i-1), kap)."""
    return 1 + sum(min(2 ** (i - 1), kap) for i in range(1, t))

def lower_bound(n, K):
    """Exact optimum of the counting game: phases (in reverse time) own g_j sites with
    g_j <= min(a_{j-1} + 1, capacity(t_j)); minimise sum t_j subject to sum g_j = n.
    Every program for M^n (or the pleat) in model A, carried or strict, obeys these inequalities
    (Theorem L), so this is a rigorous lower bound on F_K(M^n)."""
    kap = max(K // 2, 0)
    if K < 2 or kap == 0: return n
    INF = 10 ** 9
    best = [INF] * (n + 1); best[0] = 0
    # caps: sorted distinct capacities
    caps = []; t = 1
    while True:
        c = capacity(t, kap); caps.append((t, c)); t += 1
        if c >= n: break
    for a in range(n):
        if best[a] >= INF: continue
        lim = a + 1
        for (t, c) in caps:
            g = min(c, lim, n - a)
            if best[a] + t < best[a + g]: best[a + g] = best[a] + t
            if c >= lim or c >= n - a: break
    return best[n]

def lb_closed(n, K):
    """Closed form proved in the report: n/kap + (k(L - k/2) - L)/4, k = floor(lg kap), L = lg(n+1)."""
    kap = K // 2; k = int(math.floor(math.log2(kap))); L = math.log2(n + 1)
    return n / kap + max(0.0, (k * (L - k / 2) - L) / 4) if L >= k else None

if __name__ == '__main__':
    n = int(sys.argv[1]); K = int(sys.argv[2])
    prog = uniform(n, K)
    ink, st = replay(n, prog, K=K)
    assert (ink[1:n + 1] == 1).all()
    print(n, K, cost(prog), st, 'LB', lower_bound(n, K))
