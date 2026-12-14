"""Exhaust a tiny input space and challenge the proof checker independently."""

from functools import lru_cache
from itertools import product
import json
import lzma
import numpy as np
from solve import reduction
from verify import possibilities, upper, lower


def minimum(sets, required, partition=False):
    @lru_cache(None)
    def best(left):
        if not left:
            return 0
        first = left & -left
        candidate = (
            1 + best(left & ~x)
            for x in sets
            if x & first and (not partition or (left & x) == x)
        )
        return min(candidate, default=99)

    return best(required)


def exhaustive():
    rectangles = {
        sum(
            1 << (3 * i + j)
            for i in range(3)
            for j in range(3)
            if r >> i & 1 and c >> j & 1
        )
        for r, c in product(range(1, 8), repeat=2)
    }
    cases = 0
    loss_overlap = loss_wildcard = 0
    firstp = firstw = None
    for a in product((-1, 0, 1), repeat=9):
        demand = sum(1 << i for i, x in enumerate(a) if x == 1)
        zero = sum(1 << i for i, x in enumerate(a) if x == 0)
        legal = {x & demand for x in rectangles if not x & zero}
        optimum = minimum(legal, demand)
        cases += 1
        if not demand:
            assert optimum == 0
            continue
        mat = np.array(a).reshape(3, 3)
        pts, rect, reduced, _ = reduction(mat)
        req = (1 << len(pts)) - 1
        cols = {sum(int(x) << i for i, x in enumerate(col)) for col in reduced.T}
        assert set(possibilities(mat.tolist(), pts)) == cols
        assert minimum(cols, req) == optimum
        if minimum(legal, demand, True) > optimum:
            loss_overlap += 1
            firstp = firstp or a
        if minimum({x for x in rectangles if x & demand == x}, demand) > optimum:
            loss_wildcard += 1
            firstw = firstw or a
    print(
        "3x3 matrices, overlap losses, wildcard losses",
        cases,
        loss_overlap,
        loss_wildcard,
    )
    print("First witnesses", firstp, firstw)


def corrupt():
    from package import matrices

    a = matrices()["17x18_001.lp"]
    import zipfile

    with zipfile.ZipFile("evidence.zip") as z:
        obj = json.loads(lzma.decompress(z.read("17x18_001.json.xz")))

    def reject(test):
        try:
            test()
        except AssertionError:
            return
        raise AssertionError("accepted damaged certificate")

    act = obj["activations"]
    p = obj["points"]
    tree = obj["tree"]
    upper(a, act)
    lower(a, p, tree, len(act) - 1)
    reject(lambda: upper(a, act[1:]))
    reject(lambda: upper(a, [[1, 4]] + act[1:]))
    reject(lambda: lower(a, p, [tree[0]], len(act) - 1))
    reject(lambda: lower(a, p, [tree[0], tree[1], []], len(act) - 1))
    reject(lambda: lower(a, p, tree, len(act)))
    leaf = tree
    while len(leaf) > 1:
        leaf = leaf[2][0][1]
    leaf[0] = [0] * len(p)
    reject(lambda: lower(a, p, tree, len(act) - 1))
    print("Six damaged certificates rejected")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    exhaustive()
    corrupt()
