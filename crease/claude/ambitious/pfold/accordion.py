"""Accordion words (Theorem B).  One phase, centre c = r^K, levels e = K-1..0, at level e the hinges
r^K - r^(e+1) + j r^e (j = 1..r-1), senses s[e][j].  Checks, by the dense referee foldlib.replay:
 (the closed formula (2) is for ODD radix only; even radices are run to show that it then fails)
 (1) for odd r and every sense choice the phase is carried-legal and writes all 2 r^K - 1 sites;
 (2) the word is w(c) = s0, and for x != c with d = |x - c|, e = v_r(d), rho = (d / r^e) mod r,
     par = floor(d / r^(e+1)) mod 2:  w(c + d) = s[e][rho] if par = 0 else -s[e][r - rho];  w(c - d) = -w(c + d);
 (3) with antisymmetric senses s[e][r - rho] = -s[e][rho] it is the Toeplitz word x -> s[v_r(x)][last nonzero digit];
     for r = p = 3 mod 4 and s = Legendre symbol this is the Legendre Toeplitz word, in (p-1)K + 1 turns;
 (4) for p = 1 mod 4 the Legendre Toeplitz word is symmetric about p^K, hence not a one-phase word."""
import sys, os, random, itertools
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fold-compress'))
import numpy as np
from foldlib import replay, Illegal
from words import toeplitz_legendre, legendre, v_p
def acc_phase(r, K, s0, s):
    c = r ** K
    return [(c, s0)] + [(c + r ** K - r ** (e + 1) + j * r ** e, s[e][j]) for e in range(K - 1, -1, -1) for j in range(1, r)]
def predicted(r, K, s0, s):
    c = r ** K; w = {c: s0}
    for d in range(1, c):
        e, y = v_p(d, r); rho = y % r; par = (d // r ** (e + 1)) % 2
        z = s[e][rho] if par == 0 else -s[e][r - rho]
        w[c + d] = z; w[c - d] = -z
    return [w[x] for x in range(1, 2 * c)]
if __name__ == '__main__':
    random.seed(3)
    for r, K in [(3, 1), (3, 2), (3, 3), (3, 6), (5, 1), (5, 2), (5, 4), (7, 2), (7, 3), (9, 2), (11, 2), (4, 2), (6, 2)]:
        n = 2 * r ** K - 1; ok = 0; trials = 20
        for _ in range(trials):
            s = [{j: random.choice((1, -1)) for j in range(1, r)} for _ in range(K)]; s0 = random.choice((1, -1))
            try:
                ink = replay(n, [acc_phase(r, K, s0, s)])
                ok += list(ink[1:n + 1]) == predicted(r, K, s0, s)
            except Illegal as ex:
                pass
        strict_ok = True
        try: replay(n, [acc_phase(r, K, 1, [{j: 1 for j in range(1, r)} for _ in range(K)])], strict=True)
        except Illegal: strict_ok = False
        print('radix %2d levels %d  n = %7d  turns = %3d  log2(n+1) = %5.2f  formula holds in %d/%d random sense choices  strict-legal: %s' % (r, K, n, (r - 1) * K + 1, np.log2(n + 1), ok, trials, strict_ok))
    for p in (3, 7, 11, 19, 5, 13, 17):
        K = 2 if p > 7 else 3; n = 2 * p ** K - 1
        s = [{j: legendre(j, p) for j in range(1, p)} for _ in range(K)]
        ink = replay(n, [acc_phase(p, K, 1, s)]); T = toeplitz_legendre(n, p)
        c = p ** K; sym = all(T[c + d - 1] == T[c - d - 1] for d in range(1, c)); anti = all(T[c + d - 1] == -T[c - d - 1] for d in range(1, c))
        print('p = %2d (p mod 4 = %d): accordion phase with Legendre senses writes the Legendre Toeplitz word: %-5s | word antisymmetric about p^K: %-5s symmetric: %s' % (p, p % 4, list(ink[1:n + 1]) == T, anti, sym))
