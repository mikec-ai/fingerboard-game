"""Exact independent controls for the finite Fourier step, using Python 3.10+.

At an exact fourth root the signed multiplicities are visible without
floating point or the small-angle estimate. All multiplicities are < 4.
"""
from collections import Counter
from fractions import Fraction
from itertools import product
from math import factorial


def exact_row():
    # Two earlier binary letters. Every entry of this row averages two
    # independent grid draws. Take the phase increment per draw to be i.
    words = tuple(product(range(2), repeat=2))
    roots = ((1, 0), (0, 1), (-1, 0), (0, -1))
    coefficients = [(0, 0, 0, 0), (0, 1, 3, 2), (0, 0, 1, 0)]
    distributions = [Counter() for _ in coefficients]
    for draws in product(range(4), repeat=8):
        phases = [sum(draws[j:j+2]) for j in range(0, 8, 2)]
        for counts, coeff in zip(distributions, coefficients):
            u = v = 0
            for b, (x, y) in zip(coeff, words):
                re, im = roots[(b + phases[x] + phases[2+y]) % 4]
                u, v = u + re, v + im
            counts[u*u + v*v] += 1
    for freq, coeff in zip(distributions, coefficients):
        assert freq.total() == 4**8
        for m in (1, 2, 3):
            direct = Fraction(sum(k**m * num for k, num in freq.items()),
                              freq.total() * len(words)**(2*m))
            # Separate oracle. Group path lists by coordinate sums, then
            # square the Gaussian-integer totals for each group.
            groups = {}
            for seq in product(range(4), repeat=m):
                key = tuple(map(sum, zip(*(words[i] for i in seq))))
                u, v = groups.get(key, (0, 0))
                r, s = roots[sum(coeff[i] for i in seq) % 4]
                groups[key] = (u+r, v+s)
            grouped = Fraction(sum(u*u + v*v for u, v in groups.values()), len(words)**(2*m))
            assert direct == grouped <= Fraction(factorial(m)**2, len(words)**m)
            if coeff == coefficients[0] and m == 2:
                # Wiring both symbols to the same shift in each column
                # always gives norm one with these coefficients.
                assert direct == Fraction(9, 64) and 1 > Fraction(factorial(2)**2, 4**2)
                print('Fourth moment, independent shifts:', direct, 'tied shifts: 1, bound: 1/4')
    print('65,536 grid tables, three coefficient patterns, nine moment identities')


def alias():
    # If the step is pi and m=2, charge 2 remains visible as a constant.
    # With 2nd roots the fourth moment exceeds the independent-matching
    # formula at L=4. This is an exact small-angle failure control.
    sums = [sum(w)**4 for w in product((-1, 1), repeat=4)]
    real = Fraction(sum(sums), len(sums)*4**4)
    assert real == Fraction(5, 32) > Fraction(2, 4**2)
    print('Aliased fourth moment:', real, 'exceeds the matching-only bound 1/8')


if __name__ == '__main__':
    exact_row()
    alias()
