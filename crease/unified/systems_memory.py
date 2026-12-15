#!/usr/bin/env python3
"""Study 026. Sharp coordinate-read threshold and finite pair recovery checks."""

from itertools import combinations, combinations_with_replacement, product
from math import comb


def check(condition):
    if not condition:
        raise AssertionError("memory control failed")


def first_witness():
    """On the cube, test all -1,0,1 masses of total zero against conjunctions."""
    cube = list(product(range(2), repeat=3))
    witnesses = {}
    for weights in product((-1, 0, 1), repeat=len(cube)):
        if sum(weights) != 0 or not any(weights):
            continue
        support = sum(w != 0 for w in weights)
        for depth in range(1, 4):
            if any(sum(w for x, w in zip(cube, weights) if all(x[i] for i in indices))
                   for indices in combinations(range(3), depth)):
                witnesses[depth] = min(witnesses.get(depth, 9), support)
                break
        else:
            raise AssertionError("undetected mass")
    check(witnesses == {1: 2, 2: 4, 3: 8})
    print("Minimum support first detected at orders 1,2,3:", [witnesses[i] for i in range(1, 4)])


def partitions(n, groups):
    """Set partitions with each block introduced in least-element order."""
    if n == groups:
        yield [[i] for i in range(n)]
    elif groups == 1:
        yield [list(range(n))]
    else:
        for prev in partitions(n-1, groups-1):
            yield prev+[[n-1]]
        for prev in partitions(n-1, groups):
            for i, block in enumerate(prev):
                yield prev[:i]+[block+[n-1]]+prev[i+1:]


def obstruction_order(matrix):
    """Largest r allowing 2^r blocks with alternating nonzero vector sums."""
    n = len(matrix[0])
    for r in range(n.bit_length()-1, 0, -1):
        for blocks in partitions(n, 2**r):
            totals = [tuple(sum(row[i] for i in block) for row in matrix) for block in blocks]
            v = totals[0]
            if any(v) and all(u in (v, tuple(-a for a in v)) for u in totals):
                check(totals.count(v) == 2**(r-1))
                return r
    return 0


def matrix_test():
    # With four positions any order-two obstruction has four groups.
    # Independently test all possible assignments of two binary indices.
    rows = [r for r in product((-1, 0, 1), repeat=4) if not sum(r)]
    counts = [0]*3
    for matrix in product(rows, repeat=2):
        depth = obstruction_order(matrix)
        counts[depth] += 1
        witness = False
        for paths in product(range(4), repeat=4):
            if any(sum(c for c, p in zip(row, paths) if p & mask)
                   for mask in (1, 2) for row in matrix):
                continue
            if any(sum(c for c, p in zip(row, paths) if p == v)
                   for v in set(paths) for row in matrix):
                witness = True
        check((depth == 2) == witness)
    print("Two rows, four columns. Counts at orders 0,1,2:", counts)
    check(obstruction_order([(1, 1, -1, -1), (1, 0, 1, -2)]) == 1)
    for w, expected in [((1, 1, 2), 2), ((1, 2, 5), 1), ((1, 1, 1, 1), 3)]:
        check(obstruction_order([w+tuple(-a for a in w)]) == expected)


def parity(d):
    # These stages read at most d-1 earlier indices. The coloring argument
    # works for every fixed read pattern, including these overlapping windows.
    reads, colors = [], []
    for j in range(d*(d-1)+1):
        past = set(range(max(0, j-d+1), j))
        reads.append(past)
        colors.append(min(set(range(d)) - {colors[i] for i in past}))
    free = [j for j, c in enumerate(colors) if c == 0]
    check(len(free) == d)
    for j, past in enumerate(reads):
        check(len((past | {j}).intersection(free)) < d)

    # Every function of these visible inputs has identical sums on the two sides.
    for j, past in enumerate(reads):
        hist = [{}, {}]
        for word in product(range(2), repeat=d):
            path = dict(zip(free, word))
            visible = tuple(path.get(i, 0) for i in sorted(past | {j}))
            bucket = hist[sum(word) % 2]
            bucket[visible] = bucket.get(visible, 0) + 1
        check(hist[0] == hist[1])
    # A single later bit reading all d varying indices can separate parity.
    check(abs(sum((-1)**sum(x) * all(x) for x in product(range(2), repeat=d))) == 1)
    print(f"Read bound {d-1}: indistinguishable disjoint groups of {2**(d-1)} paths at stages {free}")


