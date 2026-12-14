"""Finite checks of the tiling and the source examples. Standard library only."""
from collections import Counter
from itertools import combinations, product
from math import comb, isqrt, log2

from referee import turn


def offsets(k):
    return [i + k * i * (i+1) // 2 for i in range(k)]


def sweep(k):
    # Force the two alignment lists and two binary refinements.
    ds = offsets(k)
    assert sorted(x % k for x in ds) == list(range(k))
    A = 1 + ds[-1]
    Q = (12*A // (2*k) + 1) * 2*k  # smallest allowed
    P = 2 * Q
    starts = [x for x in range(5*A+2, Q-ds[-1]+1) if x % k == 1]
    done, checks = set(), 0
    for q in reversed(starts):
        owned = {q+x for x in ds}
        assert len(owned) == k and not done & owned
        done.update(owned)
        if q not in (starts[0], starts[-1]):
            continue
        for side in (-1, 1):
            b = 10**9
            radii = [10**7, 8*10**7]
            displacements = [side, 32*side]
            gaps = [8192, 512]
            axes = [q+P*b-1-2*A+P*sum(gaps)//2]

            def align(pair):
                x, y = pair
                axes.extend([axes[-1]-(x+y)//2, axes[-1]-y])

            align([P*r+A for r in radii])
            for h in gaps:
                axes.append(axes[-1] - P*h//2)
            align([abs(P*d+A) for d in displacements])
            top = axes[-1]
            axes += [top-1-d for d in ds]
            path = [(-float("inf"), float("inf"), 1, 0)]
            observed = {}
            for j, axis in enumerate(axes, k-len(axes)):
                path, hits = turn(path, axis, 1)
                for site, slope in hits.items():
                    col = (site-1) % Q + 1
                    assert 1 <= site <= 2*b*P
                    if col >= q:
                        assert j >= 0 and slope == -1 and site not in observed
                        observed[site] = j
            expected = {
                q+P*(b+r+d+x+y)+ds[i]: i
                for r, d, x, y, i in product(radii, displacements,
                                              (0, gaps[0]), (0, gaps[1]), range(k))
            }
            assert observed == expected and len(expected) == 16*k
            checks += 1
    assert Q-len(done) <= 8*A + 2*k
    return checks


def xor_windows():
    # Each latent coordinate supplies the same two bits even if reached
    # from different starts. Enumerate the full law, including the offset.
    ds = offsets(3)
    assert ds == [0, 4, 11]
    total = Counter()
    for shift in range(3):
        groups = [((i-shift-ds[(i-shift)%3])//3, (i-shift)%3) for i in range(12)]
        names = sorted({j for j, _ in groups})
        law = Counter()
        for sample in product(((0,0,0), (0,1,1), (1,0,1), (1,1,0)), repeat=len(names)):
            block = dict(zip(names, sample))
            law[tuple(block[t][i] for t, i in groups)] += 1
        previous = Counter()
        for word, mass in law.items():
            previous[word[:11]] += mass
        assert len(previous) == 2048 and len(set(previous.values())) == 1
        total.update({word: mass * (4**(10-len(names))) for word, mass in law.items()})
    even = sum(v for w,v in total.items() if not w[0]^w[4]^w[11])
    assert 3*even == 2*sum(total.values())
    for i,j in combinations(range(12), 2):
        pairs = Counter()
        for word, mass in total.items():
            pairs[word[i],word[j]] += mass
        assert len(pairs) == 4 and len(set(pairs.values())) == 1
    print("XOR source: all 2,048 eleven-bit words equiprobable, P(even at 0,4,11) = 2/3")


def finite_coefficients():
    # A grid can fail to model Haar measure. Test the finite field first,
    # then take a Vandermonde determinant that is a nonunit on a dyadic grid.
    def outputs(modulus, times):
        return {tuple(sum(c*x**j for j,c in enumerate(u)) % modulus for x in times)
                for u in product(range(modulus), repeat=len(times))}
    for h in (1, 2, 3):
        for times in combinations(range(7), h):
            assert len(outputs(7, times)) == 7**h
    assert len(outputs(8, (0,2))) == 32
    print("63 full prime grids. Dyadic grid at times 0,2 reaches only 32/64 pairs")


def exact_irrational():
    # floor(2 sqrt(2) x^h) parity, calculated without rounding real numbers.
    # Fixed coefficients in this test are not draws from the stationary law.
    h, k, m = 2, 96, 2048
    ds = offsets(k)
    words = Counter(tuple(isqrt(8*(j*k+x)**(2*h)) & 1 for x in ds)
                    for j in range(m))
    observed = sum(c/m * log2(m/c) for c in words.values())
    assert observed <= log2(m)
    print(f"Exact sqrt(2) test: {len(words)} distinct {k}-tuples of {m} sampled")
    k = 2**20
    diameter = k-1 + k*(k-1)*k//2
    planes = k * (2 * (h+1) * (1+diameter)**h + 2)
    regions = sum(comb(planes, j) for j in range(h+2))
    print("Clean support upper bound in bits, h=2 k=2^20:", (regions-1).bit_length())


if __name__ == "__main__":
    print("Forced nearest-period tile phases:", sum(sweep(k) for k in range(2, 13)))
    xor_windows()
    finite_coefficients()
    exact_irrational()
