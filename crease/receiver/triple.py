#!/usr/bin/env python3
"""Study 025. Exact controls for the three-input code. Standard library only."""

from itertools import product
from math import log


def rotations(word):
    return [word[i:] + word[:i] for i in range(len(word))]


# Ten symbols. A letter is one input, used in all three roles.
BOOK = [(0, 0, 0)] + rotations((0, 0, 1)) + rotations((1, 1, 2)) + rotations((1, 2, 2))
ORIGINAL = [tuple(map(int, p)) for p in "000 001 010 100 444 443 410 122 101 034".split()]


def check(condition):
    if not condition:
        raise AssertionError("triple control failed")


def pair_table(book):
    return {
        tuple((a + 2 * b) % 5 for a, b in zip(x, y)): (i, j)
        for i, x in enumerate(book)
        for j, y in enumerate(book)
    }


def plane_profiles(k, bound, capacity):
    """Count admissible parallel section profiles for a fixed linear functional."""
    return [
        v for v in product(range(bound + 1), repeat=5)
        if sum(v) == k and all(
            sum(v[i] * v[(s - 2*i) % 5] for i in range(5)) <= capacity
            for s in range(5)
        )
    ]


def width(n, d):
    """n letters per level, d levels. The final index lane is most significant."""
    return (4 * 5**d - 3)**(3*n) * (10**n + 1)**d


def alphabet(n, d, book=BOOK, q=None):
    # Flatten each level's n letters into an index in [0, 10^n).
    # Pack the d index digits into one high lane. Alongside that lane,
    # pack d copies of each of the 3n quinary digits into 3n low lanes.
    if q is None:
        q = 10**n + 1
    radix = (2 * max(map(max, book))) * (5**d - 1) + 1
    for word in product(range(10**n), repeat=d):
        label = sum(i * q**j for j, i in enumerate(word))
        for block in range(n):
            for coord in range(3):
                lane = sum(
                    book[i // 10**block % 10][coord] * 5**j
                    for j, i in enumerate(word)
                )
                label = radix * label + lane
        yield label


def count_readouts(xs):
    # Independent from the decoder, no modular identities or lane assumptions.
    return len({x + 2*y + 5*z for x, y, z in product(xs, repeat=3)})


def main():
    for book in (BOOK, ORIGINAL):
        check(len(pair_table(book)) == 100)
    check(plane_profiles(5, 5, 5) == [(1, 1, 1, 1, 1)])
    profiles = plane_profiles(11, 4, 25)
    check(len(profiles) == 25 and all(max(p) < 4 for p in profiles))
    print("Local test: 100 distinct pairs. No size-11 profile with a four-point plane.")

    for n, d in ((1, 1), (1, 2), (2, 1)):
        xs = list(alphabet(n, d))
        check(len(xs) == len(set(xs)) == 10**(n*d))
        check(0 <= min(xs) and max(xs) < width(n, d))
        count = count_readouts(xs)
        check(count == len(xs)**3)
        print(f"n={n} d={d}: {count} distinct integer outputs")
    for book, expected in ((BOOK, 915300), (ORIGINAL, 990800)):
        check(count_readouts(tuple(alphabet(1, 1, book, q=10))) == 1000)
        count = count_readouts(tuple(alphabet(1, 2, book, q=10)))
        check(count == expected)
        print(f"Wrong index radix 10, depth 2: {count} distinct of 1000000")

    # Word indices 70, 50, 01 enumerate (low, high) digits (7,0), (5,0), (0,1).
    bad = list(alphabet(1, 2, q=10))
    check(5 * bad[70] == bad[1] + 5 * bad[50])

    digits = {x + 2*y + 5*z for x, y, z in product(range(2), repeat=3)}
    check(digits == set(range(9)) - {4})
    check({x - y for x, y in product(digits, repeat=2)} == set(range(-8, 9)))
    print(f"Binary boxes {log(2, 9):.12f}, mixed code {log(10, 1250):.12f}, "
          f"packing ceiling {1/3:.12f}")


if __name__ == "__main__":
    main()
