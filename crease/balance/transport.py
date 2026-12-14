"""Study 022. Independent finite checks of mixed-radix transport.

Run python3 -B crease/balance/transport.py. Geometry and transport costs use
rational arithmetic. Fourier comparisons use floating point and midpoint sums.
"""
from cmath import exp
from fractions import Fraction as F
from itertools import product
from math import floor, pi, sqrt, tau

SAMPLES = 128
TOL = 2e-11


def partitions(schedule):
    """List physical labels in address order. Each shift is slope*i + offset."""
    grid, labels = 1, [0]
    yield grid, labels
    for base, digits, slope, offset in schedule:
        grid *= base
        labels = [a*base + (d + slope*i + offset) % base
                  for i, a in enumerate(labels) for d in digits]
        assert len(set(labels)) == len(labels) and all(0 <= a < grid for a in labels)
        yield grid, labels


def walk(y, schedule):
    """Decode a uniform input by successive remainders, without the level table."""
    assert 0 <= y < 1
    left, width, index = F(0), F(1), 0
    yield left
    for base, digits, slope, offset in schedule:
        k, y = divmod(y*len(digits), 1)
        width /= base
        left += width * ((digits[k] + slope*index + offset) % base)
        index = index*len(digits) + k
        yield left


def costs(grid, labels, atoms):
    """Cost of independent within-cell coupling and sorted quantile coupling."""
    n, r = len(labels), len(atoms) // len(labels)
    independent = optimal = F(0)
    for j, point in enumerate(atoms):
        v = point*grid - labels[j//r]
        assert 0 <= v <= 1
        independent += (v*v + (1-v)**2)/2

    # For each sorted atom integrate its distance to the corresponding
    # quantile interval of the uniform cell law. Primitive of |x| is x|x|/2.
    ordered = sorted(labels)
    for j, point in enumerate(sorted(atoms)):
        left = ordered[j//r] + F(j % r, r) - point*grid
        right = left + F(1, r)
        optimal += (right*abs(right) - left*abs(left))/2
    independent /= len(atoms)*grid
    optimal /= n*grid
    assert optimal <= independent <= F(1, 2*grid)
    return optimal, independent


def fourier(grid, labels, atoms, distance):
    """Compare the exact cell formula to numerical quadrature and an atomic tail."""
    n = len(labels)
    # Integrate by sweeping the *source* unit interval and rescaling each
    # address block affinely onto its physical cell.
    samples = [(labels[i] + (j+0.5)/SAMPLES)/grid
               for i in range(n) for j in range(SAMPLES)]
    ratios = []
    for x in (0, -0.125, 0.125, -sqrt(2), sqrt(2), grid/5, -grid, grid):
        z = -1j*tau*x/grid
        kernel = (exp(z)-1)/z if x else 1
        endpoints = sum(exp(z*a) for a in labels)/n
        coeff = kernel * endpoints
        if x == grid:
            assert abs(endpoints - 1) < TOL and abs(coeff) < TOL
        quad = sum(exp(-1j*tau*x*u) for u in samples)/len(samples)
        # The unit-cell integrand has second derivative bounded by |z|^2.
        assert abs(quad-coeff) <= abs(z)**2/(24*SAMPLES**2) + TOL
        actual = sum(exp(-1j*tau*x*u) for u in atoms)/len(atoms)
        error = abs(actual-coeff)
        assert error <= tau*abs(x)*distance + TOL
        if x:
            ratios.append(error/(pi*abs(x)/grid))
        else:
            assert actual == coeff == 1
    return max(ratios)


def trial(name, schedule, right):
    levels = list(partitions(schedule))
    grid, last = levels[-1]
    n = len(last)
    # At all subsequent levels choose a singleton binary mask. Repeating
    # digit zero or one forever gives exactly the selected endpoint.
    atoms = [F(a + right(i), grid) for i, a in enumerate(last)]
    for j in range(n):
        for offset in (0, F(1, 1000), F(1, 2), F(999, 1000)):
            y = (F(j) + offset)/n
            for (p, labels), left in zip(levels, walk(y, schedule), strict=True):
                assert left == F(labels[floor(y*len(labels))], p)
                assert left <= atoms[j] <= left + F(1, p)
    strict, worst = 0, 0
    for p, labels in levels:
        best, simple = costs(p, labels, atoms)
        strict += best < simple
        worst = max(worst, fourier(p, labels, atoms, best))
    print(f'{name}: {len(levels)} levels, {4*n} addresses, {strict} strict cost gains, '
          f'peak error / (π|x|/P) = {worst:.6f}')
    return atoms


def interval_checks():
    # Four units per grid cell. Closed cells can share an endpoint.
    # Complete the full four-cell grid with singleton tails, placing each
    # of the four atoms at either end. Test all 16 endpoint choices.
    peak = [0]*5
    for ends in product((0, 1), repeat=4):
        atoms = [4*i + 4*side for i, side in enumerate(ends)]
        for center in range(17):
            for radius in range(5):
                hits = sum(abs(a-center) <= radius for a in atoms)
                bound = sum(4*i <= center+radius and 4*i+4 >= center-radius
                            for i in range(4))
                assert hits <= bound <= (2 if radius == 0 else 3 if radius < 4 else 4)
                peak[radius] = max(peak[radius], hits)
    assert peak == [2, 2, 3, 3, 4]
    print('Closed balls: maximum masses in quarters at radii 0, ¼, ½, ¾, 1 cell', peak)

    # A nonconstant triple of shifted labels can complete to a three-term
    # arithmetic progression in closed cells iff its defect is at most 2.
    for base in (4, 6):
        gaps = []
        for shift in range(base):
            pair = (shift, (shift + base//2) % base)
            gaps.extend(abs(a-2*b+c) - 2 for a, b, c in product(pair, repeat=3)
                        if not (a == b == c))
        assert min(gaps) == base//2 - 2
        print(f'Base {base}: {len(gaps)} nonconstant triples, minimum margin {min(gaps)}')


def false_coupling():
    # Full binary tree. Reversing all indices at odd levels preserves
    # every marginal (including the entire Fourier transform).
    for depth in range(1, 13):
        n = 2**depth
        perm = list(range(n))
        if depth % 2:
            perm.reverse()
        assert sorted(perm) == list(range(n))
        # For y=1/3 the odd cells contain 2/3, the even cells 1/3.
        label = perm[n//3]
        target = F(2 if depth % 2 else 1, 3)
        assert F(label, n) < target < F(label+1, n)
        if depth >= 2:
            assert label//2 != previous
        previous = label
    print('Reversed coupling: 12 identical marginals, all 11 tested transitions fail nesting')


if __name__ == '__main__':
    if not __debug__:
        raise SystemExit('Assertions required. Run without -O.')
    trial('mixed', [(5, (4, 1, 0), 0, 2), (3, (1,), 1, 2), (4, (0, 2), 3, 1),
                    (6, (3, 0, 5, 1), 5, 2), (3, (1, 2), 2, 1)], lambda i: i % 2)
    trial('base four', [(4, (0, 2), 3, 2)]*5, lambda i: 0)
    atom = trial('right edge', [(2, (1,), 0, 0)]*6, lambda i: 1)
    assert atom == [1]  # all half-open physical cells would exclude this limit
    shared = trial('shared edge', [(2, (0, 1), 0, 0)] + [(2, (0,), 1, 1)]*5,
                   lambda i: 1-i)
    assert shared == [F(1, 2), F(1, 2)]  # two positive-mass addresses coincide
    false_coupling()
    interval_checks()
