"""Verify the graph formula by enumerating safe products independently."""

from itertools import combinations, product
from math import ceil, log2


def edges_of_path(n):
    return [(i, i + 1) for i in range(n - 1)]


def independent(n, edges):
    pairs = [(1 << i) + (1 << j) for i, j in edges]
    return [x for x in range(1 << n) if all(x & a != a for a in pairs)]


def formula(n, edges, partition):
    masks = independent(n, edges)
    boundary = [(i, j) for i, j in edges if partition[i] != partition[j]]
    maximum = max(
        sum(not (guard & x) for x in masks)
        for guard in range(1 << n)
        if all(guard & ((1 << i) + (1 << j)) for i, j in boundary)
    )
    degree = max(sum(i in e for e in edges) for i in range(n))
    if degree:
        # Raise the penalty inequality to an integer power.
        assert maximum**degree * (2**degree + 1) ** len(boundary) <= (
            len(masks) ** degree * (2**degree) ** len(boundary)
        )
    assert maximum * (1 << len(boundary)) >= len(masks)
    return maximum


def brute(n, edges, partition):
    """Try all nonempty local families and literally form the products."""
    masks = set(independent(n, edges))
    parts = [
        sum(1 << i for i, a in enumerate(partition) if a == b) for b in set(partition)
    ]
    groups = [[x for x in masks if x & p == x] for p in parts]
    families = [
        [f for k in range(1, len(g) + 1) for f in combinations(g, k)] for g in groups
    ]
    best = 0
    for choices in product(*families):
        box = {sum(values) for values in product(*choices)}
        if box <= masks:
            best = max(best, len(box))
    return best


def partitions(n):
    if n == 1:
        yield (0,)
    else:
        for p in partitions(n - 1):
            for x in range(max(p) + 2):
                yield (*p, x)


def test_graphs():
    count = 0
    for n in range(1, 5):
        edges = list(combinations(range(n), 2))
        for bits in product((False, True), repeat=len(edges)):
            graph = [e for e, b in zip(edges, bits) if b]
            for p in partitions(n):
                assert brute(n, graph, p) == formula(n, graph, p)
                count += 1
    print("Graph-partition checks", count)


def cover(n):
    masks = independent(n, edges_of_path(n))
    tight = [x for x in masks if not (x >> (n - 1))]
    balls = [sum(1 << (i ^ x) for x in tight) for i in range(1 << n)]
    need = (1 << (1 << n)) - 1
    book = []
    while need:
        i = max(range(1 << n), key=lambda i: (balls[i] & need).bit_count())
        book.append(i)
        need &= ~balls[i]
    for x in range(1 << n):
        assert any(
            ((x ^ i) & ((x ^ i) >> 1)) == 0 and (x ^ i) >> (n - 1) == 0 for i in book
        )
    return len(masks), len(tight), len(book)


if __name__ == "__main__":
    test_graphs()
    f, g = 1, 1
    for n in range(1, 13):
        total, guard, used = cover(n)
        f, g = g, f + g
        assert (guard, total) == (f, g)
        assert used <= (n + 1) * ceil((1 << n) / guard)
        print(n, total, guard, used)
    for p in ("000000000000", "000000111111", "001100110011", "010101010101"):
        print(p, formula(len(p), edges_of_path(len(p)), p))
    # Without an interface guard, two valid single-site misses can collide.
    assert 1 in independent(1, []) and 3 not in independent(2, [(0, 1)])
    # High degree defeats the necessity of few boundary edges.
    for n in range(3, 10):
        assert formula(n, [(0, i) for i in range(1, n)], range(n)) == 2 ** (n - 1)
    # Prefix plus one constant suffix exactly meets the alternating lower bound.
    for n in range(2, 13):
        L = n.bit_length() - 1
        for t in range(1, ceil(n / L) + 1):
            a = max(0, n - t * L)
            assert (
                max(min(x.bit_count(), a - x.bit_count()) for x in range(1 << a))
                == a // 2
            )
    print("Limiting isolated-error coefficient", 1 - log2((1 + 5**0.5) / 2))
