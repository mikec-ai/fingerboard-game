"""Is R_L(x,y) (max run transitions of a shuffle) an exact function of an LCS-type quantity?
Exhaustive test over all binary pairs of length L for a few natural candidates.  A candidate f
'determines' R if pairs with equal f always have equal R."""
import itertools, sys, collections
def lcs(a, b):
    n, m = len(a), len(b); D = [[0] * (m + 1) for _ in range(n + 1)]
    for i in range(n):
        for j in range(m):
            D[i + 1][j + 1] = D[i][j] + 1 if a[i] == b[j] else max(D[i][j + 1], D[i + 1][j])
    return D[n][m]
def R(x, y):
    L1, L2 = len(x), len(y); NEG = -10**9
    Fx = [[NEG] * (L2 + 1) for _ in range(L1 + 1)]; Fy = [[NEG] * (L2 + 1) for _ in range(L1 + 1)]
    for i in range(L1 + 1):
        for j in range(L2 + 1):
            if i + j == 1:
                if i: Fx[1][0] = 0
                else: Fy[0][1] = 0
                continue
            if i >= 1 and i + j > 1:
                Fx[i][j] = max(Fx[i-1][j] + (x[i-2] != x[i-1]) if i >= 2 else NEG, Fy[i-1][j] + (y[j-1] != x[i-1]) if j >= 1 else NEG)
            if j >= 1 and i + j > 1:
                Fy[i][j] = max(Fy[i][j-1] + (y[j-2] != y[j-1]) if j >= 2 else NEG, Fx[i][j-1] + (x[i-1] != y[j-1]) if i >= 1 else NEG)
    return max(Fx[L1][L2], Fy[L1][L2])
L = int(sys.argv[1]) if len(sys.argv) > 1 else 7
comp = lambda s: tuple(1 - a for a in s); diff = lambda s: tuple(a ^ b for a, b in zip(s, s[1:]))
cands = {"LCS(x, complement y)": lambda x, y: lcs(x, comp(y)), "LCS(x, y)": lambda x, y: lcs(x, y),
         "LCS(diff x, diff y)": lambda x, y: lcs(diff(x), diff(y)), "LCS(diff x, complement diff y)": lambda x, y: lcs(diff(x), comp(diff(y))),
         "(LCS(x,cy), LCS(x,y))": lambda x, y: (lcs(x, comp(y)), lcs(x, y)),
         "(LCS(x,cy), LCS(dx,dy), LCS(dx,c dy))": lambda x, y: (lcs(x, comp(y)), lcs(diff(x), diff(y)), lcs(diff(x), comp(diff(y))))}
maps = {k: collections.defaultdict(set) for k in cands}; viol = 0; gapmax = 0; sR = 0; sLc = 0; n = 0
for x in itertools.product((0, 1), repeat=L):
    for y in itertools.product((0, 1), repeat=L):
        r = R(x, y); l = lcs(x, comp(y)); n += 1; sR += r; sLc += l
        if r < 2 * l - 1: viol += 1
        gapmax = max(gapmax, r - (2 * l - 1))
        for k, f in cands.items(): maps[k][f(x, y)].add(r)
print(f"L={L}: all {n} pairs.  R >= 2*LCS(x, complement y) - 1 violated {viol} times; max slack {gapmax};  E[R]={sR/n:.4f}, E[2 LCS(x,cy) - 1]={2*sLc/n-1:.4f}")
for k, mp in maps.items():
    amb = sum(1 for v in mp.values() if len(v) > 1)
    print(f"   {k:42s}: {'DETERMINES R' if amb == 0 else f'does not determine R ({amb} of {len(mp)} values ambiguous, spread up to {max(max(v)-min(v) for v in mp.values())})'}")
