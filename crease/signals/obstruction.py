"""Independent finite challenge to single-column signed macro-block calls.

Run with Python 3.10+. No planner imports. Each of the 16 blocks has width
4**j for j>=1. We count calls and setup hinges, not total folding cost.
"""

from functools import cache


def fold(x, h):
    """Fold all right-side material left. Reject any old tip at the hinge."""
    for i in range(1, len(x) - 1):
        if x[i] == h and x[i-1] == x[i+1]:
            raise ValueError(i)
    return [min(i, 2*h-i) for i in x]


def paths(x, hi, depth=0):
    """Enumerate fixed-world integer setups in units of one block."""
    # The exterior rays point left after the first fold.
    lo = max(x[0], x[-1]) if depth else 0
    yield x, lo, hi, depth
    for h in range(lo+1, hi):
        try:
            y = fold(x, h)
        except ValueError:
            continue
        yield from paths(y, h, depth+1)


def columns():
    """For each support, retain its least setup depth."""
    depths = {}
    count = 0
    for x, lo, hi, depth in paths(list(range(17)), 16):
        count += 1
        for c in range(lo, hi):
            mask = sum(1 << i for i in range(16) if min(x[i], x[i+1]) == c)
            assert mask
            depths[mask] = min(depths.get(mask, depth), depth)
    assert (count, len(depths)) == (164, 223)
    print(f'{count} legal setups, {len(depths)} distinct column supports')
    return depths


def challenge(depths):
    full = 0xffff
    negative = sum(1 << i for i in range(16) if i.bit_count() % 2)
    signs = (full ^ negative, negative)
    for sign, a, b in zip(signs, (0x1008, 0x2004), (0x8661, 0x4992)):
        pure = [x for x in depths if not x & ~sign]
        assert (len(pure), max(x.bit_count() for x in pure)) == (31, 6)
        assert a in pure and b in pure and a | b == sign
    assert [depths[x] for x in (full, 0x2004, 0x4992)] == [4, 1, 3]

    # Build the program backwards. A chosen column must agree with all
    # requested signs on its still-uncovered sites. Other writes are free.
    @cache
    def feasible(todo, calls):
        if not todo:
            return 0
        if not calls:
            return float('inf')
        return min(depth + feasible(todo ^ part, calls-1)
                   for mask, depth in depths.items()
                   if (part := mask & todo) and part & negative in (0, part))

    assert feasible(full, 2) == float('inf')
    assert feasible(full, 3) == 8
    print('16 blocks: 4 calls without errors, 3 with overwrites (min 8 setup hinges)')


def naive_path(a, w):
    """Merge shared prefixes, visiting the right quarter first."""
    if w == 4:
        return [a+2, a+1]
    q = w//4
    return [a+2*q, *naive_path(a+q, q), *naive_path(a, q)]


def collision():
    for w in (16, 64):
        x = list(range(w+1))
        for h in naive_path(0, w):
            assert (0 if h == w//2 else max(x[0], x[-1])) < h < max(x)
            try:
                x = fold(x, h)
            except ValueError as exc:
                assert (w, h, exc.args) == (64, 1, (21,))
                print('width 64: old tip from 21 collides at 1')
                break
        else:
            assert w == 16


if __name__ == '__main__':
    challenge(columns())
    collision()
