"""Independent finite tests for bad phases and the shared choice of offset."""
from collections import Counter
from fractions import Fraction
from itertools import product
from math import gcd, lcm


def distance(word, k, t, skip):
    """Total variation from the true k-window distribution on a finite cycle."""
    p = len(word)
    text = word * (k // p + 2)
    words = [text[i:i + k] for i in range(p)]
    target = Counter(words)
    seen = Counter(words[(a * (t * k + skip) + j * k) % p]
                   for a in range(k) for j in range(t))
    return Fraction(sum(abs(p * seen[w] - k * t * n) for w, n in target.items()),
                    2 * p * k * t)


def spacing():
    tests = cycles = no_skip = wide = 0
    for p in range(1, 9):
        for word in product((0, 1), repeat=p):
            for k in range(1, 8):
                q = p // gcd(p, k)
                for t in range(1, 2 * q + 1):
                    v = distance(word, k, t, 1)
                    r = t % q
                    assert v <= Fraction(r * (q - r), t * q)
                    tests += 1
                    if r == 0:
                        assert v == 0
                        cycles += 1
                        no_skip += distance(word, k, t, 0) > 0
                        wide += distance(word, k, t, 2) > 0
    assert (tests, cycles, no_skip, wide) == (39012, 7140, 2360, 1892)
    print(f"{tests} cyclic tests, {cycles} complete cycles. Wrong spacings fail {no_skip} and {wide} times.")


def phases():
    # One marked phase in each period-16 lane. The one-time probability
    # averages different invariant components of the joint shift.
    rates = [Fraction(sum(j == 0 or j == phase for j in range(16)), 16) for phase in range(16)]
    mean = sum(rates) / len(rates)
    assert mean == 1 - Fraction(15, 16) ** 2 == Fraction(31, 256)
    assert max(rates) == Fraction(32, 256)
    assert sum(r > mean for r in rates) == 15
    print(f"The mean {mean} underestimates the time average {max(rates)} for 15 of 16 phase differences.")


def offsets():
    tests = failures = 0
    for p, q in product(range(2, 10), repeat=2):
        if p >= q:
            continue
        for k in (2, 4, 8, 16):
            length = lcm(p, q, k)
            for a, b in product(range(p), range(q)):
                hits = [int((j - a) % p == 0 or (j - b) % q == 0) for j in range(length)]
                score = [sum(hits[o::k]) for o in range(k)]
                cap = length // p + length // q
                assert k * min(score) <= sum(hits) == sum(score) <= cap
                tests += 1
                failures += k * score[0] > cap
    assert (tests, failures) == (3304, 951)
    print(f"Best shared offset passes all {tests} mixed periods. Offset zero fails {failures} times.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run with assertions enabled")
    spacing()
    phases()
    offsets()
