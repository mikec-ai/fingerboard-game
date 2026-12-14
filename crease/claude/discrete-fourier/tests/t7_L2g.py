# T7: finite model of the L^{2g} theorem.  On Z_m, for A subset Z_m and a_1..a_g units,
#   #{(x,y) in A^g x A^g : sum a_j (x_j - y_j) = 0}  =  (1/m) sum_k prod_j |1_A^(a_j k)|^2      (exact identity)
# and the solutions with x_j = y_j for some fixed j number at most |A| * #{solutions in the other g-1 pairs}.
# Consequence checked: if |A|^g > C m there are solutions with x_j != y_j for all j; B_g-type sets of size ~ m^(1/g) have none.
import numpy as np, itertools
rng = np.random.default_rng(7)
def count(A, m, a):
    ind = np.zeros(m); ind[list(A)] = 1; F = np.abs(np.fft.fft(ind))**2
    k = np.arange(m); tot = np.ones(m)
    for aj in a: tot *= F[(aj*k) % m]
    return int(round(tot.sum()/m))
def brute(A, m, a, distinct_pairs=False):
    c = 0; g = len(a)
    for x in itertools.product(A, repeat=g):
        for y in itertools.product(A, repeat=g):
            if sum(aj*(xj-yj) for aj, xj, yj in zip(a, x, y)) % m == 0:
                if not distinct_pairs or all(xj != yj for xj, yj in zip(x, y)): c += 1
    return c
print("T7  Fourier count vs brute force, and solutions with x_j != y_j for all j")
for (m, a, size) in ((101, (1, 1), 12), (101, (1, 2), 12), (211, (1, 1, 1), 8), (211, (1, 2, 5), 8)):
    A = sorted(rng.choice(m, size=size, replace=False).tolist())
    f, b, d = count(A, m, a), brute(A, m, a), brute(A, m, a, True)
    print(f"    m={m} a={a} |A|={size}: Fourier count {f} = brute {b};  with all x_j != y_j: {d};  |A|^g = {size**len(a)}")
    assert f == b
# control: a Sidon set mod 101 (greedy) has only the trivial solutions for a=(1,1)
m = 101; S = []
for x in range(m):
    T = S + [x]
    if len({(u+v) % m for u in T for v in T if u <= v}) == len(T)*(len(T)+1)//2: S = T
tot = brute(S, m, (1, 1)); triv = 2*len(S)**2 - len(S)
print(f"    control: greedy Sidon set mod {m}, |S|={len(S)}: solutions {tot} = trivial 2|S|^2-|S| = {triv}")
assert tot == triv
