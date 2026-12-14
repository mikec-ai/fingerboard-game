"""E2. What survives of Nechiporuk's method: the single-chain window lemma and its product form.

Lemma W (Codex, HARD.md section 4; re-checked here from scratch): the ternary ink (M, V, blank) of one
phase with k turns (centre included) has at most 1 + 2 k l distinct windows of length l, counted up
to reversal-with-sign-exchange.  Exhaustive over all phases for n <= NMAX, all l; random for larger n.
Product form: a program whose phases have k_1..k_p turns writes a word with at most
prod_i 2 (1 + 2 k_i l) distinct l-windows.  The second table shows that the product is essentially
needed: on the comb family of fold-compress Theorem 5 the window count exceeds the ADDITIVE quantity
sum_i (1 + 2 k_i l) many times over, so no additive (sum over chains) bound of Nechiporuk type holds.
"""
import sys, os, math, random, itertools
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fold-compress'))
from foldlib import replay, pf_phase, cost

def nwin(ink, l, up_to_rc=True):
    s = set()
    for i in range(len(ink) - l + 1):
        t = tuple(ink[i:i + l])
        if up_to_rc:
            r = tuple(-v for v in reversed(t)); t = min(t, r)
        s.add(t)
    return len(s)

def all_phases(n):
    for c in range(1, n + 1):
        R = min(c - 1, n - c)
        for k in range(0, R + 1):
            for ds in itertools.combinations(range(1, R + 1), k):
                yield [(c, 1)] + [(c + d, 1) for d in ds]     # senses do not change the count much; vary below

NMAX = int(sys.argv[1]) if len(sys.argv) > 1 else 13
rng = random.Random(3); worst = 0.0; cnt = 0
for n in range(1, NMAX + 1):
    for ph in all_phases(n):
        for rep in range(2):
            ph2 = [(H, rng.choice([1, -1])) for H, _ in ph]
            ink = [int(v) for v in replay(n, [ph2])[1:n + 1]]
            k = len(ph2)
            for l in range(1, n + 1):
                d = nwin(ink, l); assert d <= 1 + 2 * k * l, (n, ph2, l, d)
                worst = max(worst, d / (1 + 2 * k * l)); cnt += 1
print('Lemma W: exhaustive hinge sets n <= %d (two random sense vectors each), %d (phase, l) pairs, max ratio windows/(1+2kl) = %.3f' % (NMAX, cnt, worst))
worst = 0; cnt = 0
for _ in range(3000):
    n = rng.randint(50, 3000); c = rng.randint(2, n - 1); R = min(c - 1, n - c)
    k = rng.randint(1, min(R, 14))
    if rng.random() < 0.5:
        hs = sorted(rng.sample(range(1, R + 1), k))
    else:                                   # halving-type hinges: many layers
        hs = []; h = 0; step = R // 2 + 1
        while step >= 1 and len(hs) < k:
            h += step; hs.append(min(h, R)); step //= 2
        hs = sorted(set(hs))
    ph = [(c, 1)] + [(c + d, rng.choice([1, -1])) for d in hs]
    ink = [int(v) for v in replay(n, [ph])[1:n + 1]]
    for l in (1, 2, 3, 5, 8, 13, 21, 40):
        if l <= n:
            d = nwin(ink, l); assert d <= 1 + 2 * len(ph) * l; worst = max(worst, d / (1 + 2 * len(ph) * l)); cnt += 1
print('Lemma W: %d random (phase, l) pairs with n up to 3000, max ratio %.3f' % (cnt, worst))

print('comb words: distinct l-windows S_l against the additive sum and the product bound')
for k, qs in [(13, (5, 9)), (15, (9, 13)), (17, (17, 21)), (17, (5, 9, 13))]:
    n = 2 ** k - 1; c0 = 2 ** (k - 1); prog = [pf_phase(c0, 1, k - 1, 1, 1)]
    for q in qs:
        j = 0
        while q * (2 ** (j + 1) - 1) <= c0 - 1: j += 1
        prog.append(pf_phase(c0, q, j, 1, -1))
    ink = [int(v) for v in replay(n, prog, strict=True)[1:n + 1]]
    l = 2 * len(qs) * qs[-1]
    S = nwin(ink, l, up_to_rc=False); bound = math.prod(2 * (1 + 2 * len(ph) * l) for ph in prog)
    add = sum(1 + 2 * len(ph) * l for ph in prog)
    print('  k=%d qs=%s phases=%d turns=%d  l=%d  S_l=%d  additive=%d (S_l/additive=%.1f)  product=%.3g  n=%d' % (k, qs, len(prog), cost(prog), l, S, add, S / add, bound, n))
    assert S <= bound
print('E2 ok')
