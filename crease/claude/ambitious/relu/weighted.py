"""E4.  Does the m(m+1)/2 law survive when "last write wins" is replaced by an arbitrary LINEAR
readout?  (Networks have sums, not overwriting; overwriting is the special readout 2^j.)

Model W ("weighted fold-and-tap ensemble").  A branch is a width-1 fold trunk with integer hinges
(= a phase: centre c, increasing hinge distances d_1 < ... <= min(c-1, n-c)); every layer i has a
threshold tap sgn(g_(i-1)(x) - H_i) with a free REAL output weight a_i (0 allowed).  The output
Psi = sum of all weighted taps of all branches is piecewise constant.  A word w is realised when
Psi jumps in direction w_x at every site x = 1..n (it cannot jump anywhere else).
F_W(w) = minimum total number of units.  Every fold program gives such an ensemble with weights
2^j * sense, so F_W <= F.  This script computes F_W(M^n) exactly for small n by exhaustive search
over branch sets with an exact LP feasibility test at the leaves, and compares with the fold
optimum F(M^n) = 1,2,3,4,5,6,6,7,8,9,9,10,10 (n = 1..13; fold-compress/exact.c, Reset.lean).

Reduction used: a one-unit branch at c only makes site c free (its jump can be given any size),
and the centre of every longer branch is free likewise.  So choose the branches with >= 2 units,
then ask for the fewest extra sites that must be freed; that is a hitting-set search driven by
Farkas certificates (the dual ray of the LP names a set of sites that cannot all be positive)."""
import sys, itertools, time
import numpy as np
from scipy.optimize import linprog

FOLD_OPT = [None, 1, 2, 3, 4, 5, 6, 6, 7, 8, 9, 9, 10, 10]

def phase_taps(n, c, ds):
    """Tap jump vectors (one per unit) of the branch with centre c and hinge distances ds, on sites 1..n."""
    D = min(c - 1, n - c)
    p = np.arange(D + 2, dtype=np.int64); z = np.zeros((len(ds), D + 2), dtype=np.int8)
    for t, H in enumerate(ds):
        for d in np.nonzero(p[1:D + 1] == H)[0] + 1:
            if p[d - 1] != p[d + 1]: z[t, d] = 1 if p[d - 1] < p[d] else -1
        p = np.where(p < H, 2 * H - p, p)
    rows = np.zeros((len(ds), n), dtype=np.int8)
    for t in range(len(ds)):
        for d in range(1, D + 1):
            rows[t, c + d - 1] = z[t, d]; rows[t, c - d - 1] = -z[t, d]
    return rows

def all_branches(n):
    out = []
    for c in range(1, n + 1):
        R = min(c - 1, n - c)
        for k in range(1, R + 1):
            for ds in itertools.combinations(range(1, R + 1), k):
                rows = phase_taps(n, c, ds)
                rows = rows[np.abs(rows).sum(axis=1) > 0]
                if len(rows) < len(ds): continue          # a unit that creases nothing: dominated
                out.append((1 + k, c, ds, rows))
    out.sort(key=lambda b: (b[0], b[1], b[2]))
    return out

def lp(V, need, target):
    """exists a with (target * (a @ V))[x] >= 1 for x in need?  returns (True, None) or (False, support of a Farkas certificate)."""
    idx = np.nonzero(need)[0]
    if len(idx) == 0: return True, None
    if V.shape[0] == 0: return False, idx[:1]
    A = -(V[:, idx] * target[idx]).T.astype(float)
    r = linprog(np.zeros(V.shape[0]), A_ub=A, b_ub=-np.ones(len(idx)), bounds=[(None, None)] * V.shape[0], method='highs')
    if r.status == 0: return True, None
    # certificate: y >= 0, y^T A = 0, sum y > 0.  Solve the phase-1 LP explicitly.
    m = len(idx)
    r2 = linprog(-np.ones(m), A_eq=A.T, b_eq=np.zeros(V.shape[0]), bounds=[(0, 1)] * m, method='highs')
    y = r2.x; sup = idx[y > 1e-9]
    assert len(sup) > 0
    return False, sup

