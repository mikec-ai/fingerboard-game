"""Referee check of allfold.py at 345f0e3. Pass its containing directory.

Locate the first possible proof-policy minority packet under ideal memory.
Use real Python words at reduced settings and one compressed interval at scale.
"""
from dataclasses import dataclass
from hashlib import sha256
from math import isqrt
from pathlib import Path
import sys


DIGEST = 'd02b23a771321c412e3fbf70fc94992563ddea265510dee685567d974250be21'


def necessary(length_bits, depth):
    # At any node either lane has N <= floor(n/6) eligible sites.
    # d pairings give <= ceil(N/C**d) positions. Additional concentrations
    # cannot enlarge an interval. Same-side retained points double in distance
    # from the pivot going outwards. Strict jumps start at least 1, 2.
    r = length_bits.bit_length() ** 2
    diameter = 3 << (r - 3)
    return 6 * length_bits ** (4 * depth) * diameter + 6


def first_possible(depth):
    # Below L=8 the capped L>=2 and s<4 imply P=0 and no positive depth.
    for L in range(8, 128):
        first = max(1 << L, necessary(L, depth))
        if first < 1 << (L + 1):
            return L, first
    raise AssertionError('increase scan bound')


@dataclass(frozen=True)
class Run:
    """Contiguous one bits in [lo,hi). Only used on the constructed witness."""
    lo: int
    hi: int

    def bit_length(self):
        return self.hi if self.hi > self.lo else 0

    def bit_count(self):
        return max(0, self.hi - self.lo)

    def __rshift__(self, k):
        return Run(max(0, self.lo - k), max(0, self.hi - k))

    def __lshift__(self, k):
        return Run(self.lo + k, self.hi + k)

    def __and__(self, other):
        return Run(max(self.lo, other.lo), min(self.hi, other.hi))

    def __xor__(self, prefix):
        assert prefix.lo == self.lo and self.lo < prefix.hi <= self.hi
        return Run(prefix.hi, self.hi)


def load(folder):
    src = (folder / 'allfold.py').read_bytes()
    assert sha256(src).hexdigest() == DIGEST, 'requires allfold.py from 345f0e3'
    raw, small = {}, {'Run': Run}
    exec(compile(src, 'allfold.py', 'exec'), raw)
    # Keep the frozen control flow of localize and fan. Translate only the
    # dense prefix masks and the lowest-bit index to run-length operations.
    text = src.decode().split('def wide_fan')[0]
    for before, after in [
        ('(1 << width) - 1', 'Run(0, width)'),
        ('(1 << (high - low)) - 1', 'Run(0, high - low)'),
        ('(1 << (mid + 1)) - 1', 'Run(0, mid + 1)'),
        ('(bits & -bits).bit_length() - 1', 'bits.lo'),
    ]:
        assert text.count(before) == 1
        text = text.replace(before, after)
    exec(compile(text, 'contiguous-runs', 'exec'), small)
    return raw, small


def crossings(prefix, hinge):
    # Reverse each reflection graph. Passing through an earlier hinge meets
    # an old tip, since the earlier turn had a straight material preimage.
    sites = {hinge: 1}
    for p, side, _ in reversed(prefix):
        if p in sites:
            raise ValueError('old tip')
        keep = {y: slope for y, slope in sites.items() if (y < p) == (side == 'R')}
        sites = keep | {2 * p - y: -slope for y, slope in keep.items()}
    return sites


def replay_batch(n, phase, requested):
    writes = set()
    fixed = set()
    for k, (h, _, face) in enumerate(phase):
        hit = crossings(phase[:k], h)
        assert hit and min(hit) >= 1 and max(hit) <= n and writes.isdisjoint(hit)
        writes.update(hit)
        for x, slope in hit.items():
            if x % 3 == 2:
                assert (face == 'V') == (slope > 0)
                fixed.add(x)
    assert fixed == requested
    # Replace the final jump with the preceding jump, making equality.
    bad_h = 2 * phase[-2][0] - phase[-3][0]
    try:
        crossings(phase[:-1], bad_h)
    except ValueError as err:
        assert str(err) == 'old tip'
    else:
        raise AssertionError('missed planted contact')
    return len(writes)


