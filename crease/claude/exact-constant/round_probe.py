#!/usr/bin/env python3
"""Probe (not a proof): block-halving round with ray-edge roll and F+H absorption.
Recentred simulator; prints wrong-site pattern after each phase."""
import sys
def run_phase(n, W, c, offsets, pick):
    R = min(c-1, n-c); assert sum(offsets) <= R, ("room", sum(offsets), R)
    x = [abs(i-c) for i in range(n+2)]
    W = set(W); W.discard(c); bent = {c}
    for t, h in enumerate(offsets):
        up = [i for i in range(1, n+1) if x[i] == h and x[i-1] != x[i+1] and x[i-1] < h]
        dn = [i for i in range(1, n+1) if x[i] == h and x[i-1] != x[i+1] and x[i-1] > h]
        assert up or dn; assert not (set(up+dn) & bent); bent |= set(up+dn)
        s = pick(t, up, dn)                 # True: 'up' sites get M, 'dn' sites wrong
        for i in up: (W.discard if s else W.add)(i)
        for i in dn: (W.add if s else W.discard)(i)
        x = [abs(v-h) for v in x]
    return W
e = int(sys.argv[1]) if len(sys.argv) > 1 else 2
J = int(sys.argv[2]) if len(sys.argv) > 2 else 3
P = 2**e+1
half = P*2**J; margin = 3*P
n = 2*half-1+2*margin; c = margin+half
W = set(range(1, n+1))
show = lambda W: ''.join('#' if i in W else '.' for i in range(1, n+1))
# phase 1: lines spacing P, roll P-1; survivors = left of each even line
offs = [P*2**j for j in range(J-1, -1, -1)] + [1]*(P-1)
W = run_phase(n, W, c, offs, lambda t, up, dn: True)
print(len(W)); print(show(W))
s = P-1; beta = c           # block = [beta-s, beta-1] F, H at beta, period 2P
k = 1
while s >= 2:
    c2 = beta + s//2
    L = 2*P; r = s//2
    offs = [L*2**j for j in range(J-2, -1, -1)] + [1]*r + [L-r-1] + [1]*(r-1)
    def pick(t, up, dn, c2=c2):
        # survivors should lie right of their block centre
        f=lambda i: 1 if 0 < ((i-c2) % (2*P)) < P else -1
        vote = sum(f(i) for i in dn) - sum(f(i) for i in up)
        return vote >= 0
    W = run_phase(n, W, c2, offs, pick)
    print(len(W)); print(show(W))
    beta = c2; s //= 2