def min_free(V, need, target, budget):
    """Fewest sites to free (<= budget) so that the LP is feasible; None if more than budget."""
    best = [None]
    def rec(need, used):
        if best[0] is not None and used >= best[0]: return
        ok, sup = lp(V, need, target)
        if ok: best[0] = used; return
        if used == budget: return
        for x in sup:
            nd = need.copy(); nd[x] = False
            rec(nd, used + 1)
            if best[0] is not None and best[0] <= used + 1: return
    rec(need, 0)
    return best[0]

def closure_ok(V, need, target):
    """Unit-priority model (every unit has its own priority; the dominant unit decides the sign):
    feasible iff the claimed set, grown greedily from the free sites by any tap (with either sign)
    whose wrong-sign sites are all claimed already, reaches every site.  Greedy is exact: applying
    an applicable tap early only enlarges the claimed set, and its other sign would then add nothing."""
    C = ~need; used = np.zeros(V.shape[0], dtype=bool); changed = True
    while changed:
        changed = False
        for t in range(V.shape[0]):
            if used[t]: continue
            for sg in (1, -1):
                bad = (sg * V[t] * target < 0)
                if not (bad & ~C).any():
                    C = C | (sg * V[t] * target > 0); used[t] = True; changed = True; break
    return bool(C.all())

def min_free_tp(V, need, budget, target):
    idx = np.nonzero(need)[0]
    for r in range(0, budget + 1):
        for D in itertools.combinations(idx, r):
            nd = need.copy(); nd[list(D)] = False
            if closure_ok(V, nd, target): return r
    return None

MODE = 'W'
def exists(n, U, target, branches, stats):
    """Is there an ensemble with at most U units realising target?  Returns a witness or None."""
    multi = [b for b in branches if b[0] >= 2]
    def rec(start, chosen, cost):
        r = U - cost
        need = np.ones(n, dtype=bool); cov = np.zeros(n, dtype=bool); pairs = 0
        for b in chosen:
            need[b[1] - 1] = False; cov |= (np.abs(b[3]).sum(axis=0) > 0)
            # a mirrored pair can give the wanted sign to both of its sites only if the target differs there
            for row in b[3]:
                for x in np.nonzero(row > 0)[0]:
                    xm = 2 * (b[1] - 1) - x
                    pairs += 2 if target[x] != target[xm] else 1
        if (need & ~cov).sum() <= r and need.sum() - r <= pairs:
            V = np.concatenate([b[3] for b in chosen]) if chosen else np.zeros((0, n), dtype=np.int8)
            stats['lp'] += 1
            f = min_free(V, need, target, r) if MODE == 'W' else min_free_tp(V, need, r, target)
            if f is not None: return chosen, f
        for i in range(start, len(multi)):
            if cost + multi[i][0] > U: break               # sorted by cost
            w = rec(i + 1, chosen + [multi[i]], cost + multi[i][0])
            if w: return w
        return None
    return rec(0, [], 0)

def F_W(n, target, upper, stats):
    """Exact F_W by descending from a known upper bound."""
    br = all_branches(n); best = upper; wit = None
    while best > 0:
        w = exists(n, best - 1, target, br, stats)
        if not w: break
        chosen, f = w; best = sum(b[0] for b in chosen) + f; wit = w
    return best, wit, len(br)

