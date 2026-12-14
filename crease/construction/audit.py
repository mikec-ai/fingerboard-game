"""Two independent checks of the mathematics. Python standard library."""
from functools import lru_cache
from math import isqrt


def audit_rounds(count):
    # Exact unbounded integers. Check levels far beyond executable JS strips.
    d = []
    peak = 0
    for j in range(1, count+1):
        p = 1 << j
        if j == 1:
            d = [1]
            continue
        r = j-1
        assert len(d) == r and 0 < d[0] <= d[-1] < p//2
        assert {x & -x for x in d} == {1 << k for k in range(r)}
        h = 0
        while (2 << h)+h+1 <= r:
            h += 1
        n = 2 << h
        width = p//n
        bins = [[] for _ in range(n)]
        targets = set(d) | {p-x for x in d}
        for x in sorted(targets):
            bins[x//width].append(x)
        assert all(1 <= len(b) <= 3 for b in bins)
        peak = max(peak, max(map(len, bins)))
        steps = isqrt(n-1)+1
        covered = set()
        for v in range(4*steps):
            indices = [2*i*(i-1)+i*v//steps for i in range(1, steps+1)]
            row = [bins[b] for b in indices if b < n]
            # Check the entire box of possible choices, not only the paths used.
            prev = [[0]]+row
            for a, b, c in zip(prev, row, row[1:]):
                assert min(a)+min(c) >= 2*max(b)
            for b in row:
                covered.update(b)
        assert covered == targets
        d = [p//2-x for x in reversed(d[::2])] + [p//2] + [p//2+x for x in d[1::2]]
    print(f"Checked all boxes through level {count}, maximum bin occupancy {peak}.")


def ways(n, sites):
    # n unit panels. Normalize the world after each turn, quotienting reflection.
    @lru_cache(None)
    def solve(x, need):
        if not need:
            return 1
        total = 0
        for h in {x[i] for i in need}:
            hits = {i for i in range(1, n) if x[i] == h and x[i-1] != x[i+1]}
            if not hits or not hits <= need:
                continue
            if len({x[i+1] > h for i in hits}) != 1:
                continue
            total += solve(tuple(abs(y-h) for y in x), need-hits)
        return total
    return solve(tuple(range(n+1)), frozenset(sites))


if __name__ == '__main__':
    assert ways(4, range(1, 4)) == 4
    assert ways(8, range(2, 7)) == 0
    assert ways(8, range(1, 8)) == 64
    assert ways(8, range(1, 6)) == 1
    print("Eight panels, uniform signs. Five interior sites impossible, five at an end possible.")
    audit_rounds(1024)
