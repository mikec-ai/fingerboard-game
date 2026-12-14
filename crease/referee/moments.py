"""Exact conditional-moment selector for symmetric pairs, using only integers."""
from math import lcm


def _add(planes, level, mask):
    """Add 2**level at every set position. Carries stay at the same site."""
    while mask:
        if level >= len(planes):
            planes.extend([0] * (level + 1 - len(planes)))
        old = planes[level]
        planes[level] ^= mask
        mask &= old
        level += 1


def _multiply(x, y):
    """Coordinatewise product of bit-sliced nonnegative integers."""
    result = []
    for i, a in enumerate(x):
        for j, b in enumerate(y):
            _add(result, i + j, a & b)
    return result


def _moment(bits, widths):
    # A(c) in units of 1 / (len(widths) * denominator). Zero radius counts
    # here, even though it is forbidden in the selection step.
    denominator = lcm(*(w*w for w in widths))
    out = []
    for w in widths:
        unit = denominator // (w*w)
        for r in range(w):
            support = (bits >> r) & (bits << r)
            weight = unit * (w if not r else 2*(w-r))
            while weight:
                one = weight & -weight
                _add(out, one.bit_length() - 1, support)
                weight -= one
    return out


def choose(points: set[int], N: int, widths: list[int], k: int, ratio: int):
    """Pick k distinct widths and return sorted radii and every surviving center.

    Width spacing is the caller's responsibility. Radii start at ceil(w/ratio).
    A tie prefers the smaller width, then radius. A greedy dead end returns
    None and makes no claim that a different choice would fail.
    """
    if (N <= 0 or k < 1 or ratio < 2 or len(set(widths)) != len(widths)
            or any(w <= 0 for w in widths) or any(x < 0 or x >= N for x in points)):
        raise ValueError('invalid domain or scales')
    if not points or k > len(widths):
        return None
    cells = bytearray((N + 7)//8)
    for x in points:
        cells[x//8] |= 1 << (x % 8)
    bits = int.from_bytes(cells, 'little')
    live = (1 << N) - 1
    # Powers stay fixed during selection. Only live centers and available
    # scales change. A**0 has value 1 on the full domain, including holes.
    powers = [[live]]
    if k > 1:
        A = _moment(bits, widths)
        powers.append(A)
        while len(powers) < k:
            powers.append(_multiply(powers[-1], A))
    scales = sorted(widths)
    radii = []
    for power in reversed(powers):
        best = 0
        for w in scales:
            for r in range((w + ratio - 1)//ratio, w):
                support = live & (bits >> r) & (bits << r)
                if not support:
                    continue
                score = sum((support & mask).bit_count() << j
                            for j, mask in enumerate(power))
                if score > best:
                    best, winner, radius, keep = score, w, r, support
        if best == 0:
            return None
        live = keep
        scales.remove(winner)
        radii.append(radius)
    packed = live.to_bytes(len(cells), 'little')
    return sorted(radii), {x for x in range(N) if packed[x//8] >> (x % 8) & 1}


def _reference(points, n, widths, k, ratio):
    """Slow check by literal ordered draws, without triangular weights."""
    from fractions import Fraction

    def matches(c, r):
        return c-r in points and c+r in points

    live = set(range(n))
    values = [sum(Fraction(sum(matches(c, abs(i-j)) for i in range(w)
                               for j in range(w)), len(widths)*w*w)
                  for w in widths) for c in range(n)]
    selected = {}
    for j in range(k):
        options = []
        for w in widths:
            if w in selected:
                continue
            for r in range(w):
                if r * ratio >= w:
                    score = sum(values[c]**(k-j-1) for c in live if matches(c, r))
                    options.append((score, -w, -r))
        top, neg_w, neg_r = max(options)
        if not top:
            return None
        selected[-neg_w] = -neg_r
        live = {c for c in live if matches(c, -neg_r)}
    return sorted(selected.values()), live


def check():
    if not __debug__:
        raise SystemExit('enable assertions')
    # The scales below stress arithmetic and tie breaking only. They need
    # not have the separation required for a subsequent fold construction.
    for pattern in range(1 << 9):
        points = {j for j in range(9) if pattern >> j & 1}
        for k in (1, 2, 3):
            args = (points, 9, [7, 2, 4], k, 2)
            assert choose(*args) == _reference(*args), args
    print('1536 choices agree with literal ordered draws')

    # Maximizing the first center count gives r=19 and then no continuation.
    points = {512+x for x in (1, 2, 17, 19, 35, 39, 40)}
    active = {r: {x+r for x in points if x+2*r in points}
              for r in [1, *range(16, 128)]}
    assert {r: c for r, c in active.items() if c} == {1: {530}, 17: {530}, 19: {532, 533}}
    assert choose(points, 8192, [2, 128], 2, 8) == ([1, 17], {530})
    print('A hole at 530 survives radii 1 and 17. Radius 19 alone loses it.')

    for n, lo, hi, widths, rs in (
        (2048, 500, 1500, [12, 108, 972], [4, 36, 324]),
        (16384, 4096, 12288, [96, 864, 7776], [32, 288, 2592]),
    ):
        result = choose(set(range(lo, hi)), n, widths, 3, 3)
        assert result == (rs, set(range(lo + max(rs), hi - max(rs))))
        print('length', n, 'radii', rs, 'centers', len(result[1]))


if __name__ == '__main__':
    check()
