"""Exact finite controls for Packing.lean. Standard Python 3, no external data."""
from collections import Counter
from functools import lru_cache
from itertools import combinations


def subsets(points):
    for n in range(len(points) + 1):
        yield from combinations(points, n)


def spaced(xs, width):
    return all(y - x >= width for x, y in zip(xs, xs[1:]))


@lru_cache(maxsize=120000)
def optimal(xs, width):
    # All subsets of points, no greedy decisions or bound used for pruning.
    return max(len(ys) for ys in subsets(xs)
               if all(abs(x-y) >= width for x, y in combinations(ys, 2)))


def schedule(xs, width):
    out = []
    for x in xs:
        if not out or out[-1] + width <= x:
            out.append(x)
    return tuple(out)


def eligible(xs, d, b):
    return tuple(x for x in xs if any(d <= x-u <= b for u in xs)
                 and any(d <= v-x <= b for v in xs))


def verify():
    rows = Counter()
    first = {}
    for length, d in [(12, 1), (17, 2)]:
        for xs in subsets(tuple(range(length))):
            if not xs or not spaced(xs, d):
                continue
            rows['sets'] += 1
            for B in [3, 4, 5, 8]:
                b = B*d
                q = optimal(xs, b)
                f = eligible(xs, d, b)
                assert len(xs) <= len(f) + 2*q
                parents = len({x//b for x in xs})
                assert q <= parents <= 2*q
                for K in [2, 3, 5]:
                    width = (K-1)*b
                    best = optimal(f, width)
                    greedy = schedule(f, width)
                    assert len(greedy) == best
                    mod = Counter(x//d % (K*B) for x in f)
                    grid = max(mod.values(), default=0)
                    assert len(f) <= K*B*grid
                    for r in mod:
                        assert spaced(tuple(x for x in f if x//d % (K*B) == r), width)
                    rows['tests'] += 1
                    rows['nonempty'] += bool(f)
                    rows['greedy_gain'] += best > grid
                    rows['multisite'] += best > 1
                    if 4*q <= len(xs):
                        rows['rich4'] += 1
                        rows['rich8'] += 8*q <= len(xs)
                        rows['rich_gain'] += best > grid
                        rows['rich_multi'] += best > 1
                        rows['grid_gate'] += 4*parents <= len(xs)
                        assert len(xs) <= 2*K*B*grid
                        if best > grid:
                            first.setdefault('gain', (xs, d, B, K, f, greedy, grid))
                        # A tempting but invalid shorter modulus.
                        reduced = (K-1)*B
                        if any((x//d-y//d) % reduced == 0 and y-x < width
                               for x, y in combinations(f, 2)):
                            rows['short_mod_failure'] += 1
                            first.setdefault('short', (xs, d, B, K, f, greedy))
    # Without the fine spacing assumption even 4Q = N need not suffice.
    xs = (0, 1, 2, 3)
    assert 4*optimal(xs, 16) == len(xs) and not eligible(xs, 4, 16)
    # Without richness, a single b-separated packing unit can have no interior.
    assert not eligible((0, 1), 1, 4) and optimal((0, 1), 4) == 1
    assert rows['rich_gain'] and rows['short_mod_failure']
    print(dict(sorted(rows.items())))
    print(first)


def structured():
    # Triple avoidance at tolerance 1/6. Distances measured in units of 1/4^8.
    xs = (0,)
    for j in range(8):
        xs += tuple(x + 4**j for x in xs)
    assert all(2*min(y-x, z-y) <= max(y-x, z-y)
               for x, y, z in combinations(xs, 3))
    B, K = 64, 19
    f = eligible(xs, 1, B)
    width = (K-1)*B
    hits = schedule(f, width)
    fine = max(Counter(x % (K*B) for x in f).values())
    # Occupied cells give upper bounds matching both schedules.
    assert len({x//B for x in xs}) == len(schedule(xs, B)) == 32
    assert len({x//1024 for x in f}) == len(hits) == 8
    assert fine == 3 and len(f) == 224 and spaced(hits, width)
    print("structured", len(xs), len(f), fine, len(hits))


if __name__ == '__main__':
    verify()
    structured()
