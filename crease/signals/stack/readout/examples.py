"""Small falsification tests for Grid.lean and the proposed Hamming reduction."""

from itertools import product
from math import comb
from pathlib import Path
from random import Random
from runpy import run_path
from fractions import Fraction

BASE = Path(__file__).resolve().parents[2]
apply = run_path(str(BASE / "all-audit.py"))["_apply"]


def classifier(n, phases, *, reverse=False):
    # Evaluate the N+1 odd midpoint signals. There is no mark memory.
    score = [0] * (n + 1)
    for j, branch in enumerate(reversed(phases) if reverse else phases):
        x = list(range(1, 2 * n + 2, 2))
        for pivot, side, sense in branch:
            weight = (1 if sense == "M" else -1) << j
            for i, v in enumerate(x):
                score[i] += weight * (v > 2 * pivot)
                x[i] = 2 * pivot + (1 if side == "L" else -1) * abs(v - 2 * pivot)
    return "".join(
        "M" if y > x else "V" if y < x else "?" for x, y in zip(score, score[1:])
    )


def check_grid():
    n = 7
    strict = carried = 0
    for length in range(1, 5):
        for moves in product(product(range(1, n + 1), "LR"), repeat=length):
            phase = [(h, s, "MV"[i % 2]) for i, (h, s) in enumerate(moves)]
            # Independent integer vertices, including arbitrary empty, exterior
            # and tangent instructions. Only measure sites 1..n.
            x = list(range(n + 2))
            y = ["?"] * n
            for h, s, face in phase:
                for i in range(1, n + 1):
                    if x[i] == h and x[i - 1] != x[i + 1]:
                        y[i - 1] = (
                            face
                            if x[i - 1] < x[i + 1]
                            else ("M" if face == "V" else "V")
                        )
                x = [h + (1 if s == "L" else -1) * abs(v - h) for v in x]
            predicted = classifier(n, [phase])
            assert predicted == "".join(y)
            carried += 1
            try:
                exact = apply(n, [phase])[0]
            except ValueError:
                continue
            assert exact == predicted
            strict += 1
    # A chain that carries an old tip, followed by an overwrite.
    p = [[(4, "R", "M"), (3, "R", "M"), (2, "R", "M")], [(4, "L", "V")]]
    assert classifier(n, p)[3] == "V" and classifier(n, p, reverse=True)[3] == "M"
    assert classifier(n, p)[1:6] == "MMVVV"
    print(
        "Grid tests",
        carried,
        "instruction lists,",
        strict,
        "accepted by strict replay.",
    )


def syndrome(bits):
    s = 0
    for j, b in enumerate(bits, 1):
        if b:
            s ^= j
    return s


def project(bits):
    err = syndrome(bits)
    return tuple(x ^ (i == err) for i, x in enumerate(bits, 1))


def hamming():
    images = set()
    for bits in product(range(2), repeat=7):
        y = project(bits)
        assert syndrome(y) == 0 and sum(a != b for a, b in zip(bits, y)) <= 1
        images.add(y)
    assert len(images) == 16
    rng = Random(14019)
    for k in range(2, 14):
        offsets = [i + k * i * (i + 1) // 2 for i in range(k)]
        assert len({i % k for i in offsets}) == k
        steps = [1] + [j - i for i, j in zip(offsets, offsets[1:])]
        assert all(a < b for a, b in zip(steps, steps[1:]))
        for n in [1, 37, 128, 1024, 65536]:
            x = rng.choices([0, 1], k=n)
            y = x.copy()
            used = set()
            for a in range(0, n - offsets[-1], k):
                group = [a + i for i in offsets]
                assert used.isdisjoint(group)
                used.update(group)
                if k == 7:
                    chosen = project(tuple(x[i] for i in group))
                    for i, b in zip(group, chosen):
                        y[i] = b
            assert n - len(used) <= 2 * offsets[-1] + k
            if k == 7:
                assert 7 * sum(i != j for i, j in zip(x, y)) <= n
    print("Hamming(7,4) all 128 inputs, 16 representatives. Disjoint placement passed.")


def biased():
    # Check the exact incidence probability, including degenerate orbits.
    tests = 0
    for k in range(1, 10):
        for j in range(k + 1):
            for a in range(j + 1):
                for b in range(k - j + 1):
                    weight = j - a + b
                    draws = [z for z in product(range(2), repeat=k) if sum(z) == weight]
                    hits = sum(sum(z[:j]) == j - a and sum(z[j:]) == b for z in draws)
                    assert Fraction(hits, len(draws)) == Fraction(
                        comb(j, a) * comb(k - j, b), comb(k, weight)
                    )
                    tests += 1
    print("Exact conditional-type counts", tests)


def finite():
    # Integer arithmetic. count(n,k) is the full overcount in PriceLower.
    n, k, r = 100000, 2708, 10000
    term = volume = 1
    for j in range(1, r + 1):
        term = term * (n - j + 1) // j
        volume += term
    alphabet = 8 * n
    count = (alphabet ** (k + 1) - 1) // (alphabet - 1)
    assert 32 * count * volume < 1 << n <= (1 + alphabet * count) * volume
    print("N=100000, radius 10000, turns 2708, covered fraction < 1/32.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("enable assertions")
    check_grid()
    hamming()
    biased()
    finite()
