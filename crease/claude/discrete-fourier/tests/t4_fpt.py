# T4: the power-series Sidon set.  x = sum x_j t^j in F_p[[t]], y = x^2, digits interleaved in base K = 2p:
#   Phi(x) = sum_j ( x_j K^-(2j+1) + y_j K^-(2j+2) ).
# Checked exactly on truncations (integers K^(2n) * Phi): all pair sums distinct (Sidon),
# controls: y = c*x (linear) and a product digit set fail.  Fourier: |mu^(K^(2n+1))| >= sin(pi/4p).
import itertools, cmath, math
def trunc_points(p, n, f, depth=None):
    """exact points of E: x a polynomial of degree < n (higher digits 0), y = f(x) computed to `depth` digits.
    depth = 2n gives y = x^2 exactly; depth = n gives the level-n cells (labels) only."""
    depth = depth or 2*n
    K = 2*p; pts = []
    for x in itertools.product(range(p), repeat=n):
        xx = list(x) + [0]*(depth - n)
        y = f(xx, p, depth); v = 0
        for j in range(depth): v = (v*K + xx[j])*K + y[j]
        pts.append(v)
    return pts
def square(x, p, n):  return [sum(x[i]*x[j-i] for i in range(j+1)) % p for j in range(n)]
def linear(x, p, n):  return [(2*x[j]) % p for j in range(n)]
def localsq(x, p, n): return [(x[j]*x[j]) % p for j in range(n)]      # product-type: y_j depends on x_j only
def nontrivial_coincidences(pts):
    seen = {}; bad = 0
    for i in range(len(pts)):
        for j in range(i, len(pts)):
            s = pts[i] + pts[j]
            bad += seen.get(s, 0); seen[s] = seen.get(s, 0) + 1
    return bad
print("T4  truncated power-series sets: number of coincidences a+b = c+d among unordered pairs")
for p, n in ((3, 4), (5, 3), (7, 3)):
    a = nontrivial_coincidences(trunc_points(p, n, square))
    lab = nontrivial_coincidences(trunc_points(p, n, square, depth=n))   # level-n labels: F_p[t]/(t^n) has zero divisors
    b = nontrivial_coincidences(trunc_points(p, n, linear))
    c = nontrivial_coincidences(trunc_points(p, n, localsq))
    print(f"    p={p} n={n} points={p**n:4d}  y=x^2 exact: {a}  (level-{n} labels only: {lab})   control y=2x: {b}   control y_j=x_j^2 (product set): {c}")
    assert a == 0 and b > 0 and c > 0
# Fourier coefficient at xi = K^(2n+1) for the natural measure of the depth-(n+3) truncation
for p in (3, 5):
    K = 2*p; n = 1; depth = n + 3
    pts = trunc_points(p, depth, square); den = K**(4*depth)
    xi = K**(2*n+1)
    val = abs(sum(cmath.exp(-2j*math.pi*((xi*v) % den)/den) for v in pts))/len(pts)
    print(f"    p={p}: |mu^(K^{2*n+1})| = {val:.4f}  >= sin(pi/4p) = {math.sin(math.pi/(4*p)):.4f};  dimension log p/(2 log 2p) = {math.log(p)/(2*math.log(2*p)):.4f}")
    assert val >= math.sin(math.pi/(4*p))