def witness(raw, small, C, r, filled, depth=1, *, exact=False):
    # V at 2+6i for 3w <= i < (3+filled)w. All remaining marks are M.
    span = 3 << (r - 3)
    N = C**depth * span + 1
    n = 6 * N
    w = (N + C - 1) // C
    S = Run(3 * w, (3 + filled) * w)
    m = S.bit_count()
    L = n.bit_length() - 1
    s = L.bit_length()
    assert S.lo >= 2 * w + 1 and S.hi <= N - 2 * w - 1
    assert 2 * m < N <= m * L**2 and m >= r * (1 << depth)
    if exact:
        assert C == L**4 and r == s**2
        P = L - L // isqrt(s)
        assert depth == raw['cube_depth'](N, m, P)
        k = 1 << depth
        assert N**k <= m**k << P and N**(2*k) > m**(2*k) << P
        assert first_possible(depth) == (L, n)
    start, base, gaps = small['localize'](S, N, depth, C, s)
    selected, side = small['fan'](base)
    assert start == S.lo and base == Run(0, span + 1)
    assert gaps == [8 * (C**j * span + 1) for j in reversed(range(depth))]
    assert selected == [0, 1] + [3 << j for j in range(r - 2)] and side == -1
    # For a positive offset, the L phase writes the right arm forward.
    B = 1 + 6 * start
    offsets = [1 + 6 * j for j in selected]
    phase = raw['packet'](B, [6 * g for g in gaps], offsets, side, 'V')
    points = {start + j for j in selected}
    for g in gaps:
        points |= {i + g for i in points}
    assert len(points) == r << depth and min(points) >= S.lo and max(points) < S.hi
    count = replay_batch(n, phase, {2 + 6 * i for i in points})
    assert count == (1 << (depth + 1)) - 1 + 2 * len(points)
    if exact:
        print('Compressed first batch', n, 'turns', len(phase), 'requests', len(points),
              'writes', count, 'first three hinges', [p[0] for p in phase[:3]])
        return

    # At smaller settings compare every step with the untouched integer code.
    bits = ((1 << m) - 1) << S.lo
    loc = raw['localize'](bits, N, depth, C, s)
    assert loc == (start, (1 << (span + 1)) - 1, gaps)
    assert raw['fan'](loc[1]) == (selected, side)
    letters = bytearray(b'M' * n)
    letters[1 + 6 * S.lo:1 + 6 * S.hi:6] = b'V' * m
    word = letters.decode()
    for length in (n - 1, n):
        st = {}
        emitted = raw['compile_word'](word[:length], policy='cube',
                                      cells=C, tails=r, depth=depth, stats=st)
        assert (st['batches'] > 0) == (length == n)
        if length == n:
            assert emitted[N.bit_count()] == phase  # follows the majority phases
        raw['compile_word'](word[:length], policy='proof', stats=st)
        assert st['batches'] == 0


def padded_origin(raw):
    # First match at +576. A subsequent negative shift extends the search
    # interval one position left, but the surviving *point* has local index 0.
    N = 24 * 72
    S = {72*j + i for i in (0, 34, 35) for j in (3, 11)}
    S.update(72*j + 1 for j in range(14, 19))
    bits = sum(1 << i for i in S)
    start, mask, gaps = raw['localize'](bits, N, 1, 24, 4)
    assert start == 216 and gaps == [576]
    assert raw['localize'](mask, 72, 1, 24, 4) == (-1, 2, [34])
    assert raw['localize'](bits, N, 2, 24, 4) == (215, 2, [576, 34])
    word = ['M'] * (6*N)
    for i in S:
        word[1 + 6*i] = 'V'
    st = {}
    phases = raw['compile_word'](''.join(word), policy='cube', depth=2,
                                 cells=24, tails=1, stats=st)
    assert st['batches'] == st['forward'] == 1
    phase = phases[N.bit_count()]
    assert [p[0] for p in phase] == [3130, 1402, 1300, 1298]
    points = {216 + i + j for i in (0, 576) for j in (0, 34)}
    assert points <= S and not {x + 1 for x in points} <= S
    # In this single-tail case, equating the last two jumps also strikes a tip.
    replay_batch(6*N, phase, {2 + 6*i for i in points})


def main(folder):
    if not __debug__:
        raise SystemExit('Run without -O')
    raw, small = load(folder)
    assert first_possible(1) == (60, 2003859941621760006)
    assert first_possible(2)[0] == 103
    for r in range(3, 9):
        witness(raw, small, 512, r, 64)
    witness(raw, small, 64, 5, 21, depth=2)
    print('Seven scaled comparisons passed at the width threshold and one mark below')
    padded_origin(raw)
    witness(raw, small, 60**4, 36, 32768, exact=True)
    witness(raw, small, 103**4, 49, 131072, depth=2, exact=True)


if __name__ == '__main__':
    main(Path(sys.argv[1]))
