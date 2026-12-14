"""Reference compiler for Study 018. Optimize turn count asymptotically.

This deliberately slow implementation spells out the mathematical search.
Use trials() for the theorem policy. The audit also runs the identical
assembly path with separately named small parameters.
"""
from collections import Counter
from dataclasses import dataclass
from math import isqrt
from credit import select


def ceildiv(a, b):
    return -(-a // b)


def shortest(points, cells):
    """A single pairing. Always store the smaller endpoint as the base."""
    xs = sorted(points)
    k = ceildiv(len(xs), cells)
    width, i = min((x - xs[i] + 1, i) for i, x in enumerate(xs[k-1:]))
    group = xs[i:i+k]
    freq = Counter(y-x for x in group for y in xs if abs(y-x) >= 8*width)
    if not freq:
        return None
    shift = max(freq, key=lambda h: (freq[h], -abs(h), h))
    return abs(shift), {min(x, x+shift) for x in group if x+shift in points}


def fan(points):
    """Return direction and lane indices in order of increasing distance."""
    xs = sorted(points)
    below, above = [], []
    while len(xs) > 1:
        mid = (xs[0] + xs[-1]) // 2
        cut = next(i for i, x in enumerate(xs) if x > mid)
        if 2*cut >= len(xs):
            above.append(xs[-1])
            xs = xs[:cut]
        else:
            below.append(xs[0])
            xs = xs[cut:]
    sign, discarded = (1, below) if len(below) >= len(above) else (-1, above)
    previous = 0
    for x in reversed(discarded):
        jump = abs(x-xs[-1])
        if jump > previous:
            previous = jump
            xs.append(x)
    return sign, xs


@dataclass(frozen=True)
class Trial:
    widths: tuple
    k: int
    ratio: int
    new: int
    depth: int
    cells: int
    tails: int
    J: int = 0  # zero selects the fixed-size comparison


def trials(N, missing, reusable, L, s):
    """Finite integer choices for the asymptotic proof. No logarithm rounding."""
    P = L - L // isqrt(s)
    C = L**4
    J = isqrt(isqrt(isqrt(s)))
    if J >= 2 and missing*J >= N:
        t = J**7
        # tau = ((1+1/J)N - |R|) / |S| as an integer ratio.
        a, b = (J+1)*N - J*reusable, J*missing
        def fits(j, d):
            return (256*J**6 * a**j)**(1 << d) <= (b**j)**(1 << d) << P
        if t >= 8 and fits(J, 1):
            d = 1
            while d < s and fits(J, d+1):
                d += 1
            j = max(x for x in range(J, 2*J) if fits(x, d))
            widths = tuple(N // t**(2*i) for i in range(1, t+1))
            if widths[-1] >= t:
                yield Trial(widths, 0, t, j, d, C, s*s, J)
        return
    d = 0
    while d < s and N**(2 << d) <= missing**(2 << d) << P:
        d += 1
    if d:
        yield Trial((), 0, 1, 1, d, C, s*s)


def assemble(first, face, radii, gaps, sign, xs):
    """All translations have identical signs. Return world turns and sites."""
    offsets = [6*abs(x-xs[0]) + (2 if sign == 1 else 1) for x in xs]
    H = first + 6*xs[0] + (2 if sign == 1 else -1) + 3*sum(gaps)
    R = [6*r for r in radii]
    side = 'R' if sign == 1 else 'L'
    pivots = [H]
    if R:
        pivots.extend(H - sign*((a+b)//2) for a,b in zip(R, R[1:]))
        pivots.append(H - sign*R[-1])
    for gap in gaps:
        pivots.append(pivots[-1] - sign*3*gap)
    phase = [(h, side, 'M') for h in pivots]
    phase.extend((pivots[-1]-sign*t, side, face) for t in offsets)
    translations = set(xs)
    for h in gaps:
        translations |= {b+h for b in translations}
    shifts = {0} if not radii else set(radii) | {-r for r in radii}
    hits = {b+r for b in translations for r in shifts}
    assert len(hits) == len(xs)*(1 << len(gaps))*len(shifts)
    return phase, hits


def batch(S, R, N, first, face, t):
    """Try one configuration. A failed finite trial is safe to skip."""
    if not S:
        return None
    if t.J or t.k:
        if t.J:
            picked = select(S, R, N, t.widths, t.ratio, t.J, t.new)
        else:
            from tilted import choose_colored
            picked = choose_colored(S, R, N, t.widths, t.k, t.ratio, t.new)
        if not picked:
            return None
        radii, points = picked
        if not points or any(y < 8*x for x,y in zip(radii, radii[1:])):
            return None
        width = ceildiv(N, t.cells)
        bins = Counter(x//width for x in points)
        best = max(bins, key=lambda b: (bins[b], -b))
        points = {x for x in points if x//width == best}
    else:
        radii, points = [], S
    gaps = []
    for _ in range(t.depth):
        pair = shortest(points, t.cells)
        if not pair:
            return None
        h, points = pair
        gaps.append(h)
    sign, xs = fan(points)
    if len(xs) < t.tails:
        return None
    T = 6*abs(xs[-1]-xs[0]) + (2 if sign == 1 else 1)
    if radii and 6*radii[0] <= 3*sum(gaps) + T:
        return None
    phase, hits = assemble(first, face, radii, gaps, sign, xs)
    assert hits <= S | R
    assert len(hits & S) >= t.new * (1 << t.depth) * len(xs)
    return phase, hits, radii, gaps, xs


def compile_word(word, *, schedule=trials, stats=None):
    """Material coordinates start at one. Reset completely between phase lists."""
    if set(word)-set('MV'):
        raise ValueError('M/V only')
    n = len(word)
    L = max(2, n.bit_length()-1)
    s = L.bit_length()
    levels = 0
    while (1 << levels)*L*L > 3**levels:
        levels += 1
    result = []

    def single(x):
        result.append([(x, 'R', word[x-1])])

    def visit(origin, scale, size, level):
        def pos(i):
            return origin + scale*i

        def put(phase):
            result.append([(pos(h), side, sense) for h, side, sense in phase])

        if size < 2 or level == levels:
            for x in range(1, size+1):
                single(pos(x))
            return
        for f in (2, 5):
            N = len(range(f, size-3, 6))
            if f+6*N <= size:
                single(pos(f+6*N))
            if N == 0:
                continue
            lane = [word[pos(f+6*i)-1] for i in range(N)]
            background = 'M' if 2*lane.count('M') >= N else 'V'
            face = 'V' if background == 'M' else 'M'
            i = 0
            while i < N:
                e = (N-i).bit_length()-1
                shifts = [1 << j for j in reversed(range(e))]
                put(assemble(f, background, [], shifts, 1, [i])[0])
                i += 1 << e
            edge = 2*ceildiv(N, L**4)+1
            S, R = set(), set()
            for i, letter in enumerate(lane):
                if letter == face:
                    if edge <= i < N-edge:
                        S.add(i)
                    else:
                        single(pos(f+6*i))
            while S and len(S)*L*L >= N:
                for t in schedule(N, len(S), len(R), L, s):
                    # Finite experiments may impose an additional margin.
                    margin = 2*ceildiv(N, t.cells)+1
                    if min(S | R) < margin or max(S | R) >= N-margin:
                        continue
                    found = batch(S, R, N, f, face, t)
                    if found:
                        phase, hits, radii, gaps, xs = found
                        put(phase)
                        if stats is not None:
                            stats.append((len(radii), len(gaps), len(xs), len(hits&S), len(hits&R)))
                        R.update(hits)
                        S.difference_update(hits)
                        break
                else:
                    break
            for i in sorted(S):
                single(pos(f+6*i))
        visit(origin, 3*scale, size//3, level+1)
        visit(origin-2*scale, 3*scale, (size+2)//3, level+1)

    visit(0, 1, n, 0)
    return result
