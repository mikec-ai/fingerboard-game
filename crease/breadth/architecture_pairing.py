"""Independent controls for the balanced-target support bound. Python 3.10+.

Check random pairing plus fair orientations against direct hypergeometric
counts. Integer comparisons suffice even for the exponential tail bound.
No synthesis planner or code construction enters either count.
"""
from collections import Counter
from fractions import Fraction
from functools import cache
from itertools import combinations
from math import comb, factorial


@cache
def pair_counts(ones, zeros):
    """Counts of labelled perfect matchings by number of mixed pairs."""
    if ones == 0:
        if zeros == 0:
            return {0: 1}
        return {0: (zeros - 1) * pair_counts(0, zeros - 2)[0]}
    # Pick one fixed position in the support. Pair it with a remaining
    # position either inside or outside the support. Recurse on the rest.
    total = Counter()
    if ones > 1:
        for mixed, count in pair_counts(ones - 2, zeros).items():
            total[mixed] += (ones - 1) * count
    if zeros:
        for mixed, count in pair_counts(ones - 1, zeros - 1).items():
            total[mixed + 1] += zeros * count
    return total


def orientation_counts(n, weight):
    """Histogram over perfect matchings and every orientation."""
    pairs = pair_counts(weight, n - weight)
    counts = Counter()
    for mixed, matchings in pairs.items():
        assert mixed <= min(weight, n - weight)
        for positive in range(mixed + 1):
            counts[2 * positive - mixed] += (
                matchings * comb(mixed, positive) * 2**(n // 2 - mixed))
    assert counts.total() == factorial(n) // factorial(n // 2)
    return counts


def intersection_counts(n, weight):
    """One entry for each possible overlap of target and fixed output."""
    return Counter({
        2 * overlap - weight: comb(weight, overlap) * comb(n - weight, n // 2 - overlap)
        for overlap in range(max(0, weight - n // 2), min(weight, n // 2) + 1)
    })


def enumerate_words(n, weight):
    """Actual Hamming distances on the smallest shells."""
    output = 2**weight - 1
    return Counter(
        n // 2 - (sum(1 << i for i in positions) ^ output).bit_count()
        for positions in combinations(range(n), n // 2)
    )


def balanced_shells():
    # Bound exp(1) from above by summing through degree 12 and replacing
    # the tail with a geometric series of ratio 1/13.
    exp_upper = sum(Fraction(1, factorial(i)) for i in range(13)) + Fraction(1, 12 * factorial(12))
    histograms = enumerated = tails = 0
    for n in range(2, 49, 2):
        for weight in range(n + 1):
            direct = intersection_counts(n, weight)
            paired = orientation_counts(n, weight)
            assert direct.total() == comb(n, n // 2)
            assert paired == Counter({g: count * factorial(n // 2) for g, count in direct.items()})
            histograms += 1
            if n <= 14:
                assert enumerate_words(n, weight) == direct
                enumerated += 1
            for gain in range(1, max(direct) + 1):
                hits = sum(count for g, count in direct.items() if g >= gain)
                # P <= exp(-gain^2/(2 weight)). Raise both sides to 2 weight.
                assert (hits**(2 * weight) * exp_upper.numerator**(gain**2)
                        <= direct.total()**(2 * weight) * exp_upper.denominator**(gain**2))
                tails += 1
    print(f'{histograms} exact histograms, {enumerated} direct enumerations, {tails} exponential bounds')


def cap_example():
    # n=65536, D=63/128. Naive normalized rate max{1-h(D), (1/2-D)/128}
    # is at most 1/4096 bits per site. Exponentiate the entropy inequality.
    n, budget, cap = 2**16, 16, 128
    assert 63**(32 * 63) * 65**(32 * 65) < 2**(6 * 4096 + 1)
    assert n // 128 < cap * budget and n // 4096 == budget
    # For any codebook of <= 2^16 masks, weight <= 2048, the union bound is
    # 2^16 exp(-64) < 2^(-76). Certify the last comparison with exp(1)>e0.
    exponent = Fraction((n // 128)**2, 2 * cap * budget)
    assert exponent == 64
    e0 = sum(Fraction(1, factorial(i)) for i in range(8))
    assert e0**64 > 2**(76 + budget)
    # Same finite shell with either restriction alone. Without the bound on
    # the number of choices, mark any n/128 ones of each balanced target.
    # Without the weight cap, sample 2^16 independent uniform n-bit outputs.
    # Each fixed target is missed with probability <= exp(-2^16 * p), with
    # p the Hamming ball fraction. Use the binomial recurrence to count p.
    radius = 63 * n // 128
    assert n // 2 - n // 128 == radius and n // 128 <= cap * budget
    layer = ball = comb(n, radius)
    for j in range(radius, 0, -1):
        layer = layer * j // (n - j + 1)
        ball += layer
    assert (2**budget) * ball * 10 > 21 * 2**n
    assert sum(Fraction(21, 10)**i / factorial(i) for i in range(8)) > 8
    print('65536 sites, covered fraction by budget')
    print('16 bits only > 7/8, weight <= 2048 only = 1, both < 2^-76')


def negative_controls():
    # Dropping the balanced-shell requirement lets an empty output succeed
    # with positive probability even at positive gain on the full cube.
    n = 8
    hits = sum(x.bit_count() < n // 2 for x in range(2**n))
    assert hits == 93 and max(intersection_counts(n, 0)) == 0
    # Dropping the count of choices by selecting the output after observing
    # the target makes every balanced target succeed. No one fixed output can.
    targets = [x for x in range(2**n) if x.bit_count() == n // 2]
    assert all((x ^ x).bit_count() == 0 for x in targets)
    assert max(sum((x ^ y).bit_count() == 0 for x in targets) for y in targets) == 1
    print(f'Unbalanced control {hits}/{2**n}, uncharged adaptive output {len(targets)}/1')


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('Run with assertions enabled')
    balanced_shells()
    cap_example()
    negative_controls()
