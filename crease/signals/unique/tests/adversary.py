"""Exact h=3, d=1 controls for Sidon.tex §3 and a one-bit variant."""
from fractions import Fraction
from itertools import combinations_with_replacement, pairwise
from math import isqrt, prod


def prime(j):
    if j == 2:
        return 17  # two choices in each of seven classes
    if j <= 27:
        return next(p for p in range((3 << j) + 1, 6 << j, 2)
                    if all(p % d for d in range(3, isqrt(p) + 1, 2)))
    # Proth test. Every prime divisor must be 1 mod 2**k by the
    # order of a. Since c < 2**k this rules out composite p.
    k = j - 9
    for c in range(1537, 3072, 2):
        assert c < 2**k
        p = c * 2**k + 1
        if any(pow(a, (p - 1) // 2, p) == p - 1 for a in range(2, 32)):
            return p
    raise ValueError(f"No certified prime at level {j}")


PRIMES = tuple(prime(j) for j in range(1, 65))
RADICES = tuple(13 * (3 * p)**3 for p in PRIMES)
CUBE = tuple(f"{i:03b}" for i in range(8))
FIVE = ("000", "001", "010", "100", "111")
LEFT = ("000", "000", "111")
RIGHT = ("001", "010", "100")


def pack(x, p):
    assert 0 <= x < p
    return x + (3*p) * (x*x % p) + (3*p)**2 * (x**3 % p)


def word(bits, cap):
    # Rank prefixes in the product of the full alphabets, including
    # prefixes that are inadmissible. Take contiguous classes of ranks.
    ranks = []
    symbols = []
    for j, p in enumerate(PRIMES, 1):
        assert (3 << j) < p < (6 << j)
        t = next(k for k in range(j + 1) if (k + 1)**3 > j)
        if cap is not None:
            t = min(t, cap)
        if t >= j or prod(PRIMES[:t]) > p:
            t = 0
        size = p // prod(PRIMES[:t])
        prefix = 0
        for q, a in zip(PRIMES, ranks[:t]):
            prefix = prefix * q + a
        choice = int(("1" + bits)[j - 1]) if j <= 4 else 0
        assert choice < size
        x = prefix * size + choice
        ranks.append(x)
        symbols.append(pack(x, p))
    return symbols


def scaled(word, defect=None):
    """Return Q_j times each partial sum. No rounding or tail sampling."""
    z = 0
    for j, (m, symbol) in enumerate(zip(RADICES, word), 1):
        u = [Fraction(257 + ((i*j + 101)*a + j + 5*i) % 509, 1024)
             for i, a in enumerate(word[:j-1], 1)]
        if defect and j == 5 and word[1:3] == defect[0]:
            u[1] += defect[1]  # let U_{5,2} also read the third symbol
        assert all(0 < entry < 1 for entry in u)
        digit = 13*symbol + (sum(u) / len(u) if u else 0)
        assert 0 <= digit <= m - 1
        z = m*z + digit
        yield z


def census(values, labels, h, signature):
    # Retain members so two wrong answers with the same count cannot pass.
    sums, predicted = {}, {}
    for group in combinations_with_replacement(labels, h):
        value = sum(values[b] for b in group)
        sums.setdefault(value, []).append(group)
        predicted.setdefault(signature(group), []).append(group)
    assert list(sums.values()) == list(predicted.values()), (labels, h)
    assert all(y-x > h for x, y in pairwise(sorted(sums))), (labels, h)
    return [bucket for bucket in sums.values() if len(bucket) > 1], len(sums)


def replay(levels, cap=None):
    words = {b: word(b, cap) for b in CUBE}
    points = {b: list(scaled(w)) for b, w in words.items()}
    previous = None
    for j in levels:
        def columns(group):
            rows = [words[b][:j] for b in group]
            return tuple(tuple(sorted(col)) for col in zip(*rows))

        values = {b: row[j-1] for b, row in points.items()}
        results = [census(values, labels, h, columns)
                   for labels in (CUBE, FIVE) for h in (2, 3)]
        counts = tuple(count for _, count in results)
        if cap == 2 or j < 27:
            expected = (27, 64, 15, 34)
        elif j < 64:
            expected = (30, 80, 15, 35)
        else:
            expected = (36, 120, 15, 35)
        assert counts == expected, (cap, j, counts)
        assert results[-1][0] == ([[LEFT, RIGHT]] if counts[-1] == 34 else [])
        if counts != previous:
            mode = "Standard" if cap is None else f"Cap {cap}"
            print(f"{mode} j={j} cube and five, distinct pair/triple sums {counts}")
        previous = counts
    return words, points


def joint_control(words, points):
    # On the left only 111 reads the selected pair, on the right nobody
    # does. Absorb the entire late discrepancy at level 5, including 1/4.
    delta = sum(points[b][-1] for b in LEFT) - sum(points[b][-1] for b in RIGHT)
    adjustment = -4 * delta / prod(RADICES[5:])
    assert 0 < abs(adjustment) < Fraction(1, 4)
    defect = (words["111"][1:3], adjustment)
    changed = {b: list(scaled(w, defect))[-1] for b, w in words.items()}
    assert len(set(changed.values())) == len(CUBE)
    assert len({changed[x] + changed[y] for x, y in combinations_with_replacement(FIVE, 2)}) == 15
    assert sum(changed[b] for b in LEFT) == sum(changed[b] for b in RIGHT)
    print("Joint read at level 5 restores the repeated triple at level 64")


def one_bit_point(bits, tests):
    # Eight available slots, one prefix question each. None cycles through
    # the three individual bits instead. Only the current letter moves.
    raw = "0" + bits + "0"*8
    z = 0
    for j, letter in enumerate(raw, 1):
        answer = 0
        if j >= 5:
            target = CUBE[j-5]
            if tests is None:
                answer = int(raw[1 + (j-5) % 3])
            elif target in tests:
                answer = int(raw[:4] == "0" + target)
        a = int(letter)
        symbol = pack(2*a + answer, PRIMES[j-1])
        z = RADICES[j-1]*z + 13*symbol + (j+a) % 2
    return z


def one_bit_control():
    pairs, triples = [0]*9, [0]*9
    for mask in [None, *range(256)]:
        tests = None if mask is None else {b for i, b in enumerate(CUBE) if mask & (1 << i)}
        values = {b: one_bit_point(b, tests) for b in CUBE}

        def observed(group):
            ones = tuple(col.count("1") for col in zip(*group))
            return ones, tuple(b for b in group if tests and b in tests)

        _, p = census(values, CUBE, 2, observed)
        ties, t = census(values, CUBE, 3, observed)
        if tests is None:
            assert (p, t) == (27, 64)
            assert census(values, FIVE, 3, observed) == ([[LEFT, RIGHT]], 34)
            continue
        pairs[len(tests)] += p == 36
        triples[len(tests)] += t == 120
        if p == 36 and t < 120:
            assert len(tests) == 3 and t == 119
            assert any(len(set(row)) < 3 for row in ties[0])
        if tests == set(CUBE) - set(FIVE):
            assert (p, t, ties) == (36, 119, [[LEFT, RIGHT]])
        if tests == {"011", "101", "110", "111"}:
            assert (p, t) == (36, 120)
    assert pairs == [0, 0, 0, 8, 58, 56, 28, 8, 1]
    assert triples == [0, 0, 0, 0, 58, 56, 28, 8, 1]
    print(f"One-bit successes among 256 subsets, pairs {sum(pairs)}, triples {sum(triples)}")
    print("Cycling through single letters leaves 27 pair and 64 triple sums")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without optimization so the checks execute")
    words, points = replay(range(4, 65))
    replay([64], cap=2)
    joint_control(words, points)
    one_bit_control()
