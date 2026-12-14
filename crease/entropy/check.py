"""Adversarial finite checks for Study 020, independent of the Lean implementation.

Run with python3 -B crease/entropy/check.py. Each test includes a control
where simplifying the construction would give the wrong answer.
"""
from collections import Counter
from fractions import Fraction
from itertools import product
from math import comb, log2


def roll(width, length, word, column):
    """Replay a sparse phase on an explicit array of signed unit edges."""
    pitch = length * width**2
    anchor = length - 1 + length * column
    peak = anchor - 2 * length + 21 * pitch
    second = peak - 9 * pitch
    top = second - 6 * pitch - 2 * length
    n = 54 * pitch
    # A unit on either side lets us classify every crossing in 0..n.
    positions = list(range(-1, n + 3))
    ink, tips = {}, []
    setup = [peak, second, second - 3 * pitch - 2 * length, top]
    steps = [(axis, False) for axis in setup]
    steps.extend((top - i, not bit) for i, bit in enumerate(word, 1))
    for axis, sense in steps:
        same = [x for x in range(n + 1) if positions[x + 1] == axis]
        hits = [x for x in same if positions[x] != positions[x + 2]]
        assert hits and all(1 <= x <= n and x not in ink for x in hits)
        tips.append(len(same) - len(hits))
        for x in hits:
            ink[x] = (positions[x] < positions[x + 2]) == sense
        positions = [min(y, 2 * axis - y) for y in positions]
    required = {anchor + 6 * pitch * row + j: bit
                for row in (3, 2, 6, 5) for j, bit in enumerate(word, 1)}
    assert all(ink.get(x) == bit for x, bit in required.items())
    assert all(x in required or (anchor - x) % (3 * pitch) <= 5 * length for x in ink)
    assert not any(tips[:5]) and all(tips[5:])
    for row in (0, 1, 3, 4):
        previous = length - 1 + 6 * pitch * (row + 1)
        assert (previous in ink) == (column == 5)
        if previous in ink:
            assert ink[previous] != word[-1]


def check_rolls():
    cases = 0
    for k in range(1, 9):
        for word in product((False, True), repeat=k):
            for width, column in product((2, 3), (5, 6)):
                roll(width, k, word, column)
                cases += 1
    return cases


def check_prices():
    cases = 0
    wrong = None
    for n in range(1, 97):
        for m in range(n // 2 + 1):
            for length in range(8):
                d = 1 << length
                lhs = comb(n, m) ** d
                assert lhs <= 1 << (m * (length + 1) * d + n)
                if wrong is None and lhs > 1 << (m * length * d + n):
                    wrong = n, m, length
                cases += 1
    assert wrong == (33, 11, 1)
    return cases


def check_sources():
    cases = missing = overflow = sums = 0
    for period in range(1, 10):
        for bits in product("01", repeat=period):
            x = "".join(bits) * 14
            entropy = [0.0]
            for k in range(1, 13):
                words = [x[i:i + k] for i in range(period)]
                counts = Counter(words)
                lengths = {w: 1 + ((period - 1) // c).bit_length() for w, c in counts.items()}
                positive = sum(Fraction(1, 1 << v) for v in lengths.values())
                unused = Fraction((1 << k) - len(counts), 1 << (k + 1))
                assert positive + unused <= 1
                overflow += 2 * positive + unused > 1
                mean = sum(lengths[w] for w in words) / period
                entropy.append(sum(c / period * log2(period / c) for c in counts.values()))
                assert entropy[k] <= mean + 1e-12 and mean <= entropy[k] + 2 + 1e-12
                for j in range(1, k):
                    assert entropy[k] <= entropy[j] + entropy[k - j] + 1e-12
                    sums += 1
                aligned = {words[(i * k) % period] for i in range(period)}
                missing += set(words) != aligned
                cases += 1
    assert (missing, overflow) == (4282, 8218)
    return cases, sums


def check_dictionaries():
    """Exact finite costs for overlapping dictionary entries and missed starts."""
    books = ("00", "01", "000", "101", "111", "1101", "1100")
    words = [["".join(bits) for bits in product("01", repeat=n)] for n in range(9)]

    def distribution(w):
        alternating = all(a != b for a, b in zip(w, w[1:]))
        return (Fraction(int(alternating), 2),
                Fraction(9**w.count("0"), 10**len(w)), Fraction(1, 2**len(w)))

    masses = {w: distribution(w) for group in words[1:] for w in group}
    counts = bills = 0
    for mask in range(1 << len(books)):
        tokens = tuple(w for i, w in enumerate(books) if mask >> i & 1)
        if sum(Fraction(1, 2**len(d)) for d in tokens) > Fraction(1, 2):
            continue
        end = max(map(len, tokens), default=1)
        missed = [sum(masses[w][j] for w in words[end] if not w.startswith(tokens))
                  for j in range(3)]
        for n, group in enumerate(words):
            loss = [sum(not w.startswith(tokens, i) for i in range(n)) for w in group]
            assert sum(Fraction(1, 2**n * 4**v) for v in loss) <= 1
            counts += 1
            if n:
                for j in range(3):
                    mean = sum(masses[w][j] * v for w, v in zip(group, loss))
                    assert mean <= end + n * missed[j]
                    bills += 1
    # With every two-bit token at weight (3/4)² the required budget fails.
    # Only the final one-bit suffix misses. The six-bit mass exceeds one.
    assert 64 * Fraction(3, 4)**6 / 4 > 1
    return counts, bills


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions to run the controls")
    print("Dyadic prices", check_prices())
    print("Carried phases and short guard controls", check_rolls())
    print("Cyclic codes and subadditivity", check_sources())
    print("Dictionary mass and expected charge", check_dictionaries())
