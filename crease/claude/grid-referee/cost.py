#!/usr/bin/env python3
"""Turn count of the proof-parameter ("wide") Grid construction, without transcripts.

Three independent quantities for n = 2^a - 1:
  U(a)  rigorous closed-form upper bound from the proof's accounting (every term named below);
  E(a)  an abstract re-implementation of the schedule (written from note.tex pp. 8-10, not from
        grid.mjs) that only counts turns; exact big-integer arithmetic; singleton repairs are
        counted with multiplicity unless --dedupe (then exact, to compare with the planner);
  S(a)  for huge a: the same per-level model evaluated on a deterministic sample of levels, with
        slot perturbations dropped (changes each filler segment by O(1) stops), creations bounded.
"""
import sys, math
from fractions import Fraction

def icbrt5(x):                      # least b with b^5 >= x
    b = max(1, int(round(x ** 0.2)))
    while b ** 5 < x: b += 1
    while b > 1 and (b - 1) ** 5 >= x: b -= 1
    return b

def params(a):
    b = icbrt5(a - 1); K = 1 + 5 * (b - 1); R = 2 * (8 * K + 4) ** 2 + 1; L = 2 * K + 1
    return b, K, R, L, L * R

# ---------- rigorous bound -------------------------------------------------------------
def U(a):
    b, K, R, L, J = params(a)
    single = 4 * (a + 1) + 7                      # one rule with one stop: <=4 phases of <=a+1 setup turns, 4 stops, 3 repairs
    n_single = 5 * (a - 1) + (a - 2) + 2 * (a - 1) + J   # doublings, negations of new slots, axis c and -c per level, final odd classes
    first = (a - 1) * (4 * (a + 1) + 7 * J)       # first sweep per level: J stops
    second = (a - 1) * (4 * (a + 1) + 7 * (2 * J + 2 * (K - 1)))  # second sweep: <=2J fillers, <=2(K-1) mandatory
    return 3 + n_single * single + first + second

