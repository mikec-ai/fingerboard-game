# Theorem 5: words with F <= (r+1) k (both variants) and substring complexity delta >= prod(q)/(r q_r).
# Builds the program, replays it with the independent referee in both variants, checks the closed
# form of the word, counts distinct windows exactly, and reports LZ77 / RePair for scale.
import sys, math, numpy as np
from foldlib import *
from measures import *
def family(k, qs):
    n = 2 ** k - 1; c0 = 2 ** (k - 1)
    prog = [pf_phase(c0, 1, k - 1, 1, 1)]
    for q in qs:
        j = 0
        while q * (2 ** (j + 1) - 1) <= c0 - 1: j += 1
        prog.append(pf_phase(c0, q, j, 1, -1))
    return n, c0, prog
def chi(e):
    while e % 2 == 0: e //= 2
    return 1 if e % 4 == 1 else -1
print('k n qs F_upper=turns | d_l >= 2*prod(q)? l d_l delta>= | z z_rc repair | n/log2n')
cases = [(13, (5, 9)), (15, (9, 13)), (17, (17, 21)), (19, (29, 33)), (19, (5, 9, 13)), (19, (129, 133))]
if '--long' in sys.argv: cases += [(21, (61, 65)), (23, (129, 133)), (23, (13, 17, 21))]
for k, qs in cases:
    n, c0, prog = family(k, qs); r = len(qs)
    ink = replay(n, prog, strict=False); ink2 = replay(n, prog, strict=True)
    assert (ink == ink2).all() and (ink[1:n + 1] != 0).all()
    rad = 2 ** (k - 3)
    for e in list(range(1, rad)) + list(range(-rad + 1, 0)):
        exp = -chi(e) * (-1 if any(e % q == 0 for q in qs) else 1)
        assert ink[c0 + e] == exp, (k, qs, e)
    w = ''.join('M' if v > 0 else 'V' for v in ink[1:n + 1])
    l = 2 * r * qs[-1]; P = math.prod(qs)
    hyp = qs[0] >= 64 * r and l <= 2 * qs[0] * qs[1] and 2 * P + l + 4 <= rad
    region = w[c0: c0 + min(rad - 1, 2 * P + l)]          # sites c0+1 .. : the windows used in the proof
    dl = distinct(region, l); dl_all = distinct(w, l) if n < 600000 else dl
    ok = dl >= min(2 * P, len(region) - l + 1)
    zz = lz77(w) if n < 600000 else -1; zr = lz77(w, True) if n < 600000 else -1
    rp = repair(w) if n < 140000 else -1
    print(k, n, qs, cost(prog), '|', 'thm-hypotheses' if hyp else 'small-case', ok, l, dl_all, round(dl_all / l, 1), '|', zz, zr, rp, '|', round(n / math.log2(n)))
