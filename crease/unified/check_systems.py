#!/usr/bin/env python3
"""Study 026. Independent, exact tests of systems and binary tags. Python 3.10+."""

from collections import Counter
from itertools import combinations, combinations_with_replacement, product
from math import comb


def check(condition):
    if not condition:
        raise AssertionError("system control failed")


def violations(points, matrix, denominator=1):
    """All ordered tuples violating the unit gap. The matrix is in numerator units."""
    check(all(sum(row) == 0 for row in matrix))
    for x in product(points, repeat=len(matrix[0])):
        if any(abs(sum(a*b for a, b in zip(row, x))) >= denominator for row in matrix):
            continue
        # Balance tested by columns at each distinct point, including repetitions.
        if any(sum(a for a, y in zip(row, x) if y == v) for row in matrix for v in set(x)):
            yield x


def obstructions(width, matrix, denominator=1):
    return {sum(1 << v for v in set(x)) for x in violations(range(width), matrix, denominator)}


def systems(width=14):
    sidon = (1, 1, -1, -1)
    midpoint = (1, 0, 1, -2)
    joint = obstructions(width, [sidon, midpoint])
    separate = obstructions(width, [sidon]) | obstructions(width, [midpoint])
    joint_sizes, separate_sizes = Counter(), Counter()
    for mask in range(1 << width):
        xs = [i for i in range(width) if (mask >> i) & 1]
        # Independent definitions. The joint solution has order (x,w,z,y).
        ap = any(2*b-a in xs and 3*b-2*a in xs for a, b in combinations(xs, 2))
        pairs = {a+b for a, b in combinations_with_replacement(xs, 2)}
        unique = len(pairs) == comb(len(xs)+1, 2)
        check(ap == any(mask & u == u for u in joint))
        check(unique == all(mask & u != u for u in separate))
        if not ap:
            joint_sizes[len(xs)] += 1
        if unique:
            separate_sizes[len(xs)] += 1
    best = [(max(c), c[max(c)]) for c in (joint_sizes, separate_sizes)]
    print(f"All {1 << width} subsets of [0,{width}): joint and separate (maximum, count) {best}")
    check(best[0][0] > best[1][0])


def precision():
    # Two stages. The second symbol encodes a first-bit predicate and a fresh bit.
    # Constant translation 1/2 cancels in each row and is omitted throughout.
    row = [(12, 13, -12, -13)]
    check(5*12 > sum(map(abs, row[0])))
    for S in ((0, 1), tuple(range(5))):
        check(not list(violations(S, row)))          # Exact uniqueness on integers
        check(list(violations(S, row, 12)))         # But unit separation fails
        check(not list(violations([12*x for x in S], row, 12)))

    def readings(scale):
        base = 5*(4*scale+1)
        return [scale*(a*base+b) for a, pair in enumerate(((0, 3), (1, 2))) for b in pair]

    check((26, 3, 0, 27) in violations(readings(1), row))
    check(not list(violations(readings(12), row, 12)))
    print("Exact-only collision: 12*26 + 13*3 = 12*0 + 13*27. Dilation 12 passes.")


def tagged_words(n, tests):
    """Binary prefix followed by fixed fresh zeros. Return scaled integer points.

    Each test reads an AND of earlier indices. Code digits are 1,5,25,125,
    selected by (tag, fresh bit). Additive translations use U_ji(a) in {1/3,2/3}.
    """
    from math import lcm
    M = 9 * 126
    count = n + len(tests)
    scale = 3*lcm(*range(1, count))
    for prefix in product(range(2), repeat=n):
        fresh = prefix + (0,)*len(tests)
        x = 0
        for j, bit in enumerate(fresh):
            tag = j >= n and all(fresh[i] for i in tests[j-n])
            b = 5**(2*tag + bit)
            t = 0 if j == 0 else scale//(3*j)*sum(1+((a+i+j) % 2) for i, a in enumerate(fresh[:j]))
            x = M*x + 9*scale*b + t
        yield x


def weighted_bad(values, weights):
    """Count unbalanced ordered zeros by grouping equal integer readouts."""
    readings, balanced = Counter(), Counter()
    for letters in product(values, repeat=len(weights)):
        readings[sum(a*w for a, w in zip(letters, weights))] += 1
        # One symbol repeated with weight two equals two copies of weight one.
        signature = tuple(sorted(a for a, w in zip(letters, weights) for _ in range(w)))
        balanced[signature] += 1
    return sum(k*k for k in readings.values()) - sum(k*k for k in balanced.values())


def memory():
    n = 4
    tests = list(combinations(range(n), 2))
    books = [list(tagged_words(n, tt)) for tt in ([], tests)]
    for weights in ((1, 1), (1, 1, 2)):
        # Compare both counts against a direct row scan on smaller alphabets.
        for book in books:
            check(len(set(book)) == len(book))
            tiny = book[:6]
            row = weights + tuple(-a for a in weights)
            check(weighted_bad(tiny, weights) == len(list(violations(tiny, [row]))))
        counts = [weighted_bad(book, weights) for book in books]
        check(counts[0] > 0 and counts[1] == 0)
        print(f"Weights {weights}, {len(books[0])**(2*len(weights))} tuples per book: {counts}")
    for t in tests:
        check(weighted_bad(list(tagged_words(n, [v for v in tests if v != t])), (1, 1)) > 0)


def schedule():
    # Base-two log widths only. Each run ends at the first legal switch.
    logs = [2, 8, 128, 65536, 2**32, 2**64]
    total, copies = 0, []
    for r, (old, new) in enumerate(zip(logs, logs[1:]), 1):
        k = (r*new-total)//old+1
        check(k > 0 and total+(k-1)*old <= r*new < total+k*old)
        total += k*old
        copies.append(k)
    print("Copies before sparse switches:", copies)


if __name__ == "__main__":
    systems()
    precision()
    memory()
    schedule()
