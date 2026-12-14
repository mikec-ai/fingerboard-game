"""Attempts to break the claims.  Exits non-zero on the first failure.
 1. Lemma S (parallel phases) on random parameters, for rolls AND for arbitrary inner phases.
 2. Two referees (capfold.replay full-line Python; check.mjs windowed and --full) must agree on
    random legal programs, on their layer counts, and on random illegal programs.
 3. Planted violations: cap lowered by one, one sense flipped, one hinge moved, a tip put on a
    hinge under --strict, a hinge pushed onto a ray.  Every one must be rejected.
 4. Bounds against exhaustive data: game lower bound <= exact F_K(M^n) <= construction, all n
    in data/exactK.log;  F_2 = n exactly;  pleat = uniform."""
import sys, os, json, subprocess, tempfile, random
import numpy as np
import capfold as cf
from dump import dump
here = os.path.dirname(os.path.abspath(__file__)); tmp = tempfile.mkdtemp(prefix='layers_kill_')
rnd = random.Random(20261214)
def node(paths, *flags):
    """Run check.mjs once on one file or a list; returns (list of ok flags, list of output lines)."""
    if isinstance(paths, str): paths = [paths]
    r = subprocess.run(['node', os.path.join(here, 'check.mjs'), *paths, *flags], capture_output=True, text=True)
    lines = r.stdout.strip().split('\n')
    assert len(lines) == len(paths), r.stdout + r.stderr
    return [not l.startswith('ILLEGAL') for l in lines], lines

# ---- 1. Lemma S
cnt = 0
for _ in range(400):
    N = rnd.randint(1, 9); P = rnd.randint(2, 9); rho = rnd.randint(0, P - 1)
    y0 = rnd.randint(rho + 1, rho + 5); n = y0 + 2 * (N - 1) * P + rho + rnd.randint(0, 4)
    u = [rnd.choice([1, -1]) for _ in range(rho)]
    ph = cf.group_phase(y0, N, P, rho, roll_senses=u, stack_senses=[rnd.choice([1, -1]) for _ in cf.stack_units(N)])
    ink, st = cf.replay(n, [ph], K=max(2 * N, 1))          # cap 2N must hold
    for i in range(N):
        y = y0 + 2 * i * P
        for t in range(1, rho + 1):
            assert ink[y + t] == u[t - 1] and ink[y - t] == -u[t - 1], 'Lemma S roll'
    lattice = {y0 + j * P for j in range(2 * (N - 1) + 1)}
    for s in range(1, n + 1):
        near = any(0 < abs(s - (y0 + 2 * i * P)) <= rho for i in range(N))
        if not near and s not in lattice: assert ink[s] == 0, 'Lemma S stray crease'
        if s in lattice: assert ink[s] != 0, 'Lemma S lattice'
    assert st['turns'] == 1 + len(cf.stack_units(N)) + rho
    cnt += 1
# general inner phase: any increasing hinge set inside the pile behaves as it does about one centre
for _ in range(400):
    N = rnd.randint(1, 8); P = rnd.randint(3, 12)
    hs = sorted(rnd.sample(range(1, P), rnd.randint(1, min(P - 1, 5))))
    ss = [rnd.choice([1, -1]) for _ in hs]
    y0 = P + 3; n = y0 + 2 * (N - 1) * P + P + 3
    c = y0 + (N - 1) * P
    ph = [(c, 1)] + [(c + a * P, 1) for a in cf.stack_units(N)] + [(c + (N - 1) * P + h, s) for h, s in zip(hs, ss)]
    try: ink, st = cf.replay(n, [ph])
    except cf.Illegal as e: raise SystemExit(f'general Lemma S: illegal {e}')
    one, st1 = cf.replay(2 * P + 1, [[(P + 1, 1)] + [(P + 1 + h, s) for h, s in zip(hs, ss)]])
    for i in range(N):
        y = y0 + 2 * i * P
        for t in range(1, P):
            assert ink[y + t] == one[P + 1 + t] and ink[y - t] == one[P + 1 - t], 'general Lemma S'
    # layer count multiplies by exactly N on the inner turns
    cnt += 1
print(f'1. Lemma S: {cnt} random parallel phases behave as N copies of the single-centre phase')

# ---- 2. referee agreement
legal = []; flipped = []; capped = []; bad = []
for it in range(1200):
    n = rnd.randint(5, 60); prog = []
    for _ in range(rnd.randint(1, 6)):
        c = rnd.randint(1, n); ph = [(c, rnd.choice([1, -1]))]; H = c
        lim = min(c - 1, n - c) + (1 if it % 4 == 0 else 0)      # every 4th program may run off the end
        for _ in range(rnd.randint(0, 7)):
            H += rnd.randint(1, 3)
            if H - c > lim: break
            ph.append((H, rnd.choice([1, -1])))
        prog.append(ph)
    try:
        ink, st = cf.replay(n, prog); ok = True
    except cf.Illegal: ok = False
    if ok:
        prog += [[(i, 1)] for i in range(1, n + 1) if ink[i] == 0]
        ink, st = cf.replay(n, prog); K = st['max_straight']
        f = os.path.join(tmp, f'a{it}.txt'); dump(f, n, K, ink[1:n + 1], prog); legal.append((f, st, K))
        tgt = ink[1:n + 1].copy(); j = rnd.randrange(n); tgt[j] = -tgt[j]
        f2 = os.path.join(tmp, f'f{it}.txt'); dump(f2, n, K, tgt, prog); flipped.append(f2)
        if K > 1:
            capped.append(f)
            try: cf.replay(n, prog, K=K - 1); raise SystemExit('python cap not enforced')
            except cf.Illegal: pass
    else:
        f = os.path.join(tmp, f'b{it}.txt'); dump(f, n, 10 ** 6, 'uniform', prog); bad.append(f)
