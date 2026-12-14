"""Lead reviewer's independent check of Codex's certified AOD-Cover optima
(crease/signals/height/atoms at signals 4bb1bfb; problem of Decataldo, Bianchini, Santi 2026).

Problem: a matrix with cells 1 (must be covered), 0 (must never be touched), * (empty, free).
One activation picks a nonempty set of rows and a nonempty set of columns and hits every
crossing. Minimise the number of activations covering all 1s and touching no 0.

This script shares no code with Codex's solve.py / verify.py. It reads only the encoded
matrices and Codex's claimed optimum from results.csv (NOT the original authors' files, which
were not downloaded), enumerates every inclusion-maximal legal rectangle by brute force over
row subsets, and solves the resulting set cover exactly as a 0/1 integer programme with
scipy's HiGHS, once for feasibility at the claimed optimum k and once to show k-1 is
infeasible (minimisation with integrality). Usage: python3 aod-check.py <results.csv>
"""
import csv, sys, time
import numpy as np
from scipy.optimize import milp, LinearConstraint, Bounds
from scipy.sparse import csr_matrix

def decode(rows_field, r, c):
    a = np.zeros((r, c), dtype=np.int8)
    for i, tok in enumerate(rows_field.split()):
        v = int(tok)
        for j in range(c):
            a[i, j] = v % 3 - 1          # digit = cell value + 1, least significant first
            v //= 3
    return a                              # -1 empty, 0 forbidden, 1 required

def rectangles(a):
    r, c = a.shape
    zero = [sum(1 << j for j in range(c) if a[i, j] == 0) for i in range(r)]
    one = [sum(1 << j for j in range(c) if a[i, j] == 1) for i in range(r)]
    full = (1 << c) - 1
    # closed column sets: intersections of rows' permitted-column sets
    perm = [full & ~z for z in zero]
    closed = {full}
    for p in perm:
        closed |= {p & q for q in closed}
    rects = set()
    for cols in closed:
        if cols == 0: continue
        rows = tuple(i for i in range(r) if perm[i] & cols == cols)   # every row allowing all cols
        if not rows: continue
        cov = frozenset((i, j) for i in rows for j in range(c) if (cols >> j) & 1 and a[i, j] == 1)
        if cov: rects.add(cov)
    rects = list(rects)
    rects.sort(key=len, reverse=True)
    keep = []
    for s in rects:                       # inclusion-maximal coverage sets only
        if not any(s <= t for t in keep): keep.append(s)
    return keep

def optimum(a):
    pts = [(i, j) for i in range(a.shape[0]) for j in range(a.shape[1]) if a[i, j] == 1]
    if not pts: return 0, 0
    idx = {p: n for n, p in enumerate(pts)}
    R = rectangles(a)
    rr, cc = [], []
    for k, s in enumerate(R):
        for p in s: rr.append(idx[p]); cc.append(k)
    A = csr_matrix((np.ones(len(rr)), (rr, cc)), shape=(len(pts), len(R)))
    if (np.asarray(A.sum(axis=1)).ravel() == 0).any(): return None, len(R)
    res = milp(c=np.ones(len(R)), constraints=LinearConstraint(A, lb=1, ub=np.inf),
               integrality=np.ones(len(R)), bounds=Bounds(0, 1),
               options={'mip_rel_gap': 0.0, 'time_limit': 600})
    if res.status != 0: return ('status %d' % res.status), len(R)
    return int(round(res.fun)), len(R)

t0 = time.time(); ok = bad = 0; worst = []
for row in csv.DictReader(open(sys.argv[1])):
    r, c = int(row['rows']), int(row['cols'])
    a = decode(row['ternary_rows'], r, c)
    assert int((a == 1).sum()) == int(row['must_move']), (row['instance'], 'must_move mismatch')
    t = time.time(); opt, n = optimum(a); dt = time.time() - t
    if opt == int(row['optimum']): ok += 1
    else: bad += 1; print('MISMATCH', row['instance'], 'mine', opt, 'codex', row['optimum'])
    worst.append((dt, row['instance'], n, opt, row['published_status']))
worst.sort(reverse=True)
print(f'{ok} of {ok + bad} instances: lead optimum equals Codex certified optimum; {bad} mismatches; {time.time() - t0:.0f}s')
print('slowest:', [(w[1], f'{w[0]:.1f}s', f'{w[2]} rectangles', w[3], w[4]) for w in worst[:4]])
