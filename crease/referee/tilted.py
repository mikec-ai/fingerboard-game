"""Select symmetric pairs with fresh (S) and reusable (R) endpoints."""
from math import lcm
from moments import _add, _multiply


def _pack(points, n):
    cells = bytearray((n + 7)//8)
    for x in points:
        cells[x//8] |= 1 << (x % 8)
    return int.from_bytes(cells, 'little')


def _hits(s, a, r):
    """Partition centers with both endpoints in S or R by fresh count."""
    valid = (a >> r) & (a << r)
    x, y = s >> r, s << r
    return valid & ~(x | y), valid & (x ^ y), x & y


def _times(poly, factor):
    out = [[] for _ in range(len(poly) + 2)]
    for i, p in enumerate(poly):
        for j, q in enumerate(factor):
            for bit, mask in enumerate(_multiply(p, q)):
                _add(out[i + j], bit, mask)
    return out


def _powers(s, a, all_sites, widths, k):
    powers = [[[all_sites]]]  # constant 1 on every center
    if k == 1:
        return powers
    unit = lcm(*(w*w for w in widths))
    factor = [[], [], []]
    for w in widths:
        for r in range(w):
            v = unit // (w*w) * (w if not r else 2*(w-r))
            buckets = _hits(s, a, r)
            while v:
                bit = (v & -v).bit_length() - 1
                for p, mask in zip(factor, buckets):
                    _add(p, bit, mask)
                v &= v-1
    powers.append(factor)
    while len(powers) < k:
        powers.append(_times(powers[-1], factor))
    return powers


def _prices(poly, live, j, limit):
    """For each possible hit count u on the next draw, form one vector.

    At a live center with t fresh endpoints, sum coefficients of degree
    from j-t-u through limit-t-u in the remaining power.
    """
    prices = [[], [], []]
    for u in range(3):
        for t, sites in enumerate(live):
            need = j-t-u
            for degree, coeff in enumerate(poly):
                if need <= degree <= limit-t-u:
                    for bit, mask in enumerate(coeff):
                        _add(prices[u], bit, mask & sites)
    return prices


def choose_colored(S, R, N, widths, k, ratio, j, *, exact=False, stopped=False):
    """Return sorted radii and every valid center with >=j fresh endpoints.

    Use stopped=True for j or j+1, exact=True for j only. A greedy dead
    end returns None.
    Width spacing and subsequent choice of disjoint translates belong to
    the caller. Prefer the smallest width and radius on a score tie.
    """
    if (exact and stopped) or not 0 <= j <= 2*k:
        raise ValueError('invalid target count or mode')
    return _select(S, R, N, widths, k, ratio, j, j if exact else j+1 if stopped else 2*k, False)


def choose_stopped(S, R, N, widths, K, ratio, j):
    """Choose the best provisional length in 1..K for target counts j and j+1."""
    return _select(S, R, N, widths, K, ratio, j, j+1, True)


def _select(S, R, N, widths, k, ratio, j, limit, optimize):
    if (N <= 0 or k < 1 or ratio < 2 or not 0 <= j <= 2*k or S & R
            or len(set(widths)) != len(widths) or any(w <= 0 for w in widths)
            or any(x < 0 or x >= N for x in S | R)):
        raise ValueError('invalid domain, colors, scales or target count')
    if not (S or R) or k > len(widths):
        return None
    s = _pack(S, N)
    a = s | _pack(R, N)
    live = [(1 << N) - 1]
    scales = sorted(widths)
    radii = []
    powers = _powers(s, a, live[0], widths, k + int(optimize))
    if optimize:
        denom = len(widths) * lcm(*(w*w for w in widths))
        # Multiply every score to denominator denom**k before comparing.
        def value(i):
            count = sum(mask.bit_count() << bit for p in powers[i][j:limit+1]
                        for bit, mask in enumerate(p))
            return count * denom**(k-i)
        length = max(range(1, k+1), key=value)
        powers = powers[:length]
    for poly in reversed(powers):
        prices = _prices(poly, live, j, limit)
        best = 0
        for w in scales:
            for r in range((w + ratio - 1)//ratio, w):
                buckets = _hits(s, a, r)
                score = sum((h & mask).bit_count() << bit
                            for h, p in zip(buckets, prices) if h
                            for bit, mask in enumerate(p))
                if score > best:
                    best, winner, radius, keep = score, w, r, buckets
        if best == 0:
            return None
        radii.append(radius)
        scales.remove(winner)
        nxt = [0] * (len(live) + 2)
        for t, centers in enumerate(live):
            for u, hits in enumerate(keep):
                nxt[t+u] |= centers & hits
        live = nxt
    result = sum(live[j:limit+1])
    packed = result.to_bytes((N + 7)//8, 'little')
    return sorted(radii), {x for x in range(N) if packed[x//8] >> (x % 8) & 1}


def _literal(S, R, n, j, limit, optimize=False):
    """Directly enumerate all one- and two-draw tuples, widths 2 and 4."""
    from collections import Counter
    from itertools import product

    mass = Counter()
    for w in (2, 4):
        for i, h in product(range(w), repeat=2):
            mass[abs(i-h)] += 16//(w*w)
    assert sum(mass.values()) == 32
    def success(rs):
        result = set()
        for c in range(n):
            sites = [x for r in rs for x in (c+r, c-r)]
            if all(x in S or x in R for x in sites):
                if j <= sum(x in S for x in sites) <= limit:
                    result.add(c)
        return result
    sizes = {(r,): len(success([r])) for r in mass}
    sizes.update({p: len(success(p)) for p in product(mass, repeat=2)})
    length = 2
    if optimize:
        one = sum(mass[r]*sizes[r,] for r in mass) * 32
        two = sum(mass[r]*mass[t]*sizes[r, t] for r in mass for t in mass)
        if one >= two:
            length = 1
    first = max((1, 2, 3), key=lambda r: sizes[r,] if length == 1 else
                sum(mass[t]*sizes[r, t] for t in mass))
    rs = [first]
    if length == 2:
        rs.append(max((2, 3) if first == 1 else (1,), key=lambda t: sizes[first, t]))
    centers = success(rs)
    return (sorted(rs), centers) if centers else None


def check():
    from collections import Counter
    from itertools import product
    if not __debug__:
        raise SystemExit('enable assertions')
    for word in product('SR.', repeat=5):
        S = {i for i, x in enumerate(word) if x == 'S'}
        R = {i for i, x in enumerate(word) if x == 'R'}
        args = S, R, 5, [4, 2], 2, 2, 2
        for limit in (2, 3, 4):
            got = choose_colored(*args, exact=limit == 2, stopped=limit == 3)
            assert got == _literal(S, R, 5, 2, limit), word
        assert choose_stopped(*args) == _literal(S, R, 5, 2, 3, True), word
    print('972 selections match unrestricted tuple enumeration')
    # Repeating radius one would address four active endpoints counted with
    # multiplicity. Radius two has no valid pair, so the legal trial fails.
    assert choose_colored({0, 2}, set(), 5, [2, 4], 2, 2, 4) is None
    for n, lo, hi, widths, radii, counts in (
        (2048, 500, 1500, [2, 32, 512], [1, 23, 257], {4: 172, 5: 53}),
        (16384, 1000, 15384, [2, 32, 512, 8192], [1, 28, 339, 4179],
         {5: 1708, 6: 1174, 7: 319}),
    ):
        S = {x for x in range(lo, hi) if (x*x + 41*x + 12) % 113 < 63}
        R = set(range(lo, hi)) - S
        j = len(widths) + 1
        rs, live = choose_colored(S, R, n, widths, len(widths), 2, j)
        assert rs == radii and all(y >= 8*x for x, y in zip(rs, rs[1:]))
        fresh = {c: sum((c+r in S) + (c-r in S) for r in rs)
                 for c in range(lo+rs[-1], hi-rs[-1])}
        assert live == {c for c in fresh if fresh[c] >= j}
        assert Counter(fresh[c] for c in live) == counts
        print('length', n, 'radii', rs, 'active count histogram', counts)


if __name__ == '__main__':
    check()
