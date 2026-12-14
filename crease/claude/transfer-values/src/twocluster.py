#!/usr/bin/env python3
"""Two-cluster recursion for integer sets, compared with exact r_3(eps,N) (data/r3_*.txt).

g(n) = largest subset of {1..n} containing 1 and n that is built recursively as
left block (hull [1,x]) + right block (hull [n-z+1,n]) where every cross triple is NOT a closed
(3,eps)-AP because the within-block gap is small:  q*(G-(x-1)) > 2p*(G+x-1), G=n-z+1-x (and the
same with z).  R2(N)=max_{n<=N} g(n).  R2 <= r_3 always; equality is the discrete shadow of Theorem A.
"""
import sys, os, glob
from functools import lru_cache
def R2table(p, q, N):
    g = [0] * (N + 1)
    g[1] = 1
    if N >= 2:
        g[2] = 2
    best = [0] * (N + 1)
    for n in range(1, N + 1):
        if n >= 3:
            b = 2  # {1,n}
            for x in range(1, n):
                if g[x] == 0: continue
                for z in range(1, n - x):
                    if g[z] == 0: continue
                    G = n - z + 1 - x
                    # triple (1,x,n-z+1): gaps x-1, G ; (x, n-z+1, n): gaps G, z-1
                    if q * (G - (x - 1)) > 2 * p * (G + x - 1) and q * (G - (z - 1)) > 2 * p * (G + z - 1):
                        if g[x] + g[z] > b: b = g[x] + g[z]
            g[n] = b
        best[n] = max(best[n - 1], g[n])
    return best
def main():
    here = os.path.dirname(os.path.abspath(__file__))
    for fn in sorted(glob.glob(os.path.join(here, '..', 'data', 'r3_*.txt'))):
        lines = open(fn).read().split('\n')
        fin = [l for l in lines if l.startswith('# final:')]
        if not fin: continue
        vals = [int(v) for v in fin[0].split(':')[1].split()]
        p, q = map(int, os.path.basename(fn)[3:-4].split('_'))
        N = len(vals)
        R2 = R2table(p, q, N)
        diff = [n for n in range(1, N + 1) if R2[n] != vals[n - 1]]
        assert all(R2[n] <= vals[n - 1] for n in range(1, N + 1))
        print(f"eps={p}/{q}: exact r_3 for N<={N}; r_3(N)={vals[-1]} at N={N}; two-cluster recursion equals exact for "
              f"{N - len(diff)}/{N} values" + (f"; first N with r_3 > R2: {diff[0]} (r_3={vals[diff[0]-1]}, R2={R2[diff[0]]})" if diff else ""))
if __name__ == "__main__":
    main()
