"""Independent cube checks. All counts are integer, without periodic wrapping."""
from collections import Counter
from itertools import product
from math import comb
from random import Random


def vertices(x, increments):
    return tuple(x + sum(v for bit, v in zip(bits, increments) if bit)
                 for bits in product((0, 1), repeat=len(increments)))


def cubes(b, s, origin=0):
    for x in range(origin, origin+b):
        for h in product(range(1-b, b), repeat=s):
            c = vertices(x, h)
            if min(c) >= origin and max(c) < origin+b:
                yield c


def check_count():
    counts = 0
    for s, b in product(range(1, 5), range(1, 8)):
        n = len(list(cubes(b, s)))
        assert n == sum(2**j*comb(s,j)*comb(b,j+1) for j in range(s+1))
        counts += 1
    # Rank three, n=5, m=2. Direct decomposition against lifted masks.
    X, Z, Y = list(cubes(5, 3)), list(cubes(2, 3)), list(cubes(6, 3, -1))
    lost = total = 0
    for bits in range(1, 32):
        A = {i for i in range(5) if bits>>i & 1}
        decomposed = Counter(tuple(i-j for i, j in zip(x, z))
                             for x in X if set(x) <= A for z in Z)
        total += sum(decomposed.values())
        lost += sum(v for y, v in decomposed.items() if min(y) < 0)
        cap = max(sum(all(i+j in A for j in z) for z in Z) for i in range(-1, 5))
        for y in Y:
            count = sum(all(i+j in A for i,j in zip(y,z)) for z in Z)
            assert count <= cap and count == decomposed.pop(y, 0)
        assert not decomposed
    assert lost
    print("Box sizes checked, decompositions, lost without enlargement:", counts, total, lost)


def split():
    # Encode 3D points in a radix larger than any coordinate addition.
    weights = (1, 128, 128**2)
    edge = tuple(12*w for w in weights)
    mid = tuple(5*w for w in weights)
    origin = sum(weights)
    labels = [origin + sum(h) for h in product(*[(0, a, b) for a,b in zip(edge,mid)])]
    rows = [vertices(origin,edge)]
    for bits in product((0,1),repeat=3):
        base = origin + sum(x*h for x,h in zip(bits,mid))
        rows.append(vertices(base,tuple(b-a if x else a for x,a,b in zip(bits,mid,edge))))
    # All 512 integer fine cubes in the unit 3D box, including degeneracies.
    line = list(cubes(2,3))
    fine = [tuple(sum(x*w for x,w in zip(pt,weights)) for pt in zip(*axes))
            for axes in product(line,repeat=3)]
    assert len(fine) == 512
    rng = Random(77219)
    for z in range(128):
        points = {c[0] for c in fine}
        mask = {i: {x for x in points if rng.randrange(128) >= z} for i in labels}
        def hits(row):
            return sum(all(p in mask[l] for l,p in zip(row,c)) for c in fine)
        cap = max(hits((l,)*8) for l in labels)
        losses = [cap-hits(row) for row in rows]
        assert min(losses) >= 0 and losses[0] <= 8*sum(losses[1:])
        if z == 0:
            assert cap == 512 and not any(losses)
            # All outer labels except the far corner remain available. Omitting
            # its branch would falsely predict zero loss at the target.
            mask[rows[0][-1]].clear()
            assert hits(rows[0]) == 0 and hits(rows[-1]) == 0
            assert all(hits(row) == cap for row in rows[1:-1])
    print("3D mask systems, rank-three fine cubes, branches:",128,len(fine),len(rows)-1)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required")
    check_count()
    split()
