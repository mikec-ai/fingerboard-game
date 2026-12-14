"""Try to break pair and tile boundaries by inverting all turns.

This builds forced phases directly. No planner or forward simulation is used.
Run python3 -B challenge-tiles.py alongside inverse.py.
"""
from itertools import product

from inverse import invert


def trial(Q, q, parity, side, m, t, d, extreme, tile=None, pitch=2, trim=4):
    """Return exterior writes and writes to already completed columns."""
    P = pitch * Q
    # Pair finish uses relative axes 2 and 3. A tile uses the single arm.
    delta = 4 if tile is None else max(tile) + 1
    goal = (0, 1) if tile is None else tile
    first = 2 if tile is None else 1
    offsets = [side * 32**i for i in range(t)]
    extent = abs(offsets[-1])
    gaps = []
    for _ in range(d):
        width = extent + sum(gaps) + 1
        gaps.insert(0, 8*width)
    D = 1000 * (extent + sum(gaps) + 1)
    rs = [D*8**i + ((extreme >> i) & 1) * (D//100) for i in range(m)]
    # Force the radii close to both strip ends, or trim the sparse case.
    b = rs[-1] + extent if m else trim * width
    top = b + (rs[-1] if m else 0) + extent + sum(gaps)
    n = Q*(parity + pitch*top + 1)
    center = q + Q*parity + P*b
    axes = [center - first - (2 if m else 1)*delta + P*sum(gaps)//2]

    def align(radii):
        apex = axes[-1]
        for a, z in zip(radii, radii[1:]):
            assert (a+z) % 2 == 0
            axes.append(apex - (a+z)//2)
        axes.append(apex - radii[-1])

    if m:
        align([P*x + delta for x in rs])
    for h in gaps:
        axes.append(axes[-1] - P*h//2)
    align([abs(P*i + delta) for i in offsets])
    phase = [(a, 'R', 'M') for a in axes]
    phase.extend((axes[-1] - first - x, 'R', 'MV'[i % 2]) for i, x in enumerate(goal))
    seen = {}
    for hit in invert(phase):
        assert hit and not seen.keys() & hit.keys()
        seen.update(hit)

    cols = {i: (i-1) % Q + 1 for i in seen}
    starts = [center + P*(r + o + sum(h*i for h, i in zip(gaps, bits)))
              for o in offsets for r in (rs or [0]) for bits in product((0, 1), repeat=d)]
    expected = {x+e: 'VM'[i % 2] for x in starts for i, e in enumerate(goal)}
    actual = {i:z for i, z in seen.items() if cols[i]-q in goal}
    assert actual == expected and len(expected) == len(goal)*len(starts)
    return [i for i in seen if i < 1 or i > n], [i for i in seen if cols[i] >= q and i not in actual]


def pairs():
    count = 0
    ends = ((24, 23), (26, 23), (26, 25), (48, 23), (48, 47))
    for (Q, q), p, side, m, t, d in product(ends, (0, 1), (-1, 1), range(4), range(1, 4), range(1, 4)):
        for ext in range(2**m):
            assert trial(Q, q, p, side, m, t, d, ext) == ([], [])
            count += 1
    # Column 21 leaks into column 24 even in an interior row.
    outside, leaked = trial(24, 21, 1, 1, 1, 1, 1, 0)
    assert not outside and sorted(leaked) == [24, 792]
    # Merging row parities can hit finished columns at a midpoint.
    assert trial(48, 23, 0, 1, 1, 2, 1, 0, pitch=1)[1]
    assert trial(24, 23, 0, 1, 0, 1, 1, 0, trim=0)[0]
    print(count, 'forced pair phases passed and three boundary mutations failed')


def tiles():
    count = 0
    for k in range(3, 9):
        tile = tuple(i + k*i*(i+1)//2 for i in range(k))
        A = tile[-1] + 1
        Q = 64*k*A
        # First admissible start past a guard, and last start before the row end.
        starts = list(range(1 + k*((5*A+1+k-1)//k), Q-tile[-1]+1, k))
        columns = [q+x for q in starts for x in tile]
        assert len(set(columns)) == len(columns) and 0 < min(columns) <= max(columns) <= Q
        for q, p, side, m, t, d in product((starts[0], starts[-1]), (0, 1), (-1, 1),
                                            (0, 2, 3), (1, 3), (1, 3)):
            assert trial(Q, q, p, side, m, t, d, 5, tile) == ([], [])
            count += 1
    # A contiguous triple under the single-arm schedule fails at an equal jump.
    try:
        trial(192, 49, 0, 1, 2, 1, 1, 0, (0, 1, 2))
    except ValueError as error:
        assert 'prior tip' in str(error)
    else:
        raise AssertionError('equal jumps accepted')
    print(count, 'forced tile phases passed, equal-jump control hit an old tip')


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('assertions required')
    pairs()
    tiles()
