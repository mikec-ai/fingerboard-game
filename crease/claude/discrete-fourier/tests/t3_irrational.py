# T3: x - y = alpha (z - w), alpha = sqrt2.  Ruzsa-trivial solutions: x=y and z=w.
# (a) Z has no nontrivial solution (delta = 1);   control alpha = 2 has many.
# (b) the right discrete model is the rank-2 lattice Z[sqrt2]; exact extremal sets in boxes.
import itertools
N = 40
c_irr = sum(1 for d in range(-N, N+1) for e in range(-N, N+1) if d != 0 and d*d == 2*e*e)
c_rat = sum(1 for d in range(-N, N+1) for e in range(-N, N+1) if d != 0 and d == 2*e)
print(f"T3a nonzero integer differences d=x-y, e=z-w in [-{N},{N}] with d = sqrt2*e: {c_irr};  control d = 2e: {c_rat}")
assert c_irr == 0 and c_rat > 0
# (b) points a+b*sqrt2, 0<=a,b<n.  x-y = sqrt2 (z-w)  <=>  (da, db) = (2*eb, ea).
def extremal(n):
    pts = [(a, b) for a in range(n) for b in range(n)]
    best = [0, None]
    def ok(A, new):
        D = set()
        for p in A:
            for q in A:
                if p != q: D.add((p[0]-q[0], p[1]-q[1]))
        for (ea, eb) in D:
            if (2*eb, ea) in D: return False
        return True
    def rec(i, A):
        if len(A) + len(pts) - i <= best[0]: return
        if len(A) > best[0]: best[0], best[1] = len(A), list(A)
        for j in range(i, len(pts)):
            B = A + [pts[j]]
            if ok(B, pts[j]): rec(j+1, B)
    rec(0, []); return best
print("T3b largest subset of {a+b*sqrt2: 0<=a,b<n} with no nontrivial solution (exact):")
for n in (2, 3, 4):
    m, A = extremal(n)
    print(f"    n={n}: box size {n*n:2d}, extremal {m}   (the integers a+0*sqrt2 give {n})")
    assert m >= n
