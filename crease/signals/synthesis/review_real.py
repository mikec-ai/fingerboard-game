"""One real-pivot chain for every binary table on consecutive addresses.

All coordinates are exact integers in units of 2^(-q). The evaluator knows
only the list of pivots and weights, not the partition or the target bits.
Run with --full for a 100,000-site test and an integer-pivot counting control.
"""

from argparse import ArgumentParser
from hashlib import shake_256, sha256
from itertools import product
from math import isqrt
from typing import NamedTuple


class Chain(NamedTuple):
    q: int
    nodes: tuple[tuple[int, int], ...]


def encode(labels: list[int], m: int) -> Chain:
    """Return a chain for a nonempty list of +/-1 labels and width m>=2."""
    n = len(labels)
    if n < 1 or not all(x in (-1, 1) for x in labels):
        raise ValueError("expected one or more +/-1 labels")
    if type(m) is not int or m < 2:
        raise ValueError("expected an integer width of at least two")
    b = n // m + 1  # ceil((n+1)/m)
    q = m + 5
    unit = 1 << q
    c = unit // 16
    answer = [0, *labels, *([1] * (b * m - 1 - n))]
    nodes = []

    def orientation(r, i):
        return -1 if (r - 1 - i) % 2 else 1

    def pile(base, stride, offsets, weights):
        assert offsets[-1] == 0
        for i in range(1, len(offsets)):
            diff = orientation(len(offsets), i) * (offsets[i - 1] - offsets[i])
            assert diff % 2 == 0
            nodes.append((base + i * stride + diff // 2, weights[i - 1]))

    alpha = []  # already multiplied by c
    for g in range(b):
        s = orientation(b, g)
        bit = 1
        value = c // 2
        for j in range(1, m):
            address = g * m + (j if s == 1 else m - j)
            bit ^= int(s * answer[address] < 0)
            value += bit * (c >> (j + 1))
        alpha.append(value)
    boundary = 1 + m * (m - 1) // 2
    pile(
        0,
        m * unit,
        [a - alpha[-1] for a in alpha],
        [boundary * answer[i * m] for i in range(1, b)],
    )
    delta = [c - (c >> j) for j in range(m)]
    shift = delta[-1] + alpha[-1]
    pile(
        (b - 1) * m * unit,
        unit,
        [orientation(m, j) * (delta[j] + alpha[-1]) - shift for j in range(m)],
        [0] * (m - 1),
    )
    p = b * m * unit - unit // 2 - shift
    nodes.append((p, 0))
    u = p - (c >> (m + 1))
    for h in range(1, m + 2):
        u += (2 * c) >> h
        nodes.append((u, -max(0, h - 2)))
    assert len(nodes) == b + 2 * m
    assert all(0 < x < b * m * unit and abs(w) <= boundary for x, w in nodes)
    return Chain(q, tuple(nodes))


def evaluate(n, chain, *, reject_tie=False):
    """Run u -> h+|u-h| and sum w [u>h] independently at all n+1 samples."""
    scale = 1 << chain.q
    values = list(range(scale // 2, (n + 1) * scale, scale))
    scores = [0] * (n + 1)
    for h, weight in chain.nodes:
        if reject_tie:
            assert h not in values
        if weight:
            scores = [v + weight if u > h else v for u, v in zip(values, scores)]
        values = [u if u >= h else 2 * h - u for u in values]
    return [b - a for a, b in zip(scores, scores[1:])]


def check(target, m):
    chain = encode(target, m)
    result = evaluate(len(target), chain, reject_tie=True)
    assert min(a * b for a, b in zip(target, result)) >= 1
    return chain


def controls():
    tested = 0
    bad = {}
    for n in range(1, 11):
        for bits in product((-1, 1), repeat=n):
            labels = list(bits)
            for m in range(2, 10):
                net = check(labels, m)
                tested += 1
                for kind in ("round", "flat", "skip"):
                    if kind in bad:
                        continue
                    if kind == "round":
                        step = 1 << net.q
                        changed = [
                            (((x + step // 2) // step) * step, w) for x, w in net.nodes
                        ]
                    elif kind == "flat":
                        changed = [
                            (x, max(-1, w)) if i >= n // m else (x, w)
                            for i, (x, w) in enumerate(net.nodes)
                        ]
                    else:
                        changed = [
                            (x, 0 if i < n // m else w)
                            for i, (x, w) in enumerate(net.nodes)
                        ]
                    scores = evaluate(n, Chain(net.q, tuple(changed)))
                    if any(x * y < 0 for x, y in zip(labels, scores)) or {
                        x for x, y in zip(labels, scores) if y == 0
                    } == {-1, 1}:
                        bad[kind] = (labels, m, scores)
    assert set(bad) == {"round", "flat", "skip"}
    print(
        "Verified", tested, "table-width pairs. Strict sign margin >=1, no pivot ties."
    )
    for name, values in sorted(bad.items()):
        print("Failed control", name, *values)
    for m in range(2, 130):
        for n in (m - 1, m, m + 1, 2 * m - 1, 3 * m, 3 * m + 1):
            for word in ([1] * n, [-1] * n, [1 if i % 2 else -1 for i in range(n)]):
                check(word, m)
    print("Verified 2,304 longer constant and alternating cases.")


def integral_count(n, t):
    """Upper bound for integer pivots, arbitrary forest and affine readout."""
    # Shape and pair of directions, at most two exterior classes.
    shape_and_taps = 8 * (2 * n + 2)
    # Affine dichotomies per t-column feature matrix.
    term = total = 1
    for j in range(1, min(n, t + 1)):
        term = term * (n - j) // j
        total += term
    return (t + 1) * shape_and_taps**t * 2 * total


def full():
    n = 100000
    m = isqrt(n // 2) + 1
    data = shake_256(b"Crease synthesis / real hidden pivots / v1").digest(n)
    target = [1 if b & 1 else -1 for b in data]
    net = check(target, m)
    t = len(net.nodes)
    bound = integral_count(n, t)
    print(
        "Target SHA-256 of signed bits encoded as bytes 0 or 1",
        sha256(bytes(x & 1 for x in data)).hexdigest(),
    )
    print(
        "N, m, units, fractional bits, largest absolute weight",
        n,
        m,
        t,
        net.q,
        max(abs(w) for _, w in net.nodes),
    )
    print("Integer-pivot table count at this budget is below 2^", bound.bit_length())
    assert bound < (1 << n)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required.")
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true")
    args = parser.parse_args()
    controls()
    if args.full:
        full()
