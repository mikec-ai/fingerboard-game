"""Independent finite checks for referee.md. Run with python3 -B referee.py."""

from collections import Counter
from itertools import product
from math import inf
from random import Random


def turn(pieces, axis, direction):
    """All rays and bounded pieces of material x -> slope*x + intercept."""
    crossed, result = {}, []
    for lo, hi, slope, intercept in pieces:
        hit = (axis - intercept) * slope
        if hit in (lo, hi):
            raise ValueError("prior tip at hinge")
        cuts = [lo, hi]
        if lo < hit < hi:
            crossed[hit] = slope
            cuts.insert(1, hit)
        for left, right in zip(cuts, cuts[1:]):
            on_right = left >= hit
            if (1 if on_right else -1) * slope == direction:
                result.append((left, right, -slope, 2 * axis - intercept))
            else:
                result.append((left, right, slope, intercept))
    assert crossed
    return result, crossed


def phase(radii, gaps, side):
    """Scale a candidate from lane units to physical axes, extending both rays."""
    pieces = [(-inf, inf, 1, 0)]
    apex = 2 + (2 if side > 0 else -1) + 3 * sum(gaps)
    steps = [0] + [3 * (a + b) for a, b in zip(radii, radii[1:])]
    steps.append(6 * radii[-1])
    peaks = [apex + sign * 6 * r for r in radii for sign in (-1, 1)]
    for index, step in enumerate(steps):
        pieces, hits = turn(pieces, apex - side * step, side)
        if index == 0:
            assert hits == {apex: 1}
        elif index == len(radii):
            assert sorted(hits) == sorted(peaks)
        else:
            assert sorted(hits) == [apex - step, apex + step]
        assert all(x % 3 == 1 for x in hits)

    axis = apex - side * steps[-1]
    for gap in gaps:
        peaks = [p + sign * 3 * gap for p in peaks for sign in (-1, 1)]
        axis -= side * 3 * gap
        pieces, hits = turn(pieces, axis, side)
        assert sorted(hits) == sorted(peaks)
        assert all(x % 3 == 1 for x in hits)

    offsets = [2, 8, 20] if side > 0 else [1, 7, 19]
    for offset in offsets:
        pieces, hits = turn(pieces, axis - side * offset, side)
        expected = {
            p - side * offset * slope: slope for p in peaks for slope in (-1, 1)
        }
        assert hits == expected and len(hits) == 2 * len(peaks)
        assert all(x % 3 == (2 if slope == 1 else 0) for x, slope in hits.items())


def geometry():
    rng = Random(63431)
    count = 0
    for k in range(1, 9):
        perturbations = list(product((-100, 100), repeat=k))
        perturbations.extend([rng.choices(range(-100, 101), k=k) for _ in range(10)])
        for changes in perturbations:
            radii = [i * i * 10000 + e for i, e in enumerate(changes, 1)]
            for gaps in [[], [56, 24, 10]]:
                for side in [-1, 1]:
                    phase(radii, gaps, side)
                    count += 1
    # A linearly spaced template can carry the first apex onto the last hinge.
    try:
        pieces = [(-inf, inf, 1, 0)]
        for step in [0, 150, 250, 300]:
            pieces, _ = turn(pieces, -step, 1)
    except ValueError:
        assert step == 300
    else:
        raise AssertionError("linear radii incorrectly accepted")
    print(count, "valid phases and one rejected linear template")


def conditional(set_size, success, weights):
    """Maximize expected surviving ordinary centers one radius at a time."""
    alive = set(range(set_size))
    choices = []
    for i, counts in enumerate(weights):
        scores = {}
        for radius in counts:
            total = 0
            for b in alive & success[i][radius]:
                term = 1
                for j in range(i + 1, len(weights)):
                    term *= sum(w for r, w in weights[j].items() if b in success[j][r])
                total += term
            scores[radius] = total
        chosen = max(scores, key=scores.get)
        choices.append(chosen)
        alive &= success[i][chosen]
    return len(alive), choices


