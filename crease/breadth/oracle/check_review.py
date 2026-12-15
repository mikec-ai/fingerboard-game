"""Run with python3 -B check_review.py. No dependencies beyond Python 3.

These independent controls exercise fixed binary Oracle.order and physical
readout omissions on all three-bit truth tables. The masks use a small
exhaustive bank, independent of the proof's asymptotic packing scheme.
Separate integer checks cover the scale choice and normalized ratio.
The kernel replay uses verify.sh.
"""
from fractions import Fraction as Q
from itertools import combinations, count, product


def detector(wires, prep, fresh):
    """Emit toggles computing all matches, with wires least significant first."""
    outputs = []
    for code in range(1 << len(wires)):
        p = next(fresh)
        prep.append((p, ()))
        for j, data in enumerate(wires):
            q = next(fresh)
            prep.append((q, (p, data)))
            if not ((code >> j) & 1):
                prep.append((q, (p,)))
            p = q
        outputs.append(p)
    return outputs


def compiled(n, u, delta, cap):
    """Address wires are time, row, lane. Column wires are lane, time."""
    width = n + u + delta
    k = u + delta
    fresh = count(width)
    prep = []
    high = detector(range(u, u + n), prep, fresh)
    low = detector([*range(n + u, width), *range(u)], prep, fresh)
    mask = {}
    for size in range(1, cap + 1):
        for p in combinations(range(1 << k), size):
            mask[p] = next(fresh)
            prep.extend((mask[p], (low[j],)) for j in p)
    budget = (1 << n) * (2*n + 1) + (1 << k) * (2*k + 1) + len(mask) * (1 << k)
    assert len(prep) <= budget
    assert all(t not in s and len(s) == len(set(s)) <= 2 for t, s in prep)
    return prep, high, mask, next(fresh)


def pulse(v, target, controls):
    if all(v >> j & 1 for j in controls):
        return v ^ (1 << target)
    return v


def play(bank, addr, z, reads, skip=-1, clean=True):
    """Return address plus scratch, and output bit. Omissions use list indices."""
    prep, high, mask, output = bank
    v = addr | z << output
    for t, s in prep:
        v = pulse(v, t, s)
    for i, (row, p) in enumerate(reads):
        if i != skip:
            v = pulse(v, output, (high[row], mask[p]))
    if clean:
        for t, s in reversed(prep):
            v = pulse(v, t, s)
    return v % (1 << output), v >> output


def groups(n, u, delta, cap, word):
    """Group using lane_number and low_number arithmetic, independent of wiring."""
    reads = []
    for row in range(1 << n):
        cols = []
        for j in range(1 << (u + delta)):
            offset, lane = divmod(j, 1 << delta)
            sample = row * (1 << u) + offset
            addr = sample + (1 << (u + n)) * lane
            if word >> addr & 1:
                cols.append(j)
        reads.extend((row, tuple(cols[t:t+cap])) for t in range(0, len(cols), cap))
    return reads


def truth_tables():
    good = omissions = 0
    width, cap = 3, 2
    addresses = range(1 << width)
    for delta in range(width + 1):
        for u in range(width - delta + 1):
            n = width - u - delta
            bank = compiled(n, u, delta, cap)
            for word in range(1 << len(addresses)):
                reads = groups(n, u, delta, cap, word)
                for z, addr in product(range(2), addresses):
                    expected = addr, z ^ (word >> addr & 1)
                    assert play(bank, addr, z, reads) == expected
                    good += 1
                for i, (_, p) in enumerate(reads):
                    changed = sum((word >> a & 1) != play(bank, a, 0, reads, skip=i)[1]
                                  for a in addresses)
                    assert changed == len(p) <= cap
                    omissions += 1
    assert (good, omissions) == (40960, 6784)
    print(good, 'complete evaluations and', omissions, 'individual omissions passed.')


def faults():
    bank = compiled(1, 1, 1, 2)
    dup = [(0, (0, 1))] * 2
    assert all(play(bank, a, 0, dup) == (a, 0) for a in range(8))
    for j in range(2):
        assert sum(play(bank, a, 0, dup, skip=j)[1] for a in range(8)) == 2
    assert any(play(bank, a, 0, [], clean=False)[0] != a for a in range(8))

    # Swapping the external lane and time wires retains a bijection, yet gives
    # the wrong table on a single isolated one in lane 1 at time 0.
    prep, high, mask, output = bank
    swap = {0: 2, 2: 0}
    broken = [(t, tuple(swap.get(j, j) for j in s)) for t, s in prep]
    reads = groups(1, 1, 1, 2, 1 << 4)
    assert reads == [(0, (1,))]
    for candidate, wanted in ((bank, 4), ((broken, high, mask, output), 1)):
        assert [a for a in range(8) if play(candidate, a, 0, reads)[1]] == [wanted]
    print('Cancellation, missing cleanup and swapped wire controls passed.')


def periodic():
    # Two independent samples, each uniform over the alternating two-cycle.
    # Their relative phase is shift invariant. A single even-stride phase
    # does not give the marginal mean, while averaging both phases does.
    agree = []
    for a, b in product(range(2), repeat=2):
        x, y = [[(i + phase) % 2 for i in range(16)] for phase in (a, b)]
        equal = {s == t for s, t in zip(x, y)}
        assert len(equal) == 1
        agree.append(equal.pop())
        for lane in (x, y):
            assert sum(lane[::2]) != 4
            assert sum(lane[::2]) + sum(lane[1::2]) == 8
    assert sum(agree) == 2
    print('Independent alternating streams retain the expected invariant phase.')


def scale(width, delta, tile, overhead, b, c):
    """Evaluate the full scale expression with maximal affordable integer charge."""
    u = 3 * width.bit_length()
    k = u + delta
    n = width - k
    s = width - 3*k
    size = 1 << width
    rows = 1 << n
    columns = 1 << k
    assert min(s - overhead, n) > 0 and tile <= 1 << u and 1 <= s*c <= int(c*width)
    masks = columns * ((1 << (s+1)) - 1) + columns
    assert masks * columns == 2 * rows
    # If S = L instead, the mask term alone would exceed the target.
    assert 2 * columns**2 * (1 << (width+1)) * width > size * b
    prep = rows * (2*n + 1) + columns * (2*k + 1) + masks * columns
    charge = int(size * b)
    reads = charge // (s - overhead + 1) + rows * (1 + 2*tile)
    return Q((2*prep + reads) * width, size)


def ratio():
    """Compare normalized charges for a fair lane plus d-1 constant ones."""
    for delta in range(13):
        d = 1 << delta
        c = d - Q(1, 2)
        terms = [(1, Q(1, 2) / c)] + [(0, 1 / c)] * (d - 1)
        local = Q(sum(max(pair) for pair in terms), d)
        pooled = Q(max(map(sum, zip(*terms))), d)
        assert pooled == Q(1, d) and local / pooled == 2 - Q(1, 2*d - 1)
        for j in range(13):
            width = 2 * (delta + j)
            side = d * (1 << j)
            assert (1 << width) == side**2 == d * (1 << j) * side
            assert (1 << (width - delta)) == (1 << j) * side
    print('Exact price and common size arithmetic passed on 169 dyadic pairs.')


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('Enable assertions by running Python without -O.')
    truth_tables()
    faults()
    periodic()
    ratio()
    for width in [127, 255, 511, 1023, 2047, 4095, 8191]:
        upper = scale(width, 2, 16, 8, Q(1, 2), Q(3, 4))
        print('width', width, 'upper', float(upper))
