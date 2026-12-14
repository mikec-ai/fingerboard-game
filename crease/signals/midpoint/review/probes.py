"""Independent integer controls for scale selection. Python 3.11+, no imports from the proof."""

from collections import Counter, defaultdict
from fractions import Fraction
from itertools import combinations, product


def energy(points):
    return sum(
        x * x for x in Counter(a + b for a, b in product(points, repeat=2)).values()
    )


def probe_energy():
    """Check lower bounds and find the first failure of scale monotonicity."""
    total = increases = 0
    first = None
    for width in range(1, 10):
        for mask in range(1, 1 << width):
            a = [i for i in range(width) if mask >> i & 1]
            previous = None
            for n in range(1, width + 1):
                d = energy(range(n))
                assert n**3 <= 2 * d <= 2 * n**3
                best = max(
                    energy([x for x in a if j <= x < j + n])
                    for j in range(width - n + 1)
                )
                score = Fraction(best, d)
                assert score <= 1
                if previous is not None and previous < score:
                    first = first or (a, n - 1, previous, n, score)
                    increases += 1
                previous = score
                total += 1
            assert 2 * previous >= Fraction(len(a), width) ** 4
    assert first == ([0, 2], 2, Fraction(1, 6), 3, Fraction(6, 19))
    print("Widths tested, increases, first", total, increases, first)


def bands(points, n):
    """Count by doubled midpoint. The radius is half the positive difference."""
    records = defaultdict(lambda: [0, 0])
    for i, j in combinations(sorted(set(points)), 2):
        dx = 100 * (j - i)
        if 10 * n <= dx <= 11 * n:
            records[i + j][0] += 1
        if 80 * n <= dx <= 90 * n:
            records[i + j][1] += 1
    return {v: tuple(pair) for v, pair in records.items()}


def check_witnesses():
    partial = bands([0, 1, 8], 10)
    assert partial == {1: (1, 0), 8: (0, 1)}
    complete = bands([0, 4, 5, 9], 10)
    assert complete == {9: (1, 1)}  # No integer midpoint at this scale.
    assert all(far == 0 for _, far in bands(range(80), 100).values())
    many = [81 + s * t for s in (-1, 1) for t in (10, 11, 80, 81)]
    assert bands(many, 200)[162] == (2, 2)
    for x in many:
        altered = [y for y in many if y != x]
        assert all(min(pair) < 2 for pair in bands(altered, 200).values())
    # Rounding each band to the nearest integer independently can create a hit.
    assert not bands([0, 4, 5, 9], 11).get(9, (0, 0))[0]
    print(
        "Disjoint sums, half-integer witness, two per band",
        partial,
        complete,
        sorted(many),
    )


def check_positions():
    """Reconstruct the sixteen requested sites from material offsets alone."""
    v = 2 * 8580
    chosen = set()
    for offset, x, y in [(1050, 5, 40), (8500, 10, 80)]:
        u = v - 2 * offset
        left = {u // 2 + i for i in (-x, x, -y, y)}
        assert {u - i for i in left} == left
        assert {i + (v - u) for i in left} == {v - i for i in left}
        extent = 3 * (max(left) - min(left)) + 1
        assert 8 * extent <= 3 * (v - u) and 4 * x <= y
        assert 8 <= 6 * x
        chosen |= left | {v - i for i in left}
        # Destroy one end while keeping the putative child center.
        left.remove(max(left))
        assert {i + (v - u) for i in left} != {v - i for i in left}
    sites = [3 + 6 * i for i in sorted(chosen)]
    assert len(sites) == 16
    assert min(sites) == 3 and max(sites) == 102963
    assert {v - i for i in chosen} == chosen
    assert 3 * (max(chosen) - min(chosen)) + 1 == 51481
    print("Lane positions in material units", sites)


def symbolic():
    # Check exact constants without materializing 2^(2^29).
    block = 2**24
    assert 1 + Fraction(block, 10**6) > 16
    assert 24 * block + 24 <= 2**29
    assert 8 * Fraction(1, block) * (1 + Fraction(1, block)) ** 2 < Fraction(1, 10**6)
    # A positive region on [0,n) has cardinal >= 5 n^3 / 10^6.
    assert 79 * 2 * 39 * 10**6 > 5 * 1000**3
    checked = 0
    for n in [block - 1, block, block + 1, 2 * block - 1, 2**64 - 1]:
        m = n // block
        if n < block:
            assert not m  # The local step needs a positive fine width.
            continue
        for a, b in [(460, 540), (51, 54), (405, 445)]:
            assert 1000 * (b * n // 1000 - a * n // 1000) >= (b - a - 1) * n
        # Extreme corners of every parameter range, with either possible
        # extreme difference of a pair of fine coordinates for each arm.
        ends = [
            (a * n // 1000, b * n // 1000 - 1)
            for a, b in [(460, 540), (51, 54), (405, 445)]
        ]
        for z, t, u in product(*ends):
            assert 0 <= z - u < z - t < z + t < z + u < n
            for delta in (1 - m, m - 1):
                assert 10 * n <= 100 * (2 * t + delta) <= 11 * n
                assert 80 * n <= 100 * (2 * u + delta) <= 90 * n
                checked += 1
    print("Boundary and fine-shift corners", checked)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run with assertions enabled")
    probe_energy()
    check_witnesses()
    check_positions()
    symbolic()