def disproof_attempt():
    # Check conditional expectations against the full weighted Cartesian product.
    # Each weight comes from a difference autocorrelation. No cyclic wrapping.
    n, d = 2500, 100
    weights = [
        Counter(i * i * d + x - y for x in [0, 1] for y in [0, 1])
        for i in [1, 2, 3]
    ]
    rng = Random(6379)
    sets = [{x for x in range(n) if x % p < (p + 1) // 2} for p in range(2, 18)]
    sets.extend([{x for x in range(n) if rng.random() < 0.6} for _ in range(8)])
    failures = 0
    for subset in sets:
        success = [
            {
                r: {b for b in range(n) if b - r in subset and b + r in subset}
                for r in w
            }
            for w in weights
        ]
        actual, _ = conditional(n, success, weights)
        total = mass = 0
        for radii in product(*weights):
            w = 1
            valid = set(range(n))
            for j, r in enumerate(radii):
                w *= weights[j][r]
                valid &= success[j][r]
            total += w * len(valid)
            mass += w
        assert actual * mass >= total
        failures += actual == 0
    assert failures
    print(len(sets), "conditional searches,", failures, "empty with fixed scale")


def mixed():
    """Mixed-color polynomial expectations versus literal tuple enumeration."""
    rng = Random(67531)
    n = 2200
    radii = [
        Counter(100 * i * i + x - y for x in (0, 1) for y in (0, 1))
        for i in [1, 2, 3]
    ]
    trials, nonempty = 0, 0
    for _ in range(10):
        colors = rng.choices([-1, 0, 1], [0.5, 0.25, 0.25], k=n)
        for j in (2, 4, 6):
            # Multiply the count polynomials at each b. A fixed prefix means
            # unit mass on each chosen radius, keeping later weights unchanged.
            def score(prefix):
                total = 0
                for b in range(899, n - 899):
                    poly = [1]
                    for i, law in enumerate(radii):
                        options = {prefix[i]: 1} if i < len(prefix) else law
                        result = [0] * (len(poly) + 2)
                        for r, w in options.items():
                            if b < r or b + r >= n:
                                continue
                            left, right = colors[b - r], colors[b + r]
                            if min(left, right) < 0:
                                continue
                            for t, coefficient in enumerate(poly):
                                result[t + left + right] += w * coefficient
                        poly = result
                    total += poly[j]
                return total

            exact = {}
            mass = weighted_sum = 0
            for rs in product(*radii):
                count = 0
                for b in range(max(rs), n - max(rs)):
                    group = [colors[b + s * r] for r in rs for s in (-1, 1)]
                    count += min(group) >= 0 and sum(group) == j
                weight = 1
                for r, law in zip(rs, radii):
                    weight *= law[r]
                mass += weight
                weighted_sum += count * weight
                exact[rs] = count
            assert score(()) == weighted_sum
            selected = ()
            for law in radii:
                selected = max([selected + (r,) for r in law], key=score)
            assert score(selected) == exact[selected]
            assert exact[selected] * mass >= weighted_sum
            nonempty += exact[selected] > 0
            trials += 1
    assert nonempty
    print(trials, "mixed-color expectations checked,", nonempty, "nonempty")


def numerical():
    # At z=a/4 each positive g(2^j z) is rounded up to 0.001 by fourth powers.
    bounds = []
    for a in range(4, 9):
        total = a * 125
        for j in range(4):
            h = a << j
            total += next(t for t in range(1001) if (t**4 << h) >= (250 * h) ** 4)
        bounds.append(total)
    assert bounds == [1782, 1760, 1753, 1762, 1783]
    assert 16 * 4000 < 2**16 - 2
    print("G grid in thousandths", bounds)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("assertions must be enabled")
    numerical()
    geometry()
    disproof_attempt()
    mixed()
