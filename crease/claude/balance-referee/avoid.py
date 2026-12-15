"""Referee test of the avoidance argument in crease/025/unification.md.
Exact integer arithmetic.  Independent of the document's toy script.

Finite statement under test (what the induction proves at truncation depth J):
  if closed level-J cells contain a real solution of A x = 0 (row-wise |A X_J| <= pos/Q_J, pos = sum of
  positive coefficients of the row), then the symbol tuple is balanced at EVERY level <= J.
Consequence: with a tag at level J recording the whole prefix, no path-unbalanced near-zero exists.
"""
import sys, random, itertools, math
from math import lcm

# ---------- Sidon alphabets ----------
GOLOMB = {1: [0], 2: [0, 1], 3: [0, 1, 3], 4: [0, 1, 4, 6], 5: [0, 1, 4, 9, 11], 6: [0, 1, 4, 10, 12, 17],
          7: [0, 1, 4, 10, 18, 23, 25], 8: [0, 1, 4, 9, 15, 22, 32, 34]}

def is_sidon(S):
    seen = set()
    for i, a in enumerate(S):
        for b in S[i:]:
            if a + b in seen:
                return False
            seen.add(a + b)
    return True

def bose(p):
    """Bose-Chowla h=2: {log_theta(theta+c): c in F_p} mod p^2-1, rotated to minimal span."""
    # F_{p^2} = F_p[x]/(x^2 - n), n a non-residue
    n = next(a for a in range(2, p) if pow(a, (p - 1) // 2, p) == p - 1)
    mul = lambda u, v: ((u[0] * v[0] + n * u[1] * v[1]) % p, (u[0] * v[1] + u[1] * v[0]) % p)
    order = p * p - 1
    fac = [q for q in range(2, order) if order % q == 0 and all(q % r for r in range(2, int(q ** .5) + 1))]
    def power(u, e):
        r = (1, 0)
        while e:
            if e & 1: r = mul(r, u)
            u = mul(u, u); e >>= 1
        return r
    for a in range(p):
        for b in range(1, p):
            th = (a, b)
            if all(power(th, order // q) != (1, 0) for q in fac):
                break
        else:
            continue
        break
    log = {}
    cur = (1, 0)
    for e in range(order):
        log[cur] = e
        cur = mul(cur, th)
    S = sorted(log[((th[0] + c) % p, th[1])] for c in range(p))
    best = None
    for r in range(p):  # rotate
        T = sorted((s - S[r]) % order for s in S)
        if best is None or T[-1] < best[-1]:
            best = T
    assert is_sidon(best)
    return best

def sidon(size):
    if size in GOLOMB:
        S = GOLOMB[size]
    else:
        p = size
        while any(p % r == 0 for r in range(2, int(p ** .5) + 1)): p += 1
        S = bose(p)[:size]
    assert is_sidon(S) and len(S) == size
    return S, S[-1] + 1   # alphabet, width N

# ---------- construction ----------
def build(L, t, C, mode, seed, Ud=1 << 16):
    """L[j]: fresh index sizes; t[j]: tag prefix length (< j, 0-based level j uses indices 0..t[j]-1).
    mode: doc | none | current | joint.  Returns paths, scaled integer positions, cell width (scaled), symbols."""
    rng = random.Random(seed)
    J = len(L)
    Dn = Ud * lcm(*range(1, J + 1))
    alph, N = [], []
    for j in range(J):
        B = math.prod(L[:t[j]])
        S, n = sidon(B * L[j]); alph.append(S); N.append(n)
    M = [C * n for n in N]
    Q = [math.prod(M[:j + 1]) for j in range(J)]
    # injective encodings (random)
    enc = []
    for j in range(J):
        keys = list(itertools.product(*[range(x) for x in L[:t[j]]], range(L[j])))
        vals = alph[j][:]; rng.shuffle(vals)
        enc.append(dict(zip(keys, vals)))
    U = {}
    def u(key):
        if key not in U: U[key] = rng.randrange(1, Ud)
        return U[key]
    paths = list(itertools.product(*[range(x) for x in L]))
    pos, syms = [], []
    for a in paths:
        x = 0; sy = []
        for j in range(J):
            b = enc[j][a[:t[j]] + (a[j],)]
            sy.append(b)
            if mode == 'none' or (j == 0 and mode != 'current'):
                Tn = 0
            elif mode == 'doc':
                Tn = sum(u((j, i, a[i])) for i in range(j)) * (Dn // Ud) // j
                assert (sum(u((j, i, a[i])) for i in range(j)) * (Dn // Ud)) % j == 0
            elif mode == 'current':
                Tn = u((j, a[j])) * (Dn // Ud)
            elif mode == 'joint':
                Tn = u((j, a[:j])) * (Dn // Ud)
            assert 0 <= Tn < Dn
            x += (C * b * Dn + Tn) * (Q[-1] // Q[j])
        pos.append(x); syms.append(tuple(sy))
    return paths, pos, Dn, syms, dict(N=N, Q=Q, sizes=[len(s) for s in alph])

def balanced(rows, labels):
    for v in set(labels):
        for row in rows:
            if sum(c for c, l in zip(row, labels) if l == v) != 0:
                return False
    return True

SID = [(1, 1, -1, -1)]
SIX = [(1, -1, -1, 1, 0, 0), (1, -1, 0, 0, -1, 1)]

def sidon_scan(paths, pos, w, syms):
    """all pairs of distinct unordered pairs {i,j},{k,l} with |x_i+x_j-x_k-x_l| <= 2w  (closed cells of width w)."""
    n = len(pos); J = len(syms[0])
    sums = sorted((pos[i] + pos[j], i, j) for i in range(n) for j in range(i, n))
    near = exact = lvl_unbal = 0
    for a in range(len(sums)):
        sa, i, j = sums[a]
        b = a + 1
        while b < len(sums) and sums[b][0] - sa <= 2 * w:
            _, k, l = sums[b]
            mult = (1 if i == j else 2) * (1 if k == l else 2) * 2
            near += mult
            if sums[b][0] == sa: exact += mult
            if any(sorted((syms[i][q], syms[j][q])) != sorted((syms[k][q], syms[l][q])) for q in range(J)):
                lvl_unbal += mult
            b += 1
    return near, exact, lvl_unbal

def brute(rows, paths, pos, w, syms):
    """ordered tuples, exhaustive: near-zero (cells could contain a solution) and path-unbalanced."""
    n = len(pos); k = len(rows[0]); J = len(syms[0])
    posr = [sum(c for c in r if c > 0) for r in rows]
    near = exact = lvl = 0
    for tup in itertools.product(range(n), repeat=k):
        res = [sum(c * pos[i] for c, i in zip(r, tup)) for r in rows]
        if any(abs(x) > p * w for x, p in zip(res, posr)): continue
        if balanced(rows, tup): continue
        near += 1
        exact += all(x == 0 for x in res)
        lvl += any(not balanced(rows, [syms[i][q] for i in tup]) for q in range(J))
    return near, exact, lvl

def six_scan(paths, pos, w, syms):
    """x-y=z-w=u-v ; each row has pos=2. ordered tuples."""
    n = len(pos); J = len(syms[0])
    d = sorted((pos[i] - pos[j], i, j) for i in range(n) for j in range(n))
    vals = [x[0] for x in d]
    import bisect
    near = exact = lvl = 0
    for a in range(len(d)):
        lo = bisect.bisect_left(vals, vals[a] - 2 * w); hi = bisect.bisect_right(vals, vals[a] + 2 * w)
        x, y = d[a][1], d[a][2]
        for b in range(lo, hi):
            z, ww = d[b][1], d[b][2]
            for c in range(lo, hi):
                u_, v_ = d[c][1], d[c][2]
                tup = (x, y, z, ww, u_, v_)
                if balanced(SIX, tup): continue
                near += 1
                exact += (vals[a] == vals[b] == vals[c])
                lvl += any(not balanced(SIX, [syms[i][q] for i in tup]) for q in range(J))
    return near, exact, lvl

def run(name, L, t, C, mode, seeds, six=False, check_brute=False):
    tot = [0, 0, 0]; info = None
    for s in seeds:
        paths, pos, w, syms, info = build(L, t, C, mode, s)
        r = six_scan(paths, pos, w, syms) if six else sidon_scan(paths, pos, w, syms)
        if check_brute:
            rb = brute(SIX if six else SID, paths, pos, w, syms)
            assert tuple(rb) == tuple(r), (rb, r)
        for q in range(3): tot[q] += r[q]
    print(f"{name:34s} eq={'six' if six else 'sidon'} L={L} t={t} C={C} mode={mode:7s} seeds={len(seeds)} "
          f"paths={math.prod(L)} sizes={info['sizes']} N={info['N']} | path-unbalanced near-zero={tot[0]} "
          f"exact-zero={tot[1]} level-unbalanced={tot[2]}", flush=True)
    return tot

if __name__ == '__main__':
    which = sys.argv[1]
    S5 = range(5)
    if which == 'small':
        # cross-validate scan against brute force once
        run('A doc full tag (brute check)', (3, 3, 3), (0, 0, 2), 5, 'doc', [0], check_brute=True)
        run('A notag control (brute check)', (3, 3, 3), (0, 0, 0), 5, 'doc', [0], check_brute=True)
        run('six doc full tag (brute check)', (2, 2, 2), (0, 0, 2), 5, 'doc', [0], six=True, check_brute=True)
        for C in (1, 2, 3, 4, 5, 6):
            run(f'A doc full tag C={C}', (3, 3, 3), (0, 0, 2), C, 'doc', S5)
        for C in (1, 2, 3, 4, 5):
            run(f'B doc 4 levels C={C}', (2, 2, 2, 4), (0, 0, 1, 3), C, 'doc', S5)
        for C in (1, 2, 3, 4, 5):
            run(f'B current-index C={C}', (2, 2, 2, 4), (0, 0, 1, 3), C, 'current', S5)
            run(f'A current-index C={C}', (3, 3, 3), (0, 0, 2), C, 'current', S5)
        run('B none', (2, 2, 2, 4), (0, 0, 1, 3), 5, 'none', [0])
        run('B notag doc', (2, 2, 2, 4), (0, 0, 0, 0), 5, 'doc', S5)
        run('C partial tags doc', (2, 3, 2, 3, 2), (0, 0, 1, 1, 2), 5, 'doc', S5)
        run('C partial tags doc C=3', (2, 3, 2, 3, 2), (0, 0, 1, 1, 2), 3, 'doc', S5)
        run('C partial tags doc C=2', (2, 3, 2, 3, 2), (0, 0, 1, 1, 2), 2, 'doc', S5)
    if which == 'six':
        for C in (1, 2, 3, 5):
            run(f'six doc full tag C={C}', (2, 2, 3), (0, 0, 2), C, 'doc', S5, six=True)
        run('six notag', (2, 2, 3), (0, 0, 0), 5, 'doc', S5, six=True)
        run('six 4 levels', (2, 2, 2, 2), (0, 0, 1, 3), 5, 'doc', S5, six=True)
        run('six current C=5', (2, 2, 3), (0, 0, 2), 5, 'current', S5, six=True)
        run('six current C=3', (2, 2, 3), (0, 0, 2), 3, 'current', S5, six=True)
        run('six joint', (2, 2, 2, 2), (0, 0, 0, 3), 5, 'joint', S5, six=True)
    if which == 'big':
        S = range(8)
        run('D doc late full tag', (2, 2, 2, 16), (0, 0, 0, 3), 5, 'doc', S)
        run('D JOINT per-prefix control', (2, 2, 2, 16), (0, 0, 0, 3), 5, 'joint', S)
        run('D doc C=3', (2, 2, 2, 16), (0, 0, 0, 3), 3, 'doc', S)
        run('D doc C=2', (2, 2, 2, 16), (0, 0, 0, 3), 2, 'doc', S)
        run('D doc C=1', (2, 2, 2, 16), (0, 0, 0, 3), 1, 'doc', S)
        run('D current C=3', (2, 2, 2, 16), (0, 0, 0, 3), 3, 'current', S)
        run('D current C=4', (2, 2, 2, 16), (0, 0, 0, 3), 4, 'current', S)
    if which == 'big2':
        S = range(4)
        run('E doc 5 levels', (3, 3, 2, 2, 5), (0, 0, 1, 2, 4), 5, 'doc', S)
        run('E JOINT control', (3, 3, 2, 2, 5), (0, 0, 1, 2, 4), 5, 'joint', S)
        run('F doc partial', (4, 4, 4, 4), (0, 0, 1, 1), 5, 'doc', S)
        run('G doc (3,3,8) joint', (3, 3, 1, 10), (0, 0, 0, 3), 5, 'joint', S)
        run('G doc (3,3,1,10)', (3, 3, 1, 10), (0, 0, 0, 3), 5, 'doc', S)
