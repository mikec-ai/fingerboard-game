"""Independent finite checks of the placement result. Python 3.10+, no packages."""
from collections import Counter
from functools import cache
from itertools import product

if not __debug__:
    raise RuntimeError("Run with assertions enabled")


def alt(n):
    return ("01" * n)[:n]


def layouts(l, s, payload):
    base = alt(3*l - len(payload))
    return tuple(base[:i] + payload + base[i:] for i in (l, 3*l - 4*s))


def windows(w, k):
    return Counter(w[i:i+k] for i in range(len(w)-k+1))


def simulate(n, turns):
    # The examples reflect left onto right about increasing positive hinges.
    # For z outside [-n,2n] the two rays remain outside every later hinge.
    x = {i: i for i in range(-n, 2*n+1)}
    ink = {}
    peak = 1
    for h, sense in turns:
        assert 1 <= h <= n
        hit = [i for i, v in x.items() if v == h]
        assert 1 <= len(hit) <= 2
        for i in hit:
            assert 1 <= i <= n and x[i-1] != x[i+1]
            ink[i] = str(int((x[i-1] < x[i+1]) == bool(sense)))
        x = {i: h + abs(v-h) for i, v in x.items()}
        layers = Counter(min(x[i], x[i+1]) for i in range(-n, 2*n))
        peak = max(peak, max(layers.values()))
    return ink, peak


def compiler(w):
    n = len(w)
    l = n//3
    result = {}
    cost = 0
    for i in range(1, l+1):
        a, b, c = i, i+l, i+2*l
        groups = [[a], [b], [c]] if w[a-1] == w[c-1] else [[b, c]]
        for group in groups:
            row, peak = simulate(n, [(j, int(w[j-1])) for j in group])
            assert peak <= 4
            result.update(row)
            cost += len(group)
    assert ''.join(result[i] for i in range(1, n+1)) == w
    return cost


@cache
def phases(n):
    # All strict height-four phases. The first hinge is in the target.
    # The next either crosses both arms or violates strictness or safety.
    moves = set()
    for c in range(1, n+1):
        for b in (0, 1):
            for d in range(min(c, n-c+1)):
                for e in (0, 1):
                    turns = [(c, b)] + ([(c+d, e)] if d else [])
                    ink, peak = simulate(n, turns)
                    assert peak <= 4
                    mask = sum(1 << (i-1) for i in ink)
                    bits = sum(int(v) << (i-1) for i, v in ink.items())
                    moves.add((mask, bits, len(turns)))
    return moves


def shortest(w):
    target = int(w[::-1], 2)
    moves = [(mask, (bits ^ target) & mask, cost) for mask, bits, cost in phases(len(w))]

    @cache
    def solve(remaining):
        # Work backwards. Earlier wrong ink is allowed at overwritten positions.
        if not remaining:
            return 0
        return min(cost + solve(remaining & ~mask) for mask, wrong, cost in moves
                   if remaining & mask and not remaining & wrong)

    return solve((1 << len(w))-1)


def checks():
    pairs = 0
    compiled = 0
    for s in range(1, 6):
        for l in (4*s, 4*s+1, 8*s):
            for data in product("01", repeat=2*s+1):
                middle, late = layouts(l, s, ''.join(data))
                assert all(windows(middle, k) == windows(late, k) for k in range(1, 2*s+1))
                matches = sum(x == y for x, y in zip(late, alt(3*l)))
                assert matches >= 3*l-4*s
                if s <= 2 or data.count('0') <= 1:
                    assert compiler(middle) == 2*l and compiler(late) == matches
                    compiled += 2
                pairs += 1
    # Uniform window guarantee cannot be extended to the next length.
    first, second = layouts(4, 1, '000')
    assert windows(first, 3)['001'] == 1 and windows(second, 3)['001'] == 0
    solved = 0
    for l in (1, 2, 3):
        n = 3*l
        for data in product('01', repeat=n):
            w = ''.join(data)
            p = shortest(w)
            match = sum(a == b for a, b in zip(w, alt(n)))
            assert max(match, n-match, 2*l) <= p <= compiler(w)
            if w[:2*l] == alt(2*l):
                assert p == match
            solved += 1
        for a in range(n+1):
            w = alt(a) + ''.join(str(1-int(v)) for v in alt(n)[a:])
            assert shortest(w) == max(2*l, a, n-a)
    # The formula for one break cannot simply be applied to arbitrary words.
    assert shortest("000") == 3
    # A hinge cap of two permits more than two turns. Nine turns cover 15
    # sites, whereas the height-four capacity bound alone requires ten.
    ink = {}
    for c, u, v in ((4, 1, 3), (8, 2, 6), (12, 1, 3)):
        row, peak = simulate(15, [(c, 0), (c+u, 0), (c+v, 0)])
        assert peak == 6
        ink.update(row)
    assert set(ink) == set(range(1, 16))
    print(f"{pairs:,} layout pairs, {compiled:,} compiled targets, {solved:,} exact minima.")
    print("All checks passed, including the next-window and height counterexamples.")


if __name__ == '__main__':
    checks()
