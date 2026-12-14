"""E6.  Oscillating versus monotone, with hinges allowed between sites.

(a) Square wave (Telgarsky's n-alternating-point problem).  For n = 2^k the network
        u_0 = |x - (n+1)/2|,  u_i = |u_(i-1) - n/2^(i+1)|  (i = 1..k-1),   out = sgn(u_(k-1) - 1/2)
    has k fold units and one threshold tap, and its output jumps at exactly the sites 1..n with
    alternating directions.  So the PLEAT pattern costs log2(n) + 1 units once a fold may be placed
    between sites and need not write there; in the fold model it costs Theta(log^2 n) only because
    every hinge is a crease.  Theorem P (bound.py) shows the monotone staircase stays expensive.
(b) Mass identity behind the weight-size trade-off: for integer-hinge branches with tap weights a,
    sum over non-centre sites of the jump  =  - sum over centre sites of the jumps received from
    the non-centre taps of the other branches.  Hence with |a| <= A on non-centre taps and all n
    jumps >= 1:  n <= p + p(p-1)A  for p branches."""
import sys, random
import numpy as np
from weighted import phase_taps

def part_a(kmax=14):
    for k in range(1, kmax + 1):
        n = 2 ** k
        X4 = np.arange(-8, 4 * (n + 1) + 9, dtype=np.int64)            # x = X4 / 4
        u = np.abs(X4 - 2 * (n + 1))                                   # 4 * |x - (n+1)/2|
        for i in range(1, k): u = np.abs(u - 4 * n // 2 ** (i + 1))
        out = np.sign(u - 2)                                           # threshold 1/2
        assert not (out == 0)[X4 % 4 != 0].any()
        jumps = {}
        for i in range(1, len(X4) - 1):
            if out[i + 1] != out[i - 1] and out[i] == 0: jumps[X4[i] / 4] = int(out[i + 1] - out[i - 1]) // 2
        q = X4[X4 % 4 != 0]; o = out[X4 % 4 != 0]
        assert len(jumps) == int((o[1:] != o[:-1]).sum())              # no jump hidden between grid points
        assert sorted(jumps) == [float(x) for x in range(1, n + 1)]
        d = [jumps[float(x)] for x in range(1, n + 1)]
        assert all(d[i] == -d[i + 1] for i in range(n - 1))
    print(f'E6a ok: k fold units + 1 tap give the alternating jump pattern on sites 1..2^k, k = 1..{kmax}')

def part_b(trials=2000, seed=3):
    rng = random.Random(seed)
    for _ in range(trials):
        n = rng.randint(5, 40); p = rng.randint(1, 6); J = np.zeros(n); anti_at = np.zeros(n); centres = set()
        for j in range(p):
            c = rng.randint(1, n); R = min(c - 1, n - c); k = rng.randint(0, min(R, 5))
            ds = sorted(rng.sample(range(1, R + 1), k)); centres.add(c)
            J[c - 1] += rng.uniform(-3, 3)
            for row in phase_taps(n, c, ds):
                a = rng.uniform(-3, 3); J += a * row; anti_at += a * row
        cs = np.array(sorted(centres)) - 1; non = np.setdiff1d(np.arange(n), cs)
        assert abs(J[non].sum() + anti_at[cs].sum()) < 1e-9
    print(f'E6b ok: mass identity on {trials} random weighted ensembles')

if __name__ == '__main__':
    part_a(); part_b()
