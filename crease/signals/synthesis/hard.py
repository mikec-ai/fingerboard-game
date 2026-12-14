"""Independent checks for hard.md, using integer arithmetic and small phases."""

from itertools import combinations, product
from math import comb, isqrt


def row(q, h, index):
    """Given a prime q, evaluate one row. The low digit is constant."""
    coeffs = [(index // q**i) % q for i in range(h)]
    result = []
    for a in range(q):
        value = 0
        for c in reversed(coeffs):
            value = (value * a + c) % q
        for b in range(1 << (q - 1).bit_length()):
            result.append((-1) ** ((value & b).bit_count()))
    return tuple(result)


def phase(n, instructions):
    """Integer positions including one neighboring site at each end.
    Allow even nonproductive hinges and both moving sides. Count fresh bends only.
    """
    x = list(range(n + 2))
    out = [0] * n
    for h, side in instructions:
        for i in range(1, n + 1):
            if x[i] == h and x[i - 1] != x[i + 1]:
                assert not out[i - 1]
                out[i - 1] = 1 if x[i - 1] < x[i + 1] else -1
        x = [h + side * abs(u - h) for u in x]
    return tuple(out)


def check_windows():
    n = 31
    op = list(product((1, 4, 8, 11, 13, 16, 19, 21, 24, 27, 31), (-1, 1)))
    count = 0
    for k in (1, 2, 3):
        for ins in product(op, repeat=k):
            a = phase(n, ins)
            for m in range(1, 6):
                assert len({a[i : i + m] for i in range(n + 1 - m)}) <= 1 + 2 * m * k
                count += 1
    return count


def truncated(w, j):
    total = 0
    for s in range(1, j + 1):
        for subset in combinations(range(len(w)), s):
            if all(w[i] for i in subset):
                total += (-1) ** (s - 1) * w[subset[0]]
    return total


def check_priority():
    count = 0
    for w in product((-1, 0, 1), repeat=6):
        ink = [x for x in w if x]
        if ink:
            for j in range(1, 7):
                error = abs(ink[-1] - truncated(w, j))
                assert error <= comb(len(ink) - 1, j)
                count += 1
    assert truncated([1, 1, -1], 2) == -2
    return count


def verify_target(q, j):
    h = 2 * j + 1
    rows = [row(q, h, p) for p in range(q**h)]
    m = len(rows[0])
    for x, y in combinations(rows, 2):
        dot = sum(a * b for a, b in zip(x, y))
        assert 0 <= dot * q <= (h - 1) * m
    return len(rows), m, comb(len(rows), 2)


def lower(q, j, err_num=0, err_den=1):
    """Exact integer ceiling using the sharper m=qL, for prime q."""
    assert q > 1 and 0 <= 2 * err_num < err_den and j >= 1
    nrows = q ** (2 * j + 1)
    m = q * (1 << (q - 1).bit_length())
    numerator = (err_den - 2 * err_num) ** 2 * nrows
    denom = err_den**2 * (2**j - 1) * (2 * j * (nrows // q) + (3 * m) ** j)
    lo, hi = 0, 1
    while hi**j * denom < numerator:
        lo, hi = hi, hi * 2
    while hi - lo > 1:
        mid = (lo + hi) // 2
        if mid**j * denom < numerator:
            lo = mid
        else:
            hi = mid
    assert lo**j * denom < numerator <= hi**j * denom
    return m * nrows, hi


if __name__ == "__main__":
    print("Window tests", check_windows(), "priority tests", check_priority())
    for q, j in [(3, 1), (5, 1), (7, 1), (3, 2)]:
        print("q,J,rows,width,pairs", q, j, *verify_target(q, j))
    q = 2147483647
    assert all(q % i for i in range(2, isqrt(q) + 1))
    for j in (1, 2, 3, 4):
        print("q,J,n,lower at D=0 and 1/10", q, j, *lower(q, j), lower(q, j, 1, 10)[1])
