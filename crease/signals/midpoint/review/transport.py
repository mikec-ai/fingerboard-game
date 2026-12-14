"""Integer checks for Transport.md. No numerical Fourier transform is used."""

from collections import Counter
from itertools import product
from random import Random


# Labels x,y,u,v,a,b,c,r,s,p respectively.
TARGET = (0, 1, 2, 3)
ROWS = [(0, 4, 7, 5), (1, 5, 8, 6), (2, 4, 9, 6), (3, 9, 7, 8)]


def identity(z, a, b, c, t, w):
    x, y, u, v = z - t, z + t, z - w, z + w
    r, s, p = x + a - b, y + b - c, u + a - c
    return x, y, u, v, a, b, c, r, s, p


def probe_multiplicity():
    # One-dimensional multiplicities tensorize. All coordinates
    # are allowed to vary independently on the product cube.
    cases = rank = 0
    for n in [23, 24, 27, 30]:
        interval = range(3 * n // 8, 5 * n // 8)
        for t, w in product([-1, 0, 1], repeat=2):
            rows = [Counter() for _ in ROWS]
            for z, a, b, c in product(interval, repeat=4):
                xs = identity(z, a, b, c, t, w)
                assert all(0 <= j < n for j in xs)
                for counts, ids in zip(rows, ROWS):
                    i, j, k, idx4 = vals = tuple(xs[idx] for idx in ids)
                    assert i + j == k + idx4
                    counts[vals] += 1
                cases += 1
            for counts in rows:
                assert max(counts.values()) <= len(interval)
                rank += 1
    print("Auxiliary maps, multiplicity checks", cases, rank)


def norm(z):
    return z[0] ** 2 + z[1] ** 2


def mul(z, w):
    a, b = z
    c, d = w
    return a * c - b * d, a * d + b * c


def deficit(values, ids):
    # Four times the scalar e in the proof. All arithmetic is integral.
    x, y, u, v = (values[j] for j in ids)
    p = mul(x, y)
    q = mul(u, v)
    return sum(norm(z) ** 2 for z in (x, y, u, v)) - 4 * (p[0] * q[0] + p[1] * q[1])


def probe_phases():
    rng = Random(1729)
    small = regular = zeros = 0
    for j in range(12000):
        if j % 3 == 0:
            raw = [(rng.randint(80, 99), rng.randint(-10, 10)) for _ in range(10)]
        elif j % 3 == 1:
            raw = [(rng.randint(-2, 2), rng.randint(-2, 2)) for _ in range(10)]
        else:
            raw = [(rng.randint(-50, 50), rng.randint(-50, 50)) for _ in range(10)]
        norms = [norm(v) for v in raw]
        target = deficit(raw, TARGET)
        costs = [deficit(raw, row) for row in ROWS]
        assert min(costs) >= 0 and target >= 0
        assert target <= 64 * sum(costs)
        assert (max(norms) - min(norms)) ** 2 <= 8 * sum(costs)
        if 2 * min(norms) <= max(norms):
            small += 1
            zeros += min(norms) == 0
            assert target <= 256 * sum(costs)
        else:
            regular += 1
            assert target <= 48 * sum(costs)
    assert small and regular and zeros
    # Changing the fourth product to a trivial equality loses the bound.
    bad = [(1, 0)] * 10
    bad[3] = (-1, 0)
    assert all(deficit(bad, row) == 0 for row in ROWS[:3])
    assert deficit(bad, (3, 9, 3, 9)) == 0 < deficit(bad, TARGET)
    print(
        "Small and comparable magnitude cases, including zeros", small, regular, zeros
    )


def probe_masks():
    # Use all subsets of a four-point square as masks. The ten labels can
    # carry unrelated masks. Compare mixed counts to literal equality tests.
    points = list(product(range(2), repeat=2))
    masks = [
        tuple(x for i, x in enumerate(points) if (bits >> i) & 1) for bits in range(16)
    ]
    hist = {}
    for x, y in product(range(16), repeat=2):
        hist[x, y] = Counter(
            (p + r, q + s) for (p, q), (r, s) in product(masks[x], masks[y])
        )

    def mixed(i, j, k, idx4):
        return sum(a * hist[k, idx4][b] for b, a in hist[i, j].items())

    for i, j, k, idx4 in product(range(16), repeat=4):
        direct = sum(
            p + r == u + x and q + s == v + y
            for (p, q), (r, s), (u, v), (x, y) in product(
                masks[i], masks[j], masks[k], masks[idx4]
            )
        )
        assert direct == mixed(i, j, k, idx4)

    rng = Random(1729)
    for _ in range(10000):
        labels = [rng.randrange(16) for _ in range(10)]
        cap = max(mixed(i, i, i, i) for i in labels)
        costs = [cap - mixed(*(labels[j] for j in row)) for row in [TARGET] + ROWS]
        assert min(costs) >= 0
        assert costs[0] <= 256 * sum(costs[1:])
    print("Two-dimensional mask rows and ten-mask tests", 16**4, 10000)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    probe_multiplicity()
    probe_phases()
    probe_masks()
