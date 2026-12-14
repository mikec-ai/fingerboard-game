"""E5. Mass production by reflection (an Uhlig-type lemma).

Lemma U.  Let a program with k turns and p phases write the (possibly partial) ink u on sites 1..L.
Put a new site C = L+1... precisely: on 2L+1 sites let the right copy occupy sites L+2..2L+1 and
C = L+1.  Replace every phase [c, H_1, .., H_j] by [C, C+c, C+H_1, .., C+H_j] (absolute hinges; the
first turn has a free sense).  The new program is legal under the same tip rule, has k + p turns,
and writes u on the right copy, the reverse-complement of u on the left copy, and C.
Iterating t times: 2^t copies for k + t p turns.
Checked with the independent full-line referee (fold-compress/foldlib.replay), strict and carried.
"""
import sys, os, random
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fold-compress'))
from foldlib import replay, Illegal, cost

def random_program(n, rng, strict):
    prog = []
    for _ in range(rng.randint(1, 6)):
        c = rng.randint(1, n); R = min(c - 1, n - c); k = rng.randint(0, min(R, 6))
        ph = [(c, rng.choice([1, -1]))] + [(c + d, rng.choice([1, -1])) for d in sorted(rng.sample(range(1, R + 1), k))]
        try: replay(n, [ph], strict=strict)
        except Illegal: continue
        prog.append(ph)
    return prog

def double(L, prog, rng):
    C = L + 1
    return [[(C, rng.choice([1, -1]))] + [(C + H, s) for H, s in ph] for ph in prog]

rng = random.Random(11); tested = 0; turns = 0
for strict in (False, True):
    for _ in range(1500):
        L = rng.randint(1, 40); prog = random_program(L, rng, strict)
        if not prog: continue
        u = replay(L, prog, strict=strict)[1:L + 1].copy(); n = L; P = prog
        for t in range(1, 5):
            P2 = double(n, P, rng); n2 = 2 * n + 1
            ink = replay(n2, P2, strict=strict)               # raises Illegal if the lemma were false
            prev = replay(n, P, strict=strict)[1:n + 1]
            assert (ink[n + 2:n2 + 1] == prev).all()          # right copy
            assert (ink[1:n + 1] == -prev[::-1]).all()        # left copy = reverse-complement
            assert ink[n + 1] != 0
            assert cost(P2) == cost(P) + len(P)
            P, n = P2, n2
        tested += 1; turns += cost(P)
print('Lemma U: %d random programs, 4 doublings each (16 copies), strict and carried: all legal and exact; turns = k + t p' % tested)
