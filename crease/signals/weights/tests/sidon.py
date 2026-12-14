"""Finite checks for Sidon.tex, standard library, Python 3.10+.

Run python3 -B sidon.py with assertions enabled. No numeric approximation.
"""
from collections import Counter
from fractions import Fraction as F
from itertools import combinations_with_replacement as multisets, product
from math import prod


def multiply(x, y, p):
    # Use X^d=X+1 for d=2 or 5 over F_3. For d=1 just use F_p.
    d = len(x)
    c = [0] * (2*d-1)
    for i, a in enumerate(x):
        for j, b in enumerate(y):
            c[i+j] += a*b
    for k in reversed(range(d, 2*d-1)):
        c[k-d] += c[k]
        c[k-d+1] += c[k]
    return tuple(z % p for z in c[:d])


def alphabet(p, d, h):
    assert p > h and (d == 1 or (p == 3 and d in (2, 5)))
    field = list(product(range(p), repeat=d))
    unit = (1,) + (0,)*(d-1)
    S = []
    for x in field:
        if x != (0,)*d:
            assert any(multiply(x, y, p) == unit for y in field)
        power = unit
        values = [0]*d
        for k in range(h):
            power = multiply(power, x, p)
            for i in range(d):
                values[i] += power[i] * (h*p)**k
        assert max(values) < (h*p)**h
        S.append(tuple(values))
    assert len(set(S)) == p**d
    sums = set()
    for group in multisets(S, h):
        total = tuple(map(sum, zip(*group)))
        assert total not in sums
        sums.add(total)
    print(f'B_{h}, p={p}, d={d}: {len(S)} symbols and {len(sums)} different sums')
    return S


def path_check():
    # h=2, d=1. The last symbol identifies the entire length-2 prefix.
    # Dummy truncation with one child per last class, to make the finite
    # prefix sums identifiable. Arbitrary later tails are still allowed.
    primes = (3, 5, 17)
    C = 9
    S = [[x[0] for x in alphabet(p, 1, 2)] for p in primes]
    M = [C*(2*p)**2 for p in primes]
    Q = prod(M)

    def eval_path(w):
        point = F(0)
        q = 1
        for j, a in enumerate(w):
            q *= M[j]
            offsets = [F((13*i+29*j+7*b) % 101+1, 102) for i, b in enumerate(w[:j])]
            t = sum(offsets)/j if j else F(0)
            digit = C*a+t
            assert 0 <= digit <= M[j]-1
            point += digit/q
        return point

    def words(colour):
        return [(a, b, S[2][k if colour else 0]) for k, (a, b) in enumerate(product(*S[:2]))]

    paths = words(True)
    assert len(paths) == 15
    sums = sorted(eval_path(x)+eval_path(y) for x, y in multisets(paths, 2))
    # Even the boxes after allowing independent closed tails are disjoint.
    gap = min((y-x)*Q for x, y in zip(sums, sums[1:]))
    assert len(sums) == 120 and gap > 2
    print(f'{len(paths)} paths, {len(sums)} unordered sums, minimum scaled gap {gap}')
    loose = list(map(eval_path, words(False)))
    assert len(set(loose)) == 15
    # Cross two prefixes at the second coordinate, then take the same tail.
    assert loose[0]+loose[6] == loose[1]+loose[5]
    print('no prefix classes: exact rectangle on indices 0,6 and 1,5')


def moment_check():
    # Finite analogue with independent signs in place of smooth phases.
    # A character at a singleton contributes exactly zero. Exhaustively
    # integrate all 16 tables, holding the path coefficients fixed.
    words = list(product(range(2), repeat=2))
    tables = list(product((-1, 1), repeat=4))
    def phase(tab, w):
        return tab[w[0]] * tab[2+w[1]]
    singleton = surviving = 0
    for row in product(words, repeat=4):
        rare = any(1 in Counter(column).values() for column in zip(*row))
        account = sum(prod(phase(tab, w) for w in row) for tab in tables)
        if rare:
            assert account == 0
            singleton += 1
        else:
            assert account == len(tables)
            surviving += 1
    assert singleton == 192 and surviving == 64
    # If the two coordinates share their tables, the singleton argument
    # can fail even though the two symbols differ within each coordinate.
    row = ((0, 0), (1, 1), (1, 1), (1, 1))
    assert sum(prod(phase(tab+tab, w) for w in row)
               for tab in product((-1, 1), repeat=2)) == 4
    print(f'fourth moment: {singleton} singleton tuples cancel, {surviving} remain')


if __name__ == '__main__':
    alphabet(5, 1, 3)
    alphabet(3, 2, 2)
    alphabet(3, 5, 2)
    path_check()
    moment_check()
