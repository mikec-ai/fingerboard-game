#!/usr/bin/env python3
"""Constructive upper bound U(n) with explicit legal plans (strict model).
Ingredients (all proved in REPORT.md):
  split    : f(a+b) <= f(a)+f(b)                        (contiguous pieces)
  cascade  : n = 2^k-1: fold centre 2^(k-1), then offsets 2^(k-2),...,1 (k folds);
             the wrong sites that remain are k-1 arithmetic progressions ("teeth")
             of sizes 2^(k-2),...,2,1 and each is a scaled copy of the problem.
  base     : exact optimal plans from the exhaustive search (exact.jsonl) when present.
Writes plans in the recentred format; convert.py + replay.py check them independently.
usage: gen.py maxN [--nobase]  -> lines of JSON on stdout
"""
import sys, json, os
sys.setrecursionlimit(10000)
maxN = int(sys.argv[1]); nobase = '--nobase' in sys.argv
base = {}
if not nobase and os.path.exists('exact.jsonl'):
    for line in open('exact.jsonl'):
        try: r = json.loads(line)
        except Exception: continue
        if r.get('plan'): base[r['n']] = r['plan']
def cascade_teeth(k):
    """simulate the full cascade on 2^k-1 sites (recentred model); return (phase, teeth)
    teeth = list of (first, step, count) of the wrong sites afterwards."""
    n = 2**k-1; c = 2**(k-1)
    x = [abs(i-c) for i in range(n+2)]; wrong = set()
    phase = [[c, 'M']]
    for j in range(k-2, -1, -1):
        h = 2**j
        for i in range(1, n+1):
            if x[i] == h and x[i-1] != x[i+1]:
                if not (x[i-1] < h): wrong.add(i)      # sense 'M': M iff x[i-1] < h
        phase.append([h, 'M']); x = [abs(v-h) for v in x]
    teeth = []; rest = sorted(wrong)
    for v in range(k-1):
        t = [i for i in rest if (i-c) % 2**(v+1) == 2**v]
        if not t: continue
        step = 2**(v+2)
        assert all(b-a == step for a, b in zip(t, t[1:])), "tooth is not an AP"
        teeth.append((t[0], step, len(t)))
    assert sum(t[2] for t in teeth) == len(wrong) == 2**(k-1)-1
    return phase, teeth
U = [0]*(maxN+1); how = [None]*(maxN+1)
tcache = {}
for n in range(1, maxN+1):
    best = (1, ('base',)) if n == 1 else None
    if n == 1 and 1 not in base: base[1] = [[[1, 'M']]]
    if n in base: best = (sum(len(p) for p in base[n]), ('base',))
    k = n.bit_length()
    if 2**k-1 == n and k >= 2:
        if k not in tcache: tcache[k] = cascade_teeth(k)
        ph, teeth = tcache[k]
        cst = k + sum(U[cnt] for _, _, cnt in teeth)
        if best is None or cst < best[0]: best = (cst, ('cascade', k))
    for a in range(1, n//2+1):
        cst = U[a]+U[n-a]
        if best is None or cst < best[0]: best = (cst, ('split', a))
    U[n], how[n] = best
def plan(n, a=0, s=1):
    """phases for the progression a+s*1..a+s*n"""
    h = how[n]
    emb = lambda ph: [[a+s*ph[0][0], ph[0][1]]] + [[s*o, g] for o, g in ph[1:]]
    if h[0] == 'base': return [emb(p) for p in base[n]]
    if h[0] == 'split': return plan(h[1], a, s) + plan(n-h[1], a+s*h[1], s)
    ph, teeth = tcache[h[1]]
    out = [emb(ph)]
    for first, step, cnt in teeth: out += plan(cnt, a+s*(first-step), s*step)
    return out
want = [int(x) for x in sys.argv[2:] if x.isdigit()] or list(range(1, maxN+1))
for n in want:
    p = plan(n); assert sum(len(q) for q in p) == U[n]
    print(json.dumps({'n': n, 'cost': U[n], 'how': how[n][0], 'plan': p}, separators=(',', ':')))
