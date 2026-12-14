#!/usr/bin/env python3
"""Exhaustive exact check: there is no 'perfect chain' T4 -> T3.
T4 = write set of a 4-turn phase in which every turn doubles:
     {0, +-h1, +-h1+-h2, +-h1+-h2+-h3},  h1 > h2+h3, h2 > h3 > 0   (centre at 0).
After it the wrong sites are  W' = {s1 h1} u {s2 h2 +- h1} u {s3 h3 +- h1 +- h2}  (s_i = +-1).
A lossless next phase needs W' = {c'} u {c'+-g1} u {c'+-g1+-g2}, g1 > g2 > 0.
All 8 sign choices x 7! bijections are solved as exact linear systems over Q."""
from fractions import Fraction as Fr
from itertools import permutations, product
def nullspace(rows, nv):
    M = [r[:] for r in rows]; piv = []; r = 0
    for c in range(nv):
        p = next((i for i in range(r, len(M)) if M[i][c] != 0), None)
        if p is None: continue
        M[r], M[p] = M[p], M[r]; inv = M[r][c]; M[r] = [v/inv for v in M[r]]
        for i in range(len(M)):
            if i != r and M[i][c] != 0:
                f = M[i][c]; M[i] = [a-f*b for a, b in zip(M[i], M[r])]
        piv.append(c); r += 1
    free = [c for c in range(nv) if c not in piv]; basis = []
    for fc in free:
        v = [Fr(0)]*nv; v[fc] = Fr(1)
        for i, pc in enumerate(piv): v[pc] = -M[i][fc]
        basis.append(v)
    return basis
# unknown order: h1,h2,h3,c,g1,g2
tgt = [(0,0,0,1,0,0),(0,0,0,1,1,0),(0,0,0,1,-1,0),(0,0,0,1,1,1),(0,0,0,1,1,-1),(0,0,0,1,-1,1),(0,0,0,1,-1,-1)]
def ok(v):
    h1,h2,h3,c,g1,g2 = v
    return h3 > 0 and h2 > h3 and h1 > h2+h3 and g2 > 0 and g1 > g2
found = 0; multi = 0; systems = 0
for s1, s2, s3 in product((1,-1), repeat=3):
    src = [(s1,0,0)] + [(e, s2, 0) for e in (1,-1)] + [(e1, e2, s3) for e1 in (1,-1) for e2 in (1,-1)]
    for perm in permutations(range(7)):
        rows = [[Fr(src[i][0]-tgt[perm[i]][0]), Fr(src[i][1]), Fr(src[i][2]), Fr(-tgt[perm[i]][3]), Fr(-tgt[perm[i]][4]), Fr(-tgt[perm[i]][5])] for i in range(7)]
        systems += 1
        B = nullspace(rows, 6)
        if len(B) == 0: continue
        if len(B) == 1:
            v = B[0]
            if ok(v) or ok([-a for a in v]): found += 1; print("SOLUTION", (s1,s2,s3), perm, v)
        else: multi += 1; print("dim>=2", (s1,s2,s3), perm)
print(f"systems={systems} solutions={found} higher-dimensional={multi}")
assert found == 0 and multi == 0
print("no perfect chain T4 -> T3 exists")
