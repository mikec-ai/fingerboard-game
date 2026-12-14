"""Independent finite controls for the referee report. Run with Python 3.10+."""
from collections import Counter
from fractions import Fraction
from itertools import product


def cube(n, d, start=0):
    return list(product(range(start, n), repeat=d))


def relations(points):
    """Ordered equal sums, by literal enumeration of the first three points."""
    domain = set(points)
    for x, y, u in product(points, repeat=3):
        v = tuple(i + j - k for i, j, k in zip(x, y, u))
        if v in domain:
            yield x, y, u, v


def two_scale(n, m, d):
    # Integer encoding without carries for faster coordinate arithmetic.
    base = 4 * (m + n)
    def code(x):
        return sum(digit * base**i for i, digit in enumerate(x))

    def quads(points):
        return [tuple(map(code, row)) for row in relations(points)]

    big, fine, expanded = cube(n, d), cube(m, d), cube(n, d, 1 - m)
    points, shifts = list(map(code, big)), list(map(code, expanded))
    X, Z, Y = map(quads, (big, fine, expanded))
    assert len(X) == ((2 * n**3 + n) // 3)**d
    # Enumerate all fine masks and mixed counts without reading any planner.
    index = {code(x): 1 << i for i, x in enumerate(fine)}
    all_masks = range(2**len(fine))
    mixed = {}
    for z in Z:
        for bits in product(*[[a for a in all_masks if a & index[x]] for x in z]):
            mixed[bits] = mixed.get(bits, 0) + 1
    total = outside = 0
    for mask in range(1, 2**len(points)):
        A = {x for i, x in enumerate(points) if mask >> i & 1}
        masks = {y: sum(index.get(x-y, 0) for x in A) for y in shifts}
        cap = max(mixed.get((a,)*4, 0) for a in masks.values())
        decomp = Counter((x-i, y-j, u-k, v-l)
                         for x, y, u, v in X if {x, y, u, v} <= A
                         for i, j, k, l in Z)
        total += sum(decomp.values())
        outside += sum(v for row, v in decomp.items() if not set(row) <= set(points))
        for x, y, u, v in Y:
            value = mixed.get((masks[x], masks[y], masks[u], masks[v]), 0)
            assert value <= cap and value == decomp.pop((x, y, u, v), 0)
        assert not decomp
    assert outside  # Mutation omitting negative coarse shifts must fail.
    print(f"d={d} n={n} m={m}: {2**len(points)-1} masks, {total} decompositions, "
          f"{outside} lost without enlargement")


def paley(q):
    assert q % 4 == 3 and all(q % p for p in range(2, q))
    C = {x*x % q for x in range(1, q)}
    assert 0 not in {(x+y) % q for x, y in product(C, repeat=2)}
    V = (q*q-2*q+5)*(q-1)//16
    H = q
    D = (2*H**3 + H)//3
    K = (q-1)//2
    # Direct unwrapped pair histograms on one period. Reconstruct the full
    # integer histograms on H periods, testing the shifted triangular formula.
    tri = [min(x+1, 2*H-1-x) for x in range(2*H)]
    F = [0]*(2*H*q)
    cap = 0
    for i in range(q):
        shifted = {(x+i) % q for x in C}
        uv = Counter(x+y for x in C for y in shifted)
        assert not uv[i] and not uv[i+q]
        for s in range(len(F)):
            l, a = divmod(s, q)
            F[s] += uv[a]*tri[l] + uv[a+q]*tri[l-1]
        self_uv = Counter(x+y for x in shifted for y in shifted)
        assert sum((self_uv[a] + self_uv[a+q])**2 for a in range(q)) == V
        energy = D*V - 2*H*sum(self_uv[a]*self_uv[a+q] for a in range(q))
        cap = max(cap, energy)
        if q <= 11:
            B = [x for x in range(q*H) if x % q in shifted]
            assert sum(v*v for v in Counter(x+y for x in B for y in B).values()) == energy
    delta = 1 - Fraction(sum(v*v for v in F), cap*q*q)
    assert Fraction(1, q) <= delta <= Fraction((q+1)**2, q*(q*q-2*q+5)) + Fraction(3, 4*H*H+2)
    assert K**4 == q*V - (q-1)*(q+1)**2//16
    return delta


def obstruction(q):
    # Each reflection pairs one of the chosen blocks with a zero-block.
    k, W = 64*q, 4*q
    S = {0, 1, 3}
    assert all({(s-i) % 7 for i in S} != S for s in range(7))
    assert {(-i) % 7 for i in {0, 1, 6}} == {0, 1, 6}  # failed replacement
    # Test all relative centers modulo seven blocks on a quarter-cell grid,
    # and three spacings. Units here are eighths of a cell.
    count = 0
    def label(a):
        return a if a//W % 7 in S else 0
    for t in range(0, 8*7*W, 2):
        for step in (4, 6, 8):
            forbidden = set()
            for j in range(k):
                radius = j*step + step//2
                a, b = (t-radius)//8, (t+radius)//8
                forbidden.add((label(a)+label(b)) % q)
                if len(forbidden) == q:
                    break
            assert len(forbidden) == q
            count += 1
    return count


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required")
    two_scale(8, 3, 1)
    two_scale(3, 2, 2)
    for prime in (3, 7, 11, 19, 31, 43, 67, 103):
        loss = paley(prime)
        print(f"q={prime:3}: q times loss {float(prime*loss):.6f}, "
              f"{obstruction(prime)} center and spacing cases")
