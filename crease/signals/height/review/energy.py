"""Exact arithmetic probes for energy.md. No fold planner imports."""

from collections import Counter
from fractions import Fraction as F
from itertools import combinations, product
from random import Random


def convolution(a, b):
    out = Counter()
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += x * y
    return tuple(out[i] for i in range(len(a) + len(b) - 1))


def inner(a, b):
    return sum(x * y for x, y in zip(a, b))


def mixed_check():
    """Discrete analogues of the two Cauchy inequalities."""
    fs = list(product(range(2), repeat=4))
    conv = {(x, y): convolution(x, y) for x, y in product(fs, repeat=2)}
    e = {a: inner(conv[a, a], conv[a, a]) for a in fs}
    for a, b in product(fs, repeat=2):
        square = inner(conv[a, b], conv[a, b])
        assert square == inner(conv[a, a[::-1]], conv[b, b[::-1]])
        assert square**2 <= e[a] * e[b]
    for a, b, c, d in product(fs, repeat=4):
        mixed = inner(conv[a, b], conv[c, d])
        assert mixed**4 <= e[a] * e[b] * e[c] * e[d]
    return len(fs) ** 4


def constants():
    # In units S=1. D/S > .99 so the two absolute densities exceed
    # 1/3 on their narrowed windows, using sqrt(pi)<2 and exp(1)<3.
    eta, s = F(1, 100000), F(1, 20000)
    assert 1 - s**2 > F(99, 100) ** 2 > F(88, 100) ** 2
    assert F(6, 1000) * F(6, 100) / 9 >= 4 * eta
    assert F(1, 1000) == 20 * s
    assert F(3, 2**200) < eta  # sqrt(2)^3 exp(-200) < 3/2^200
    assert F(1, 10) < F(2**16, 1000)
    assert eta / (2 * 20**2) > F(1, 2**40)
    # eta J > 4(ln(20)+a ln(2)), using 20<2^5 and ln(2)<1.
    assert eta * 2**21 > 20
    assert 20000 < 2**15 and 15 * 2**22 < 2**30
    # An absolute bound of size 3 exp(-200), without M(s), can be
    # larger than the minimum useful signal implied by Section 2.
    assert F(3, 3**200) > eta * F(1, 20 * 2**100) ** 4
    # At thickening radius 1/4 two different sums could meet.
    assert 2 * 2 * F(1, 10) < 1 == 2 * 2 * F(1, 4)


def pairs(points, width, scale):
    """Index unordered pairs by twice their exact midpoint."""
    assert 0 < scale <= width and min(points) >= 0 and max(points) < width
    families = [Counter(), Counter()]
    for x, y in combinations(sorted(points), 2):
        twice = y - x
        for i, (lo, hi) in enumerate(((10, 11), (80, 90))):
            if 2 * lo * scale <= 100 * twice <= 2 * hi * scale:
                families[i][x + y] += 1
    best = max(
        families[0] & families[1],
        default=None,
        key=lambda z: min(families[0][z], families[1][z]),
    )
    if best is None:
        return None
    return best, families[0][best], families[1][best]


def sparse_control():
    """No scale, even real-valued, can work for these digit sets."""
    points = [0]
    for i in range(8):
        points += [x + 8**i for x in points]
    sums = {}
    for x, y in combinations(points, 2):
        low, high = sums.get(x + y, (y - x, y - x))
        sums[x + y] = min(low, y - x), max(high, y - x)
    assert all(3 * high <= 4 * low for low, high in sums.values())
    # Simultaneous annuli would force high/low at least 80/11.
    assert not any(11 * high >= 80 * low for low, high in sums.values())
    return len(points), len(sums)


def compressed_dense_case():
    # Exact symbolic family. Let W=1000*2^m with m=16+2^30. Then A
    # is [0,W-1], mu=W/2, S=W/2. Work in units of 2^m. Every integer
    # radius between the scaled endpoints works, including both ends.
    m = 16 + 2**30
    assert m >= 16 + 2**30 * (0 + 1)  # alpha=1, a=0
    w, mu, scale = 1000, 500, 500
    assert 2 * scale == w
    for lo, hi in ((10, 11), (80, 90)):
        left, right = lo * scale // 100, hi * scale // 100
        assert 100 * left == lo * scale and 100 * right == hi * scale
        assert mu - right >= 0 and mu + right <= w - 1
        assert (right - left) * 2**40 >= scale
    return m


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions must be enabled")
    constants()
    print("Mixed convolutions", mixed_check())
    print("Symbolic full interval, W = 1000 * 2^m, m =", compressed_dense_case())
    print("Sparse obstruction, points and occupied sums", sparse_control())
    # At scale 1000 a difference of one between sums already matters.
    assert pairs([800, 900, 1100, 2400], 3000, 1000) is None
    assert pairs([100, 800, 1000, 1700], 1800, 1000) == (1800, 1, 1)
    assert pairs([100, 800, 1000, 1701], 1800, 1000) is None
    width, scale = 2**17, 2**16
    # The explicit width theorem does not apply to this scaled fixture.
    pts = Random(4127).sample(range(width), 2048)
    witness = pairs(pts, width, scale)
    assert witness and min(witness[1:]) >= 2
    print("Scaled exact-sum witness, twice center and two counts", witness)
