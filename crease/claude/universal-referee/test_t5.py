# Theorem 5.  (1) programs built here from the statement, replayed by the referee's seg_np in the
# strict AND carried variants; closed form checked on |e| < 2^(k-3).  (2) the l-windows starting at
# c+x, 1 <= x <= 2*prod(q), are pairwise distinct: checked EXACTLY (rank doubling, no hashing), on the
# replayed word where it fits and on the closed-form word otherwise.
import sys, math
import numpy as np
from ref import *
LONG = '--long' in sys.argv
def chi_arr(e):                      # +1 iff odd part = 1 mod 4 ; e > 0 array
    e = e.copy(); 
    while True:
        ev = (e % 2 == 0)
        if not ev.any(): break
        e[ev] //= 2
    return np.where(e % 4 == 1, 1, -1).astype(np.int8)
def closed(E, qs):                   # w(c+e) for e = 1..E
    e = np.arange(1, E + 1, dtype=np.int64); mu = np.ones(E, dtype=np.int8)
    for q in qs: mu[q - 1::q] = -1
    return (-chi_arr(e) * mu).astype(np.int8)
def distinct_windows(a, l, count):
    """exact: are the windows a[x:x+l], x = 0..count-1, pairwise distinct?  returns number of distinct."""
    ids = (a[:count + l] > 0).astype(np.int64); L = 1
    while 2 * L <= l:
        m = len(ids) - L; key = ids[:m] * (int(ids.max()) + 1) + ids[L:L + m]
        ids = np.unique(key, return_inverse=True)[1].astype(np.int64); L *= 2
    if L < l:
        m = len(ids) - (l - L); key = ids[:m] * (int(ids.max()) + 1) + ids[l - L:l - L + m]
        ids = np.unique(key, return_inverse=True)[1].astype(np.int64)
    return len(np.unique(ids[:count]))
def program(k, qs):
    c = 2 ** (k - 1); prog = [[(c, 1)] + [(c + 2 ** (k - 1) - 2 ** (k - 1 - i), 1) for i in range(1, k)]]
    for q in qs:
        j = 0
        while q * (2 ** (j + 1) - 1) <= c - 1: j += 1
        prog.append([(c, 1)] + [(c + q * (2 ** j - 2 ** (j - i)), -1) for i in range(1, j + 1)])
    return c, prog
def hyp(k, qs):
    r = len(qs); l = 2 * r * qs[-1]; P = math.prod(qs)
    return (all(q % 4 == 1 for q in qs) and all(math.gcd(a, b) == 1 for i, a in enumerate(qs) for b in qs[i + 1:]) and qs[0] >= 64 * r
            and (r < 2 or r * qs[-1] <= qs[0] * qs[1]) and 2 * P + l + 4 <= 2 ** (k - 3))
cases = [(13, (65,)), (19, (129, 133)), (20, (129, 137)), (17, (17, 21)), (19, (5, 9, 13))] + ([(22, (257, 261)), (21, (193, 197))] if LONG else [])
for k, qs in cases:
    n = 2 ** k - 1; c, prog = program(k, qs); r = len(qs)
    a = seg_np(n, prog, strict=True); b = seg_np(n, prog, strict=False)
    assert (a == b).all() and (a[1:n + 1] != 0).all()
    rad = 2 ** (k - 3); cf = closed(rad - 1, qs)
    assert (a[c + 1:c + rad] == cf).all() and (a[c - rad + 1:c][::-1] == -cf).all()      # chi(-e) = -chi(e)
    l = 2 * r * qs[-1]; P = math.prod(qs); cnt = min(2 * P, rad - 1 - l)
    d = distinct_windows(a[c + 1:], l, cnt)
    print(f'T5 k={k} n={n} q={qs}: {cost(prog)} turns <= (r+1)k = {(r + 1) * k}; strict-legal; closed form exact on |e| < 2^{k - 3}; hypotheses {"MET" if hyp(k, qs) else "not met"}; '
          f'{d} distinct of the first {cnt} windows of length {l} (2*prod q = {2 * P}) -> delta >= {d / l:.1f}')
    if hyp(k, qs): assert d == 2 * P
# closed-form word only (replay would need n ~ 2^27): three combs and assorted two-comb cases meeting the hypotheses
import random; random.seed(5)
cf_cases = [(193, 197, 201), (193, 197, 205), (129, 133), (133, 137), (129, 257), (129, 2053), (257, 261, 265, 269)[:3]]
if LONG: cf_cases += [(257, 269, 277, 281)]
for qs in cf_cases:
    r = len(qs); l = 2 * r * qs[-1]; P = math.prod(qs)
    assert all(q % 4 == 1 for q in qs) and all(math.gcd(a_, b_) == 1 for i, a_ in enumerate(qs) for b_ in qs[i + 1:]) and qs[0] >= 64 * r
    cf = closed(2 * P + l + 2, qs); d = distinct_windows(cf, l, 2 * P)
    print(f'T5 closed-form word, q={qs}: {d} distinct among the 2*prod(q) = {2 * P} windows of length {l}: {"all distinct" if d == 2 * P else "COLLISION"}; one more window: {distinct_windows(cf, l, 2 * P + 1)}')
# how sharp: hypotheses violated on purpose
for qs in [(5, 9), (5, 13), (9, 13), (5, 9, 13), (13, 17)]:
    r = len(qs); l = 2 * r * qs[-1]; P = math.prod(qs); cf = closed(2 * P + l + 2, qs); d = distinct_windows(cf, l, 2 * P)
    print(f'   outside the hypotheses (q1 < 64r), q={qs}: {d} of {2 * P} windows distinct')
