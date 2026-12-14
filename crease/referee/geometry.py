"""Hostile geometry checks for all-words.tex. No solver or solver checker imported."""
from collections import Counter
from itertools import product

counts = Counter()


class Illegal(Exception):
    pass


def sweep(n, axes, side):
    """Record orientations of material sites immediately before bending.

    side +1 moves the right part. The two exterior rays start at 0 and n+1.
    Until an exterior turn occurs each ray is straight with unit slope.
    """
    line = list(range(n + 2))
    bent = set()
    trace = []
    for h in axes:
        for j, k in ((0, 1), (-1, -2)):
            if (h - line[j]) * (line[k] - line[j]) <= 0:
                raise Illegal("exterior")
        row = {}
        for x in range(1, n + 1):
            if line[x] == h:
                if x in bent or line[x-1] == line[x+1]:
                    raise Illegal("contact")
                row[x] = line[x+1] - h
        if not row:
            raise Illegal("idle")
        trace.append(row)
        bent.update(row)
        line = [2*h - y if side*(y-h) > 0 else y for y in line]
    return trace


def packet(n, center, gaps, offsets, side, lift=lambda x: x):
    """Derive each crossing algebraically and compare with a full material sweep."""
    sums = {0}
    pivot = center + sum(gaps)//2
    axes = [pivot]
    expected = [{lift(pivot): 1}]
    width = sum(gaps)
    for h in gaps:
        width -= h
        assert h % 2 == 0 and h > width + 2*offsets[-1]
        pivot -= side*(h//2)
        axes.append(pivot)
        row = {lift(center + width//2 + u + z): a
               for u in sums for z, a in ((0, side), (h, -side))}
        assert len(row) == 2*len(sums)
        expected.append(row)
        sums |= {u+h for u in sums}
    last = jump = 0
    for t in offsets:
        assert t-last > jump
        last, jump = t, t-last
        axes.append(pivot - side*t)
        row = {lift(center + u - side*t*a): a
               for u in sums for a in (-1, 1)}
        assert len(row) == 2*len(sums)
        expected.append(row)
    actual = sweep(n, list(map(lift, axes)), side)
    assert actual == expected
    return actual


def gap_lists(limit, t):
    yield ()
    for h in range(2*t+2, limit+1, 2):
        for rest in gap_lists(min(limit-h, h-2*t-2), t):
            yield (h,) + rest


def convex(limit, start=0, jump=0):
    if start:
        yield (start,)
    for k in range(jump+1, limit-start+1):
        for tail in convex(limit, start+k, k):
            yield ((start,) if start else ()) + tail


def exact_guards():
    for ts in convex(10):
        for gaps in gap_lists(44, ts[-1]):
            n = sum(gaps) + 2*ts[-1] + 1
            for side in (-1, 1):
                packet(n, ts[-1]+1, gaps, ts, side)
                counts["tight phases"] += 1
    for axes, n, cause in [([3, 2, 1], 5, "contact"), ([2, 1], 2, "exterior")]:
        for side in (-1, 1):
            try:
                sweep(n, [h if side == 1 else n+1-h for h in axes], side)
            except Illegal as e:
                assert str(e) == cause
            else:
                raise AssertionError(axes)
    # Decreasing jumps can be legal while the promised tail set is false.
    assert sweep(7, [4, 2, 1], 1)[-1] == {1: 1, 3: -1, 5: 1, 7: -1}


def fans(bases):
    """Test both sets of discarded extremes, including the smaller side."""
    span = bases
    ends = {1: [], -1: []}
    while len(span) > 1:
        mid = (span[0] + span[-1])//2
        cut = next(j for j, x in enumerate(span) if x > mid)
        if 2*cut >= len(span):
            ends[-1].append(span[-1])
            span = span[:cut]
        else:
            ends[1].append(span[0])
            span = span[cut:]
    b, = span
    for side, points in ends.items():
        ys = [side*(b-x) for x in reversed(points)]
        assert all(2*x <= y for x, y in zip(ys, ys[1:]))
        chosen = [b]
        step = 1 if side == -1 else 2
        for i, y in enumerate(ys):
            jump = 6*abs(chosen[-1] - (b-side*y))
            if jump > step:
                chosen.append(b-side*y)
                step = jump
            else:
                assert i == 1 and y == 2*ys[0]
                counts["ties skipped"] += 1
        r = len(chosen)
        if r >= 3:
            assert abs(chosen[-1]-b) >= 3*2**(r-3)
        if 2*len(ys) >= sum(map(len, ends.values())):
            assert r >= ((len(bases)-1).bit_length()+1)//2
        yield side, chosen


def fan_bounds():
    # Translation to start at zero removes duplicate shapes.
    for mask in range(1 << 15):
        bases = [0] + [x+1 for x in range(15) if mask >> x & 1]
        list(fans(bases))
        counts["fan sets"] += 1
    for r in range(3, 15):
        length = 1 + 3*2**(r-3)
        assert len(dict(fans(list(range(length))))[-1]) == r


def margin_control():
    # Lane f=2, reflected packet, c=1, gaps in lane indices measured first.
    # The retained bisection pivot of the four bases is the first one.
    w = 4
    for margin in (w-1, w):
        g = 8*w
        n = 2 + 6*(2*margin + g + w - 1) + 4
        chosen = dict(fans(list(range(margin, margin+w))))[-1]
        assert chosen == [margin, margin+1, margin+3]
        center = 2+6*margin-1
        offsets = [1, 7, 19]
        try:
            packet(n, center, [6*g], offsets, -1)
        except Illegal as e:
            assert margin == w-1 and str(e) == "exterior"
            assert center - offsets[-1] == 0
        else:
            assert margin == w


def signed_matches():
    # Two nested pairings at the smallest permitted gap 8w. The first
    # search cell may be to the right even when the second is to the left.
    for bases in ([0], [0, 1, 2], [0, 1, 3, 6], [0, 2, 4, 5, 6, 8, 10]):
        w = bases[-1]+1
        gaps = [72*w, 8*w]
        margin = 9*w  # tightened margin, proof uses twice this plus one
        N = 2*margin + sum(gaps) + w
        sums = [0, *gaps, sum(gaps)]
        target = {margin + u + x for u in sums for x in bases}
        for signs in product((-1, 1), repeat=2):
            current = target
            for h, direction, width in zip(gaps, signs, (9*w, w)):
                left = margin + (h if direction < 0 else 0)
                current = {min(x, x+direction*h) for x in current
                           if left <= x < left+width and x+direction*h in current}
            assert current == {margin+x for x in bases}
            for side, chosen in fans(sorted(current)):
                c = 2 if side == 1 else 1
                offsets = [c+6*abs(chosen[0]-x) for x in chosen]
                for f in (2, 5):
                    n = f + 6*(N-1) + 4
                    center = f + 6*chosen[0] + side*c
                    rows = packet(n, center, [6*h for h in gaps], offsets, side)
                    assert all(x%3 == 1 for row in rows[:3] for x in row)
                    assert all(x%3 == 0 for row in rows[3:] for x,a in row.items() if a < 0)
                    got = {x for row in rows[3:] for x,a in row.items() if a > 0}
                    assert got == {f+6*(x+u) for x in chosen for u in sums}
                    counts["nested phases"] += 1


def recurse(n):
    """Propagate initial signs, deliberately wrong setup signs and singleton fixes."""
    word = {x: 1 if (x*x+13*n) % 17 < 8 else -1 for x in range(1, n+1)}
    ink = {}
    def node(m, stride, base):
        def lift(i):
            return base + stride*i
        if m <= 1:
            if m:
                ink[lift(1)] = word[lift(1)]
            return
        for f in (2, 5):
            lane = list(range(f, m+1, 6))
            if lane and lane[-1]+4 > m:
                x = lift(lane.pop())
                ink[x] = word[x]
                counts["edge singles"] += 1
            face = 1 if sum(word[lift(i)] for i in lane) >= 0 else -1
            while lane:
                e = len(lane).bit_length()-1
                gaps = [6*2**i for i in reversed(range(e))]
                rows = packet(n, lane[0]+2, gaps, [2], 1, lift)
                for row in rows[:-1]:
                    for x, a in row.items():
                        ink[x] = -face*a
                for x, a in rows[-1].items():
                    ink[x] = face*a
                for i in lane[:2**e]:
                    x = lift(i)
                    assert ink[x] == face
                    if word[x] != face:
                        ink[x] = word[x]
                lane = lane[2**e:]
        node(m//3, stride*3, base)
        node((m+2)//3, stride*3, base-2*stride)
        for i in range(1, m+1):
            assert ink[lift(i)] == word[lift(i)]
    node(n, 1, 0)
    assert ink == word
    counts["recursive lengths"] += 1


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    exact_guards()
    fan_bounds()
    signed_matches()
    margin_control()
    for n in range(257):
        recurse(n)
    print(dict(counts))