def verify_witness(n, chosen):
    """Independent check of a weighted witness: get explicit weights from the LP, build the network
    Psi = sum a_i sgn(g_(i-1)(x) - H_i) with the trunk simulator of dictionary.py (no shared code with
    phase_taps) and confirm an up-jump at every site and no jump elsewhere.  Returns the weights."""
    from dictionary import trunk_and_taps, jumps_at_integers
    need = np.ones(n, dtype=bool)
    for b in chosen: need[b[1] - 1] = False
    V = np.concatenate([b[3] for b in chosen])
    # free as few sites as possible, then solve for weights with all jumps >= 1 on the others
    f = min_free(V, need, np.ones(n), n)
    best = None
    for D in itertools.combinations(np.nonzero(need)[0], f):
        nd = need.copy(); nd[list(D)] = False
        idx = np.nonzero(nd)[0]
        r = linprog(np.ones(2 * V.shape[0]), A_ub=-np.hstack([V[:, idx].T, -V[:, idx].T]).astype(float), b_ub=-np.ones(len(idx)),
                    bounds=[(0, None)] * (2 * V.shape[0]), method='highs')
        if r.status == 0: best = (D, r.x[:V.shape[0]] - r.x[V.shape[0]:]); break
    D, a = best; a = np.round(a, 6); big = float(np.abs(a).sum() + 1)
    Psi = None; t = 0; desc = []
    for b in chosen:
        ph = [(b[1], 1)] + [(b[1] + d, 1) for d in b[2]]
        X2, pre, g = trunk_and_taps(n, ph)
        w = [big] + [float(a[t + i]) for i in range(len(b[2]))]; t += len(b[2])
        for (H, s), gi, wi in zip(ph, pre, w):
            T = wi * np.sign(gi - 2 * H).astype(float); Psi = T if Psi is None else Psi + T
        desc.append(f'branch c={b[1]} hinges c+{list(b[2])} weights {w}')
    for x in D:
        Psi = Psi + big * np.sign(X2 - 2 * (int(x) + 1)).astype(float); desc.append(f'single unit at {int(x) + 1} weight {big}')
    xs, J = jumps_at_integers(X2, Psi)
    for x, j in zip(xs, J): assert (j > 0.5) if 1 <= x <= n else (abs(j) < 1e-9), (x, j)
    return desc

def all_words(n):
    """F, F_P, F_W for every word of length n (F from fold-compress/data, carried variant)."""
    import os
    global MODE
    tab = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fold-compress', 'data', f'F_carried_{n}.bin'), 'rb').read()
    br = all_branches(n); gapP = gapW = gapPW = 0; ex = None; exPW = None
    for code in range(2 ** (n - 1)):                      # complement symmetry: site n fixed to M
        target = np.array([-1.0 if (code >> i) & 1 else 1.0 for i in range(n)]); F = tab[code]; res = {}
        for mode in ('P', 'W'):
            MODE = mode; best = F
            while best > 0 and exists(n, best - 1, target, br, {'lp': 0}): best -= 1
            res[mode] = best
        assert res['W'] <= res['P'] <= F
        gapP += res['P'] < F; gapW += res['W'] < F
        if res['W'] < res['P']:
            gapPW += 1; exPW = exPW or (''.join('MV'[(code >> i) & 1] for i in range(n)), F, res['P'], res['W'])
        if res['P'] < F and ex is None: ex = (''.join('MV'[(code >> i) & 1] for i in range(n)), F, res['P'], res['W'])
    return gapP, gapW, gapPW, ex, exPW

if __name__ == '__main__' and len(sys.argv) > 2 and sys.argv[1] == 'words':
    print('E4b  all words: how often do the readouts differ?  (words up to complement)')
    print(' n   words   F_P<F   F_W<F   F_W<F_P   first example (word, F, F_P, F_W)')
    for n in range(2, int(sys.argv[2]) + 1):
        gP, gW, gPW, ex, exPW = all_words(n)
        print(f'{n:2d} {2 ** (n - 1):7d} {gP:7d} {gW:7d} {gPW:9d}   {ex or ""}  {("W<P: " + str(exPW)) if exPW else ""}', flush=True)
    sys.exit(0)

if __name__ == '__main__':
    nmax = int(sys.argv[1]) if len(sys.argv) > 1 else 9
    print('E4  minimum number of units for the all-up word M^n under three readouts')
    print('    F = overwrite by phase (fold model) ; F_P = every unit has its own priority ; F_W = arbitrary real weights')
    print(' n    F   F_P   F_W   seconds')
    wits = {}
    for n in range(1, nmax + 1):
        t0 = time.time(); stats = {'lp': 0}
        MODE = 'W'; fw, wit, nb = F_W(n, np.ones(n), FOLD_OPT[n], stats)
        MODE = 'P'; fp, witp, nb = F_W(n, np.ones(n), FOLD_OPT[n], stats)
        assert fw <= fp <= FOLD_OPT[n]
        if wit: wits[n] = wit
        print(f'{n:2d}  {FOLD_OPT[n]:3d}  {fp:4d}  {fw:4d}  {time.time() - t0:7.1f}', flush=True)
    for n, (chosen, f) in wits.items():
        print(f'witness n={n}, {sum(b[0] for b in chosen) + f} units (verified on the independent trunk simulator):')
        for line in verify_witness(n, chosen): print('   ', line)