# ---------- the schedule ---------------------------------------------------------------
def schedule(m, b, create, leaf):
    """Five-level checkpoint traversal of exponents m-2..0 (note.tex p. 8)."""
    stack = [0]
    def visit(lo, hi):
        if hi - lo == 1:
            leaf(lo, stack); stack.pop(); return
        width = -(-(hi - lo) // b); count = -(-(hi - lo) // width)
        base = len(stack)
        for i in range(1, count):
            create(base + i - 1, base + i, lo + (i - 1) * width, lo + i * width, hi)
            stack.append(lo + i * width)
        for i in range(count - 1, -1, -1):
            visit(lo + i * width, min(hi, lo + (i + 1) * width))
    sys.setrecursionlimit(10000)
    visit(0, m - 1)

def stack_at(m, b, lo):
    """Exponents of the live slots when leaf `lo` is visited, without running the schedule."""
    st = [0]; u, v = 0, m - 1
    while v - u > 1:
        width = -(-(v - u) // b); i = (lo - u) // width
        st += [u + j * width for j in range(1, i + 1)]
        u, v = u + i * width, min(v, u + (i + 1) * width)
    return st

def interpolate(stops, w):
    """Runs (first, step, count) of a path through sorted mandatory stops, fillers on w/2 + wZ,
    steps never decreasing (the lemma of p. 10).  Returns (runs, last_gap)."""
    runs = []; last = 0; g = 0
    for t in stops:
        assert t - last >= g, 'gap lemma violated'
        a0 = last + g + ((w // 2 - last - g) % w)
        G = a0 - last; s = -(-G // w); D = t - a0
        if D <= 0 or D < s * w:
            runs.append((t, 1, 1)); g = t - last; last = t; continue
        q = D // (s * w); assert q >= s, 'needs D >= s^2 (proof spacing)'
        r = D // w - q * s
        runs.append((a0, 1, 1))
        # q-1 intermediate fillers: (q-r) steps of s*w then r of (s+1)*w, the last step ends at t
        n1 = q - r if r > 0 else q - 1
        if n1: runs.append((a0 + s * w, s * w, n1))
        if r > 1: runs.append((a0 + (q - r) * s * w + (s + 1) * w, (s + 1) * w, r - 1))
        prev = a0 + (q - r) * s * w + (r - 1) * (s + 1) * w if r > 0 else a0 + (q - 1) * s * w
        runs.append((t, 1, 1)); g = t - prev; last = t
    return runs, g

def count_in(run, lo, hi):          # members of an arithmetic run inside [lo, hi]
    f, st, c = run
    if c == 1: return 1 if lo <= f <= hi else 0
    i0 = max(0, -(-(lo - f) // st)); i1 = min(c - 1, (hi - f) // st)
    return max(0, i1 - i0 + 1)

class Counter:
    def __init__(self, n, dedupe=False):
        self.n = n; self.turns = 0; self.single = 0; self.saved = set() if dedupe else None
        self.parts = {}
    def save_run(self, run, off):   # sites off + d for d in run, clipped to 1..n
        if self.saved is None:
            self.single += count_in(run, 1 - off, self.n - off)
        else:
            f, st, c = run
            for i in range(c):
                x = off + f + i * st
                if 1 <= x <= self.n: self.saved.add(x)
    def rule(self, c, runs, P, tag):
        """Batch rule: centre class c mod P (0<=c<P), stops given as runs of d in (0,P)."""
        n = self.n; s = sum(r[2] for r in runs); before = self.turns
        H = (n + 1 - P - c) // P
        for k in (1, 2):
            if k > H: continue
            q = (H - k) // 2 + 1; lg = q.bit_length() - 1
            self.turns += (1 if q == 1 << lg else 2) * (1 + lg + s)
        for k in sorted({-1, 0, H + 1}):
            if 1 <= k <= H: continue
            for r in runs: self.save_run(r, c + k * P)
        self.parts[tag] = self.parts.get(tag, 0) + self.turns - before
    def total(self):
        return self.turns + (self.single if self.saved is None else len(self.saved))

def E(a, dedupe=False, n=None, detail=False):
    m = max(2, a); n = (1 << a) - 1 if n is None else n
    b, K, R, L, J = params(m)
    C = Counter(n, dedupe)
    st = {'S': 1 << m, 'maxfill': 0, 'maxgap': Fraction(0), 'maxmand': 0, 'maxslot': 0}
    X = lambda i, e: (i * R * (1 << m) + (1 << e))
    def one(c, x, P, tag):          # gain class 2c - x from centre c and source x
        d = (c - x) % P
        if d: C.rule(c % P, [(d, 1, 1)], P, tag)
    C.save_run((st['S'], 1, 1), 0)
    P0 = J << m
    C.save_run((X(1, 0) % P0, 1, 1), 0); C.save_run(((-X(1, 0)) % P0, 1, 1), 0)
    def create(frm, to, lo, hi, _):
        P = J * st['S']; x = X(frm, lo)
        for e in range(lo + 1, hi + 1):
            y = X(to, e); one(x, 2 * x - y, P, 'doubling'); x = y
        one(0, x, P, 'negation')
        st['maxslot'] = max(st['maxslot'], to); assert to <= K
    def leaf(lo, stack):
        S = st['S']; l = lo + 2; P = J * S; assert S == 1 << l and stack[-1] == lo
        c = P // 4; x = X(len(stack), lo)
        if (c + x) % S: x = -x
        assert (c + x) % S == 0
        z = ((c + x) // S * ((J + 1) // 2) % J) * S
        one(z, x, P, 'axis'); one(0, c, P, 'axis')
        C.rule(c, [(c % S, S, J)], P, 'first sweep')
        w = S // 2; stops = []
        for i, e in enumerate(stack[:-1], 1):
            assert e <= lo - 1
            zz = X(i, e); stops += [(c - zz) % P, (c + zz) % P]
        stops.sort()
        assert all(0 < d < P for d in stops) and len(set(stops)) == len(stops)
        runs, g = interpolate(stops, w)
        if stops:
            C.rule(c, runs, P, 'second sweep')
            st['maxfill'] = max(st['maxfill'], sum(r[2] for r in runs) - len(stops))
            st['maxgap'] = max(st['maxgap'], Fraction(g, w)); st['maxmand'] = max(st['maxmand'], len(stops))
            # the spacing lemma itself, checked numerically
            mn = min(Fraction(y - x_, w) for x_, y in zip([0] + stops, stops))
            assert mn > (8 * K + 4) ** 2, 'spacing lemma fails'
        st['S'] //= 2
    schedule(m, b, create, leaf)
    P = 2 * J; assert st['S'] == 2
    for y in range(1, P, 2):
        z = ((J + y) // 2 * ((J + 1) // 2) % J) * 2
        one(z, J, P, 'final odd classes')
    tot = C.total()
    if detail:
        return tot, dict(K=K, R=R, L=L, J=J, singles=(C.single if C.saved is None else len(C.saved)), parts=C.parts,
                         maxfill=st['maxfill'], maxgap=float(st['maxgap']), maxmand=st['maxmand'], maxslot=st['maxslot'])
    return tot

# ---------- sampled model for huge a -----------------------------------------------------
def Smodel(a, samples=4000):
    """Per level, in units u = 2^(l-2): P=4J, S=4, w=2, c=J, n+1 = 2^(t+2), t=a-l.  Ideal slot
    positions (perturbations dropped).  Levels sampled evenly; creations use the U(a) bound."""
    b, K, R, L, J = params(a); P = 4 * J; lgJ = math.log2(4 * J)
    levels = range(2, a + 1)
    step = max(1, len(levels) // samples)
    tot = Fraction(0); cnt = 0
    for l in range(2 + step // 2, a + 1, step):
        t = a - l; cnt += 1
        # setup length: H ~ 2^(t+2)/(4J)
        if t + 2 <= 2000:
            H = ((1 << (t + 2)) - P - J) // P
            setup = 0; blocks = 0
            for k in (1, 2):
                if k > H: continue
                q = (H - k) // 2 + 1; lg = q.bit_length() - 1
                blocks += (1 if q == 1 << lg else 2); setup += (1 if q == 1 << lg else 2) * (1 + lg)
        else:
            lg = math.floor(t + 2 - lgJ - 1 - 1e-9); blocks = 4; setup = 4 * (1 + lg)
        stack = stack_at(a, b, l - 2)
        two = pow(2, t, L)
        stops = sorted({(J - s * 4 * R * ((i * two) % L)) % P for i in range(1, len(stack)) for s in (1, -1)})
        runs, g = interpolate(stops, 2)
        s2 = sum(r[2] for r in runs)
        cost = setup * (2 if stops else 1) + blocks * (J + s2) + 3 * (J + s2)     # sweeps, repairs bounded by 3 per stop
        cost += 2 * (setup + blocks + 3)                                           # axis rules
        tot += cost
    sweeps = tot / cnt * (a - 1)
    creations = (5 * (a - 1) + (a - 2)) * (4 * (a + 1) + 7)
    final = J * (4 * (a + 1) + 7)
    return int(sweeps + creations + final)

if __name__ == '__main__':
    mode = sys.argv[1] if len(sys.argv) > 1 else 'table'
    if mode == 'exact':
        for a in map(int, sys.argv[2:]):
            tot, d = E(a, dedupe=True, detail=True); print(a, tot, d)
    elif mode == 'table':
        print('a, K, J, U(a) bound, E(a) model, E/a^2, U/a^2, E < 2^a ?')
        for a in [4, 8, 12, 16, 18, 19, 20, 21, 22, 23, 24, 26, 30, 33, 34, 40, 50, 64, 100, 200, 244, 245, 500, 1000, 1025, 1026, 2000, 5000, 10000]:
            b, K, R, L, J = params(a); e = E(a); u = U(a)
            print(f'{a:6d} {K:4d} {J:10d} {u:16d} {e:16d} {e/a/a:10.1f} {u/a/a:10.1f} {"yes" if e < 2**a else "no"}', flush=True)
    elif mode == 'huge':
        print('a, K, J, U(a), S(a) sampled model, S/a^2, U/a^2, U/(40 a^2)')
        for a in [10**3, 10**4, 10**5, 10**6, 10**7, 10**8, 10**9, 10**10, 10**11, 10**12, 10**13, 10**14, 10**15, 10**18]:
            b, K, R, L, J = params(a); u = U(a); s = Smodel(a)
            print(f'{a:.0e} {K:5d} {J:14d} {u:.4e} {s:.4e} {s/a/a:12.2f} {u/a/a:12.2f} {u/(40*a*a):8.3f}', flush=True)
