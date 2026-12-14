"""Word families. A word is a list of +1 (M) / -1 (V), index 0 = site 1."""
import math
def v_p(x, p):
    e = 0
    while x % p == 0: x //= p; e += 1
    return e, x
def paperfolding(n):                       # chi_{-4}(odd part of x)
    return [1 if v_p(x, 2)[1] % 4 == 1 else -1 for x in range(1, n + 1)]
def legendre(a, p):
    a %= p
    if a == 0: return 0
    return 1 if pow(a, (p - 1) // 2, p) == 1 else -1
def toeplitz_legendre(n, p):               # (p-free part of x / p)
    return [legendre(v_p(x, p)[1], p) for x in range(1, n + 1)]
def toeplitz_pattern(n, p, pat):           # pat[r-1] for r = last nonzero base-p digit
    return [pat[v_p(x, p)[1] % p - 1] for x in range(1, n + 1)]
def chi8(n, which=-8):                     # chi_{-8} or chi_{8} of odd part
    tab = {-8: {1: 1, 3: 1, 5: -1, 7: -1}, 8: {1: 1, 3: -1, 5: -1, 7: 1}}[which]
    return [tab[v_p(x, 2)[1] % 8] for x in range(1, n + 1)]
def thue_morse(n):   return [1 if bin(x - 1).count('1') % 2 == 0 else -1 for x in range(1, n + 1)]
def rudin_shapiro(n):
    return [1 if bin((x - 1) & ((x - 1) >> 1)).count('1') % 2 == 0 else -1 for x in range(1, n + 1)]
def period_doubling(n): return [1 if v_p(x, 2)[0] % 2 == 0 else -1 for x in range(1, n + 1)]
def fibonacci(n):
    a, b = [1], [1, -1]
    while len(b) < n: a, b = b, b + a
    return b[:n]
def sturmian(n, alpha, rho=0.0):
    return [1 if math.floor((x + 1) * alpha + rho) - math.floor(x * alpha + rho) == 1 else -1 for x in range(1, n + 1)]
def lfsr(taps, k, n, seed=1):              # taps: exponents of the feedback polynomial x^k + sum x^t + 1
    s = [(seed >> i) & 1 for i in range(k)]
    out = []
    while len(out) < n:
        out.append(s[0]); nb = 0
        for t in taps: nb ^= s[t]
        s = s[1:] + [nb]
    return [1 if b == 0 else -1 for b in out]
MSEQ = {3: [0, 1], 4: [0, 1], 5: [0, 2], 6: [0, 1], 7: [0, 1], 8: [0, 2, 3, 4], 9: [0, 4], 10: [0, 3], 11: [0, 2], 12: [0, 1, 4, 6]}
def mseq(k, n=None): return lfsr(MSEQ[k], k, n or 2 ** k - 1)
def uniform(n): return [1] * n
def periodic(u, n): return [u[i % len(u)] for i in range(n)]
def berlekamp_massey(w):
    s = [0 if x == 1 else 1 for x in w]; n = len(s)
    C = [1] + [0] * n; B = [1] + [0] * n; L = 0; m = -1
    for N in range(n):
        d = s[N]
        for i in range(1, L + 1): d ^= C[i] & s[N - i]
        if d:
            T = C[:]
            for i in range(n - N + m + 1):
                if B[i]: C[i + N - m] ^= 1
            if 2 * L <= N: L = N + 1 - L; m = N; B = T
    return L
def code(w):                                # exact.c encoding: bit i set = V at site i+1
    return sum(1 << i for i, x in enumerate(w) if x == -1)
