#!/usr/bin/env python3
"""Cross-check of rk.c (branch and bound, C) against a transparent Python exhaustive search for small N,
using the exact pairwise criterion (Lemma C).  Also compares with stored data files."""
import itertools, subprocess, os, sys
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__))
def hit(b, eps):
    k = len(b)
    lo = max(Fr(b[j] - b[i]) / (j - i + 2 * eps) for i in range(k) for j in range(i + 1, k))
    hi = min(Fr(b[j] - b[i]) / (j - i - 2 * eps) for i in range(k) for j in range(i + 1, k))
    return lo <= hi
def r_brute(k, eps, N):
    bad = [frozenset(t) for t in itertools.combinations(range(1, N + 1), k) if hit(t, eps)]
    best = 0
    def rec(i, S):
        nonlocal best
        if len(S) + (N - i + 1) <= best: return
        if i > N:
            best = max(best, len(S)); return
        T = S | {i}
        if not any(b <= T for b in bad if i in b): rec(i + 1, T)
        rec(i + 1, S)
    rec(1, frozenset())
    return best
def r_c(k, p, q, N, exe):
    out = subprocess.run([exe, str(k), str(p), str(q), str(N)], capture_output=True, text=True).stdout
    fin = [l for l in out.split('\n') if l.startswith('# final:')][0]
    return [int(v) for v in fin.split(':')[1].split()]
def main():
    exe = sys.argv[1]
    ok = True
    for k, p, q, N in ((3, 1, 6, 18), (3, 1, 10, 16), (3, 1, 50, 14), (4, 2, 5, 15), (4, 1, 5, 13), (4, 1, 10, 12), (5, 1, 5, 12)):
        c = r_c(k, p, q, N, exe)
        b = [r_brute(k, Fr(p, q), n) for n in range(1, N + 1)]
        ok &= (b == c)
        print(f"k={k} eps={p}/{q} N<={N}: python brute force {'==' if b == c else '!='} rk.c  {c}")
    # stored data must agree with a fresh run on a prefix
    for k, p, q, N in ((3, 1, 6, 72), (3, 1, 10, 80), (4, 2, 5, 70), (4, 3, 10, 55)):
        fn = os.path.join(HERE, '..', 'data', f'r{k}_{p}_{q}.txt')
        if os.path.exists(fn):
            fin = [l for l in open(fn).read().split('\n') if l.startswith('# final:')]
            if fin:
                stored = [int(v) for v in fin[0].split(':')[1].split()]
                c = r_c(k, p, q, N, exe)
                same = stored[:N] == c
                ok &= same
                print(f"stored data r{k}_{p}_{q}.txt prefix N<={N}: {'matches' if same else 'DIFFERS from'} fresh run; r={c[-1]}")
    sys.exit(0 if ok else 1)
if __name__ == "__main__":
    main()