def adaptive(d):
    """An adaptive query tree. Past addresses depend on answers and the fresh bit."""
    def probe(j, path):
        trace = []
        reply = path.get(j, 0)
        for k in range(min(j, d-1)):
            i = (j-1-k-2*reply) % j
            reply = path.get(i, 0)
            trace.append((i, reply))
        return tuple(trace)

    colors = []
    for j in range((2*d-1)*(d-1)+1):
        blocked = {colors[i] for bit in range(2) for i, _ in probe(j, {j: bit})}
        colors.append(min(set(range(2*d-1)) - blocked))
    color = next(c for c in colors if colors.count(c) >= d)
    free = [j for j, c in enumerate(colors) if c == color][:d]
    for j in range(len(colors)):
        hist = [{}, {}]
        for word in product(range(2), repeat=d):
            path = dict(zip(free, word))
            fresh = path.get(j, 0)
            transcript = probe(j, path)
            if j in free:
                check(transcript == probe(j, {j: fresh}))
            key = (fresh, transcript)
            bucket = hist[sum(word) % 2]
            bucket[key] = bucket.get(key, 0) + 1
        check(hist[0] == hist[1])
    print(f"Adaptive bound {d-1}: matching transcript counts at stages {free}")


def merged_histories():
    """One-parent chain at a fixed third fresh index. Exhaust all merge bits
    on four prefixes and fourth bits depending on that state and a fresh bit.
    Earlier symbols cancel because each prefix is used once on both sides.
    """
    for merge in range(16):
        state = [(merge >> i) & 1 for i in range(4)]
        a, b = next((i, j) for i, j in combinations(range(4), 2) if state[i] == state[j])
        for update in range(16):
            def fourth(i, fresh):
                return fresh, (update >> (2*state[i]+fresh)) & 1
            check(fourth(a, 0) == fourth(b, 0) and fourth(a, 1) == fourth(b, 1))
    print("One-parent chain: 256 merge/update tables each admit a rectangle")


def search(n, b):
    """Find b Boolean columns extending all n-bit words to distinct pair sums.

    This is a static block problem. Each additional bit may inspect the whole
    word. An integer encodes a vector of bits. Two XOR and AND masks specify
    each vector of coordinate sums exactly, including the locations of twos.
    """
    mask = (1 << n)-1
    labels, occupied = {}, set()
    nodes = 0

    def sums(p, q, a, b):
        return p ^ q, p & q, a ^ b, a & b

    def place(p):
        nonlocal nodes
        nodes += 1
        q = p ^ mask
        if p > q:
            return tuple(labels[i] for i in range(mask+1))

        # Complementing any test preserves collisions, so the zero word
        # can have label zero. Assign complementary pairs first for pruning.
        for a, c in product(range(1 << (b if p else 0)), range(1 << b)):
            key = sums(p, q, a, c)
            if key in occupied:
                continue
            added = {key}
            for i, v in labels.items():
                left, right = sums(p, i, a, v), sums(q, i, c, v)
                if left in occupied or right in occupied:
                    break
                added.update((left, right))
            else:
                if len(added) != 2*len(labels)+1:
                    continue
                # Repeated pairs have first XOR zero and cannot collide.
                labels[p], labels[q] = a, c
                occupied.update(added)
                result = place(p+1)
                if result is not None:
                    return result
                occupied.difference_update(added)
                del labels[p], labels[q]
        return None

    return place(0), nodes


def unique(words):
    seen = {tuple(a+b for a, b in zip(x, y))
            for x, y in combinations_with_replacement(words, 2)}
    return len(seen) == comb(len(words)+1, 2)


def minimum(n):
    """Exact unrestricted minimum by search. Verify with literal coordinate sums."""
    failed, nodes = search(n, n-2)
    check(failed is None)
    assignment, _ = search(n, n-1)
    words = list(product(range(2), repeat=n))
    tests = list(product(range(2), repeat=n-1))
    check(unique([x+tests[a] for x, a in zip(words, assignment)]))

    # Independent check of the two-coordinate upper bound and each deletion.
    pairs = list(combinations(range(n), 2))
    def distinct(removed):
        return unique([x+tuple(x[i]*x[j] for i, j in pairs if (i, j) != removed) for x in words])
    check(distinct(None) and not any(distinct(p) for p in pairs))
    print(f"n={n}: minimum unrestricted {n-1}, two-coordinate {len(pairs)}. "
          f"Rejected {n-2} bits in {nodes} nodes. Labels {assignment}")


if __name__ == "__main__":
    first_witness()
    matrix_test()
    merged_histories()
    for d in range(2, 6):
        parity(d)
        adaptive(d)
    for width in range(2, 5):
        minimum(width)
