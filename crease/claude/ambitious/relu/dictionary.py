"""E1. The fold <-> network dictionary, checked against the independent full-line fold referee
(fold-compress/foldlib.replay, written from the model statement, no normal form).

Network side (nothing shared with the referee):
  trunk    g_0(x) = x,  g_i = rho_{H_i}(g_{i-1}),  rho_H(y) = H + |y - H| = y + 2 ReLU(H - y)
           (a width-1 "abs" network = a residual network with ONE ReLU per block, scalar stream)
  tap      T_i(x) = s_i * sgn(g_{i-1}(x) - H_i)       (a threshold unit reading the stream)
  phase    T(x)   = sum_i T_i(x)
  program  Psi(x) = sum_j 2^j T^(j)(x)                (phases j = 0,1,... in time order)
Claims checked, on random legal programs:
  D1  breakpoints of g_k            = sites creased in the phase (plus nothing outside 1..n)
  D2  jump of T at a site           = 2 * (crease sense written by the phase), 0 if not written
  D3  sign of the jump of Psi       = final crease word (last write wins)  [overwrite = 2^j readout]
  D4  strict-legal  <=>  no threshold H_i equals a local-extremum value of g_{i-1}
  D5  the kink sign (convex/concave) of the trunk output g_k alternates along x whatever the
      crease word is, i.e. it is NOT the crease sense.
  D6  the crease sense at x equals s_i * g_{i-1}'(x)  (forward derivative of the pre-activation),
      and the kink sign of g_k at x equals prod_{j>i} rho'_{H_j}(g_{j-1}(x))  (backward gradient).
Everything is evaluated exactly in integers on the half-integer grid (positions doubled)."""
import sys, os, random
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fold-compress'))
from foldlib import replay, Illegal

def trunk_and_taps(n, phase, pad=3):
    """phase: list of (H, s).  Returns X2 (doubled coordinates), list of g_{i-1} arrays (doubled
    values), final g (doubled)."""
    X2 = np.arange(-2 * pad, 2 * (n + 1 + pad) + 1, dtype=np.int64)      # x = X2/2
    g = X2.copy(); pre = []
    for (H, s) in phase:
        pre.append(g.copy())
        g = 2 * H + np.abs(g - 2 * H)
    return X2, pre, g

def tap_sum(n, phase):
    X2, pre, g = trunk_and_taps(n, phase)
    T = np.zeros(len(X2), dtype=object)
    for (H, s), gi in zip(phase, pre):
        T = T + s * np.sign(gi - 2 * H)
    return X2, T, pre, g

def jumps_at_integers(X2, F):
    """F on the doubled grid; jump at integer x = F(x+1/2) - F(x-1/2)."""
    idx = np.nonzero(X2 % 2 == 0)[0]; idx = idx[(idx > 0) & (idx < len(X2) - 1)]
    return X2[idx] // 2, F[idx + 1] - F[idx - 1]

def random_phase(n, rng, maxk=8):
    c = rng.randint(1, n); R = min(c - 1, n - c)
    k = rng.randint(0, min(R, maxk))
    ds = sorted(rng.sample(range(1, R + 1), k)) if k else []
    return [(c, rng.choice([1, -1]))] + [(c + d, rng.choice([1, -1])) for d in ds]

def check(trials=3000, seed=1):
    rng = random.Random(seed); stats = dict(programs=0, phases=0, strict_legal=0, carried_only=0, sites=0)
    for _ in range(trials):
        n = rng.randint(1, 40); prog = []
        for _ in range(rng.randint(1, 5)):
            ph = random_phase(n, rng)
            try: replay(n, [ph])                         # carried-legal?
            except Illegal: continue
            prog.append(ph)
        if not prog: continue
        ink = replay(n, prog)                            # referee, carried
        Psi = None
        for j, ph in enumerate(prog):
            X2, T, pre, g = tap_sum(n, ph)
            one = replay(n, [ph])
            xs, J = jumps_at_integers(X2, T)
            # D2: jumps of the phase tap-sum
            for x, jmp in zip(xs, J):
                want = 2 * int(one[x]) if 1 <= x <= n else 0
                assert jmp == want, (n, ph, x, jmp, want)
            # no jump at half-integers either
            hidx = np.nonzero(X2 % 2 != 0)[0]; hidx = hidx[(hidx > 0) & (hidx < len(X2) - 1)]
            # (a jump at a half-integer would show as T differing between the two neighbouring integers
            #  beyond what the integer jumps explain; integers are where sgn may be 0, so compare halves)
            halves = T[hidx]
            for a in range(len(hidx) - 1):
                x = (X2[hidx[a]] + 1) // 2
                d = halves[a + 1] - halves[a]
                want = 2 * int(one[x]) if 1 <= x <= n else 0
                assert d == want
            # D1: breakpoints of g_k = creased sites
            sl = np.diff(g)                               # slope on each half-step (doubled/doubled = +-1)
            assert set(np.unique(sl)) <= {1, -1}
            bp = set(int(X2[i + 1]) // 2 for i in np.nonzero(sl[1:] != sl[:-1])[0] if X2[i + 1] % 2 == 0)
            assert all(X2[i + 1] % 2 == 0 for i in np.nonzero(sl[1:] != sl[:-1])[0])
            assert bp == set(int(x) for x in np.nonzero(one)[0]), (n, ph)
            # D5: kinks alternate convex / concave
            kinks = [int(sl[i + 1] - sl[i]) for i in np.nonzero(sl[1:] != sl[:-1])[0]]
            assert all(kinks[a] == -kinks[a + 1] for a in range(len(kinks) - 1))
            # D6: forward / backward derivative
            for x in bp:
                ix = int(np.nonzero(X2 == 2 * x)[0][0])
                i = next(t for t, ((H, s), gi) in enumerate(zip(ph, pre))
                         if gi[ix] == 2 * H and (gi[ix + 1] - gi[ix]) == (gi[ix] - gi[ix - 1]))
                H, s = ph[i]; fwd = int(pre[i][ix + 1] - pre[i][ix])
                assert int(one[x]) == s * fwd
                back = 1
                for j2 in range(i + 1, len(ph)):
                    back *= 1 if pre[j2][ix + 1] >= 2 * ph[j2][0] else -1   # a tip lying ON the hinge is flipped
                assert kinks[sorted(bp).index(x)] == 2 * back
            # D4: strict legality <=> transversality
            transversal = True
            for (H, s), gi in zip(ph, pre):
                hit = np.nonzero(gi == 2 * H)[0]
                for ix in hit:
                    if 0 < ix < len(gi) - 1 and (gi[ix + 1] - gi[ix]) != (gi[ix] - gi[ix - 1]): transversal = False
            try: replay(n, [ph], strict=True); st = True
            except Illegal: st = False
            assert st == transversal, (n, ph, st, transversal)
            stats['strict_legal'] += st; stats['carried_only'] += (not st); stats['phases'] += 1
            Psi = (2 ** j) * T if Psi is None else Psi + (2 ** j) * T
        xs, J = jumps_at_integers(X2, Psi)
        for x, jmp in zip(xs, J):                         # D3
            want = int(ink[x]) if 1 <= x <= n else 0
            assert int(np.sign(jmp)) == want, (n, prog, x)
            stats['sites'] += 1 <= x <= n
        stats['programs'] += 1
    return stats

if __name__ == '__main__':
    t = int(sys.argv[1]) if len(sys.argv) > 1 else 3000
    print('E1 dictionary D1-D6:', check(t), 'all assertions passed')
