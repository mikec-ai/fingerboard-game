"""Reference implementations and cross-checks (slow, transparent).
 1. slot_dp: the paper's DP over (i, j, r) written directly on time slots.
 2. brute: enumerate every interleaving and simulate the machine slot by slot.
 3. fast: interleaving-cost DP used by the C code (sum of d-costs).
 4. binary identity T(z) = 4L - 1 + [z1 = 1] - rho_z.
"""
import itertools, random, sys
from functools import lru_cache

def simulate_word(z, q):
    """Slots needed to synthesise z alone under 0,1,..,q-1,0,... (slot t emits (t-1) mod q)."""
    t = 0
    for s in z:
        t += 1
        while (t - 1) % q != s:
            t += 1
    return t

def interleavings(x, y):
    L1, L2 = len(x), len(y)
    for pos in itertools.combinations(range(L1 + L2), L1):
        z = [None] * (L1 + L2); ps = set(pos); i = j = 0
        for k in range(L1 + L2):
            if k in ps: z[k] = x[i]; i += 1
            else: z[k] = y[j]; j += 1
        yield z

def brute(x, y, q):
    return min(simulate_word(z, q) for z in interleavings(x, y))

def slot_dp(x, y, q):
    L1, L2 = len(x), len(y)
    sys.setrecursionlimit(100000)
    @lru_cache(maxsize=None)
    def DP(i, j, r):
        if i == L1 and j == L2: return 0
        r2 = (r + 1) % q
        cx = i < L1 and x[i] == r; cy = j < L2 and y[j] == r
        if cx and cy: return 1 + min(DP(i + 1, j, r2), DP(i, j + 1, r2))
        if cx: return 1 + DP(i + 1, j, r2)
        if cy: return 1 + DP(i, j + 1, r2)
        return 1 + DP(i, j, r2)
    return DP(0, 0, 0)

def d(a, b, q): return (b - a - 1) % q + 1

def fast(x, y, q, v=None):
    if v is None: v = q - 1
    L1, L2 = len(x), len(y); INF = 10**9
    X = [v] + list(x); Y = [v] + list(y)
    Fx = [[INF] * (L2 + 1) for _ in range(L1 + 1)]; Fy = [[INF] * (L2 + 1) for _ in range(L1 + 1)]
    Fx[0][0] = Fy[0][0] = 0
    for i in range(L1 + 1):
        for j in range(L2 + 1):
            if i == 0 and j == 0: continue
            if i >= 1:
                Fx[i][j] = min(Fx[i-1][j] + d(X[i-1], X[i], q), Fy[i-1][j] + d(Y[j], X[i], q))
            if j >= 1:
                Fy[i][j] = min(Fy[i][j-1] + d(Y[j-1], Y[j], q), Fx[i][j-1] + d(X[i], Y[j], q))
    return min(Fx[L1][L2], Fy[L1][L2])

def rho(z): return sum(1 for a, b in zip(z, z[1:]) if a != b)

def maxrho(x, y): return max(rho(z) for z in interleavings(x, y))

def main():
    ok = 0
    # exhaustive binary L<=5; ternary L<=3; random q=3,4 L<=6
    for L in range(1, 6):
        for x in itertools.product(range(2), repeat=L):
            for y in itertools.product(range(2), repeat=L):
                b = brute(x, y, 2); assert b == slot_dp(x, y, 2) == fast(x, y, 2), (x, y)
                ident = min(4 * L - 1 + (z[0] == 1) - rho(z) for z in interleavings(x, y))
                assert ident == b
                R = maxrho(x, y)
                assert 4 * L - 1 - R <= b <= 4 * L - R
                # R from the cost DP: with virtual start symbol v,
                # cost_v(z) = 4L - 1 - rho_z + [z1 == v]; minimising over z and both v gives 4L - 1 - R.
                assert R == 4 * L - 1 - min(fast(x, y, 2, 0), fast(x, y, 2, 1))
                ok += 1
    for L in range(1, 4):
        for x in itertools.product(range(3), repeat=L):
            for y in itertools.product(range(3), repeat=L):
                assert brute(x, y, 3) == slot_dp(x, y, 3) == fast(x, y, 3); ok += 1
    rnd = random.Random(1)
    for q in (3, 4, 5):
        for _ in range(300):
            L = rnd.randint(1, 6)
            x = tuple(rnd.randrange(q) for _ in range(L)); y = tuple(rnd.randrange(q) for _ in range(L))
            assert brute(x, y, q) == slot_dp(x, y, q) == fast(x, y, q); ok += 1
    for q in (2, 3, 4):
        for _ in range(200):
            L = rnd.randint(20, 60)
            x = tuple(rnd.randrange(q) for _ in range(L)); y = tuple(rnd.randrange(q) for _ in range(L))
            assert slot_dp(x, y, q) == fast(x, y, q); ok += 1
    # paper Example 1: x=(1,3,2,2), y=(0,1,3,0), q=4: schedule A has length 11
    print("Example 1 T* =", fast((1, 3, 2, 2), (0, 1, 3, 0), 4), "(paper exhibits a schedule of length 11)")
    print("ref.py: all", ok, "cross-checks passed (brute force = slot DP = interleaving DP = binary identity)")

if __name__ == "__main__":
    main()
