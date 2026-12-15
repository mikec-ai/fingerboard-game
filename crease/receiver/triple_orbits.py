#!/usr/bin/env python3
"""Exact search among cyclically invariant quinary alphabets, dimension 3 or 4."""

from itertools import product


def cyclic_maximum(n):
    words = list(product(range(5), repeat=n))
    orbits = []
    for w in words:
        orbit = {w[i:] + w[:i] for i in range(n)}
        if w == min(orbit):
            orbits.append(sorted(orbit))

    def outputs(A, B):
        mask = 0
        for x in A:
            for y in B:
                key = sum((a + 2*b) % 5 * 5**i for i, (a, b) in enumerate(zip(x, y)))
                mask |= 1 << key
        return mask

    # Each bit records a possible output. An extension must retain one bit
    # per ordered pair. A second extension must also add the two cross terms.
    edges = [[outputs(a, b) for b in orbits] for a in orbits]
    start = [
        (i, row[i]) for i, row in enumerate(edges)
        if row[i].bit_count() == len(orbits[i])**2
    ]
    best = ()
    visits = 0

    def visit(chosen, candidates):
        nonlocal best, visits
        visits += 1
        if len(chosen) > len(best):
            best = chosen
        for idx, (u, mask) in enumerate(candidates):
            if len(chosen) + n * (len(candidates) - idx) <= len(best):
                break
            next_set = chosen + tuple(orbits[u])
            next_candidates = []
            for v, other in candidates[idx + 1:]:
                extended = mask | other | edges[u][v] | edges[v][u]
                if extended.bit_count() == (len(next_set) + len(orbits[v]))**2:
                    next_candidates.append((v, extended))
            visit(next_set, next_candidates)

    visit((), start)
    if outputs(best, best).bit_count() != len(best)**2:
        raise AssertionError("replay failed")
    return best, visits


if __name__ == "__main__":
    for dim in (3, 4):
        winner, nodes = cyclic_maximum(dim)
        print(f"dimension {dim}, {nodes} nodes, cyclic maximum {len(winner)}")
        print(" ".join("".join(map(str, w)) for w in winner))