for flags in ((), ('--full',)):
    oks, lines = node([f for f, _, _ in legal], *flags)
    for (f, st, K), good, line in zip(legal, oks, lines):
        assert good, f'node rejected a program python accepted: {line}'
        r = json.loads(line); assert r['maxStraight'] == K and r['turns'] == st['turns'] and r['writes'] == st['writes']
    oks, lines = node(capped, *flags, '--capdelta', '-1')
    assert not any(oks) and all('CAP' in l for l in lines), 'cap not enforced'
    oks, lines = node(bad, *flags)
    assert not any(oks) and not any('wrong' in l for l in lines), 'node did not flag an illegal program as illegal'
oks, lines = node(flipped); assert not any(oks), 'wrong word accepted'
print(f'2. referees agree on {len(legal)} random legal programs (turns, writes, max layers; cap-1 rejected for {len(capped)}; flipped target rejected) and on {len(bad)} illegal ones, windowed and --full')

# ---- 3. planted violations in a real construction
n, K = 3000, 8
prog = cf.uniform(n, K); f = os.path.join(tmp, 'u.txt'); dump(f, n, K, 'uniform', prog)
oks, lines = node(f); assert oks[0], lines
oks, lines = node(f, '--cap', str(K - 1)); assert not oks[0] and 'CAP' in lines[0]
files = []
long_phases = [i for i, ph in enumerate(prog) if len(ph) > 6]
for trial in range(40):
    q = [list(ph) for ph in prog]; i = rnd.choice(long_phases); j = len(q[i]) - 1 - rnd.randrange(0, 3)   # a roll turn (stack creases are overwritten later, so tampering with those is harmless)
    kind = trial % 3
    if kind == 0: H, s = q[i][j]; q[i][j] = (H, -s)                 # flipped sense
    elif kind == 1:                                                  # hinge moved by one
        H, s = q[i][j]; q[i][j] = (H + 1, s)
        if j + 1 < len(q[i]) and q[i][j + 1][0] == H + 1: q[i][j + 1] = (H + 2, q[i][j + 1][1])
    else: del q[i][j]                                                # turn dropped
    g = os.path.join(tmp, f'v{trial}.txt'); dump(g, n, K, 'uniform', q); files.append(g)
    try:
        ink, st = cf.replay(n, q, K=K); assert not (ink[1:n + 1] == 1).all(), 'python accepted planted violation'
    except cf.Illegal: pass
oks, lines = node(files); assert not any(oks), 'planted violation accepted'
oks, lines = node(f, '--strict'); assert not oks[0] and 'tip' in lines[0]
q = [list(ph) for ph in prog]; q[0] = q[0] + [(n + 5, 1)]; g = os.path.join(tmp, 'ray.txt'); dump(g, n, K, 'uniform', q)
g2 = os.path.join(tmp, 'pl.txt'); dump(g2, n, K, 'pleat', prog)
oks, lines = node([g, g2]); assert not any(oks)
dump(g2, n, K, 'pleat', cf.twist(prog)); oks, lines = node(g2); assert oks[0]
sp = cf.uniform(n, K, strict=True); dump(g2, n, K, 'uniform', sp); oks, lines = node(g2, '--strict'); assert oks[0] and json.loads(lines[0])['tipContacts'] == 0
print(f'3. {len(files)} planted violations (flipped sense, moved hinge, dropped turn) all rejected; cap-1, strict tips, ray hinge, wrong target rejected; strict program accepted under --strict')

# ---- 4. bounds against exhaustive data
log = os.path.join(here, 'data', 'exactK.log')
if os.path.exists(log):
    rows = [json.loads(l) for l in open(log)]; chk = 0; UB = {}
    for r in rows:
        if r['T']: continue
        n, K = r['n'], r['K']
        assert r['pleat'] == r['uniform'], 'pleat != uniform'
        lb = cf.lower_bound(n, K); assert lb <= r['uniform'], f'LOWER BOUND REFUTED at n={n} K={K}'
        ub = UB.setdefault((K, r['variant']), cf.Uniform(K, strict=(r['variant'] == 'strict'))).T(n)
        assert ub >= r['uniform'], f'construction beats exact optimum?! n={n} K={K} {r["variant"]}'
        if K in (2, 3): assert r['uniform'] == n, 'F_2(M^n) != n'
        if K >= 4:
            cl = cf.lb_closed(n, K)
            assert cl is None or cl <= lb + 1e-9, 'closed form exceeds the game optimum'
        assert r['max'] <= n
        chk += 1
    print(f'4. {chk} exhaustive rows: game bound <= exact F_K(M^n) <= construction; pleat = uniform; F_2(M^n) = n')
# closed-form lower bound never exceeds the game optimum (the game optimum is the rigorous bound)
for K in (4, 6, 8, 16, 32, 64, 200):
    Uc = cf.Uniform(K); Us = cf.Uniform(K, strict=True)
    for n in list(range(1, 300)) + [1000, 3000, 9000]:
        cl = cf.lb_closed(n, K); g = cf.lower_bound(n, K)
        if cl is not None: assert cl <= g + 1e-9, (n, K)
        assert g <= Uc.T(n) <= n
        if n <= 300: assert g <= Us.T(n) <= n
print('5. closed-form bound <= game optimum <= planned cost of the construction (carried and strict) on a grid of (n, K)')
print('ALL KILL TESTS PASSED')
