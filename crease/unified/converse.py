"""Exact finite checks for Study 026's paired systems. Uses only Python 3.10+.

Enumeration tests the algebra and the p-adic construction. The analytic
upper bound and the transfer to a Salem set require their separate proofs.
"""
from itertools import combinations, product


def columns(rank, count, prime):
    """Column i = p^i times the integer moment curve at i."""
    return [tuple(prime**i * i**j for j in range(rank)) for i in range(count)]


def alphabet(prime, period, positions, blocks):
    weights = [prime**(period*b + i) for b in range(blocks) for i in positions]
    return [sum(w*d for w, d in zip(weights, digits))
            for digits in product(range(prime), repeat=len(weights))]


def reading(matrix, point):
    return tuple(sum(u*v for u, v in zip(row, point)) for row in zip(*matrix))


def full_rank_mod_p(cols, p):
    """Eliminate the columns over the prime field, without the determinant formula."""
    rows = [list(c) for c in cols]
    for i in range(len(rows)):
        k = next((k for k in range(i, len(rows)) if rows[k][i] % p), None)
        if k is None:
            return False
        rows[i], rows[k] = rows[k], rows[i]
        inv = pow(rows[i][i], -1, p)
        for k in range(i+1, len(rows)):
            factor = rows[k][i]*inv
            rows[k] = [(a-b*factor) % p for a, b in zip(rows[k], rows[i])]
    return True


def modular_checks():
    bases = masks = 0
    for h, p in ((2, 2), (3, 3), (4, 5), (5, 5), (6, 7), (7, 7), (8, 11), (9, 11)):
        for r in range(1, h):
            raw = [tuple(x // p**i for x in col) for i, col in enumerate(columns(r, h, p))]
            for basis in combinations(raw, r):
                assert full_rank_mod_p(basis, p)
                bases += 1
            for keep in combinations(range(h), r):
                for level in range(h):
                    active = [i for i in range(h) if (level-i) % h in keep]
                    assert len(active) == r
                masks += 1
    print("Independent bases mod p:", bases, "position masks:", masks)


def brute_checks():
    # Independent of the valuation argument. Compute every integer output.
    total = 0
    for h, p, blocks, keep in ((2, 2, 8, (0,)), (3, 3, 3, (1,)),
                               (3, 3, 2, (0, 2)), (4, 5, 1, (2, 3)),
                               (5, 5, 1, (4,))):
        matrix = columns(len(keep), h, p)
        A = alphabet(p, h, keep, blocks)
        assert len(A)**h == (p**(h*blocks))**len(keep)
        terms = [[tuple(c*a for c in col) for a in A] for col in matrix]
        outputs = {tuple(map(sum, zip(*parts))) for parts in product(*terms)}
        assert len(outputs) == len(A)**h
        total += len(outputs)
        print(f"r/h={len(keep)}/{h}, p={p}, positions={keep}, "
              f"{len(A)} symbols, {len(outputs)} outputs")
        del outputs
    print("All distinct outputs:", total)


def negative_controls():
    # Loss of separation is certified by an actual nonzero difference tuple.
    good = columns(2, 3, 3)
    keep = (0, 1)
    # The final matrix is full spark over Q but not after removing powers and
    # reducing mod 3. Its unscaled columns are (1,0), (1,3), (1,2).
    cases = [
        ("extra digit position", good, (0, 1, 2), (9, -6, 1)),
        ("missing p-powers", [(1, i) for i in range(3)], keep, (1, -2, 1)),
        ("bad modular rank", [(1, 0), (3, 9), (9, 18)], keep, (-3, -2, 1)),
    ]
    for name, matrix, positions, d in cases:
        A = alphabet(3, 3, positions, 1)
        x, y = tuple(max(a, 0) for a in d), tuple(max(-a, 0) for a in d)
        assert x != y and all(v in A for v in x+y)
        assert reading(matrix, x) == reading(matrix, y)
        # The two tuples fail the coefficient test at a value.
        assert any(reading(matrix, [int(a == u)-int(b == u) for a,b in zip(x,y)])
                   != (0, 0) for u in set(x+y))
        print(name, "collision:", x, y)


if __name__ == "__main__":
    modular_checks()
    brute_checks()
    negative_controls()
