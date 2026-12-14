#!/usr/bin/env python3
"""Algorithm R ("block rounds"): constructive upper bounds with explicit legal plans.
Options tried for an all-wrong progression of k sites (memoised on k):
  base    exact optimal plan from exact.jsonl (k small)
  split   (2^j-1) + rest
  cascade k = 2^j-1: halving cascade, then each tooth (an arithmetic progression) recursively
  round   pile to period P=2^e+1 and roll (phase 1); then e phases that halve every block:
          lines on all block centres (spacing 2P), near-edge roll, ray-edge roll, the last
          roll position pairing the previous comb with a fully wrong class (absorbing it);
          whatever is wrong afterwards is cut greedily into arithmetic progressions and
          each is solved recursively as a scaled copy.
Every phase is produced by the recentred simulator below (running sum of offsets <= room),
and the final plans are re-checked by replay.py, which shares no code with this file.
usage: gen2.py n1 n2 ...   (JSON lines on stdout)
"""
import sys, json, os, functools
sys.setrecursionlimit(100000)
base = {}
if os.path.exists('exact.jsonl') and '--nobase' not in sys.argv:
    for line in open('exact.jsonl'):
        try: r = json.loads(line)
        except Exception: continue
        if r.get('plan'): base[r['n']] = r['plan']
class Illegal(Exception): pass
def run_phase(n, W, c, offsets, pick):
    R = min(c-1, n-c)
    if sum(offsets) > R: raise Illegal
    x = [abs(i-c) for i in range(n+2)]
    W = set(W); W.discard(c); phase = [[c, 'M']]
    for t, h in enumerate(offsets):
        up = []; dn = []
        for i in range(1, n+1):
            if x[i] == h and x[i-1] != x[i+1]: (up if x[i-1] < h else dn).append(i)
        if not (up or dn): raise Illegal
        s = pick(t, up, dn)
        for i in up: (W.discard if s else W.add)(i)
        for i in dn: (W.add if s else W.discard)(i)
        phase.append([h, 'M' if s else 'V'])
        x = [abs(v-h) for v in x]
    return W, phase
def round_phases(k, e):
    P = 2**e+1; c = (k+1)//2
    J = 0
    while P*2**(J+1)+P <= min(c-1, k-c): J += 1
    if J < 1: raise Illegal
    W = set(range(1, k+1)); phases = []
    W, ph = run_phase(k, W, c, [P*2**j for j in range(J-1, -1, -1)]+[1]*(P-1), lambda t, up, dn: True)
    phases.append(ph)
    s = P-1; beta = c
    while s >= 2:
        c2 = beta+s//2; L = 2*P; r = s//2
        offs = [L*2**j for j in range(J-2, -1, -1)]+[1]*r+[L-r-1]+[1]*(r-1)
        f = lambda i: 1 if 0 < ((i-c2) % (2*P)) < P else -1
        before = len(W)
        W, ph = run_phase(k, W, c2, offs, lambda t, up, dn: sum(map(f, dn)) >= sum(map(f, up)))
        if len(W) >= before: raise Illegal
        phases.append(ph); beta = c2; s //= 2
    return W, phases, P
def cut(W, P):
    """greedy cover of W by arithmetic progressions (first, step, count)"""
    W = set(W); out = []
    steps = sorted(set([2**i for i in range(13)]+[P*2**i for i in range(13)]))
    while W:
        best = (1, 1, min(W))
        for d in steps:
            for x in W:
                if x-d in W: continue
                l = 1
                while x+l*d in W: l += 1
                if l > best[0] or (l == best[0] and l > 1 and d > best[1]): best = (l, d, x)
        l, d, x = best
        out.append((x, d, l))
        for j in range(l): W.discard(x+j*d)
    return out
def cascade(k):
    n = 2**k-1; c = 2**(k-1)
    W, ph = run_phase(n, set(range(1, n+1)), c, [2**j for j in range(k-2, -1, -1)], lambda t, up, dn: True)
    return W, ph
memo = {}
def best(k):
    if k in memo: return memo[k]
    if k == 0: memo[k] = (0, ('nil',)); return memo[k]
    if k == 1: memo[k] = (1, ('single',)); return memo[k]
    opts = []
    if k in base: opts.append((sum(len(p) for p in base[k]), ('base',)))
    j = k.bit_length()
    if 2**j-1 == k:
        W, ph = cascade(j); aps = cut(W, 1)
        opts.append((j+sum(best(l)[0] for _, _, l in aps), ('cascade', ph, aps)))
    else:
        a = 2**(j-1)-1
        opts.append((best(a)[0]+best(k-a)[0], ('split', a)))
    if k >= 40:
        for e in range(2, 6):          # split off a round-friendly prefix 2(P*2^J+P)+1
            P = 2**e+1; J = 1
            while 2*(P*2**(J+1)+P)+1 < k: J += 1
            a = 2*(P*2**J+P)+1
            if 40 <= a < k: opts.append((best(a)[0]+best(k-a)[0], ('split', a)))
        for e in range(2, 7):
            try: W, phs, P = round_phases(k, e)
            except Illegal: continue
            aps = cut(W, P)
            opts.append((sum(len(p) for p in phs)+sum(best(l)[0] for _, _, l in aps), ('round', e, phs, aps)))
    memo[k] = min(opts, key=lambda o: o[0]); return memo[k]
def plan(k, a=0, s=1):
    cost, h = best(k)
    emb = lambda ph: [[a+s*ph[0][0], ph[0][1]]]+[[s*o, g] for o, g in ph[1:]]
    if h[0] == 'nil': return []
    if h[0] == 'single': return [[[a+s, 'M']]]
    if h[0] == 'base': return [emb(p) for p in base[k]]
    if h[0] == 'split': return plan(h[1], a, s)+plan(k-h[1], a+s*h[1], s)
    phs, aps = ([h[1]], h[2]) if h[0] == 'cascade' else (h[2], h[3])
    out = [emb(p) for p in phs]
    for first, step, cnt in aps: out += plan(cnt, a+s*(first-step), s*step)
    return out
for n in [int(v) for v in sys.argv[1:] if v.isdigit()]:
    p = plan(n); c = best(n)[0]; assert sum(len(q) for q in p) == c
    h = best(n)[1]
    print(json.dumps({'n': n, 'cost': c, 'how': h[0]+(str(h[1]) if h[0] == 'round' else ''), 'plan': p}, separators=(',', ':')))
    sys.stdout.flush()
