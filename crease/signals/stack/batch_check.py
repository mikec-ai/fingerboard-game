"""Exercise the selection and geometry of any.md at reduced thresholds.

Examples include artificially planted, very sparse sets with huge integer
coordinates. They test the logic after each choice, not the density guarantee.
"""

from collections import Counter, defaultdict
from pathlib import Path
from random import Random
from runpy import run_path

root = Path(__file__).resolve().parents[1]
inverse = run_path(str(root / "inverse.py"))
profile = run_path(str(root / "load-check.py"))["profile"]
D = 4096


def budget(d, stop):
    """Stages, terminals, turns after initial, peak multiplier."""
    if d <= stop:
        return 0, 1, d + 1, 2 << d
    child_depth = (d - 1).bit_length()
    r, leaves, t, h = budget(child_depth, stop)
    return (
        r + 1,
        d * leaves,
        d - child_depth + d * (t + 1),
        (2 * h + d - 1) << (d - child_depth),
    )


def divide(points, start, width):
    assert width >= D
    w = width // D
    cells = defaultdict(set)
    for x in points:
        cells[(x - start) // w].add(x)
    assert min(cells) >= 0 and max(cells) < D
    j = max(sorted(cells), key=lambda i: (len(cells[i]), -abs(i - D // 2)))
    remote = [i for i in sorted(cells) if abs(i - j) > 128]
    if 2 * sum(len(cells[i]) for i in remote) < len(points):
        remote.clear()
    return w, j, cells, remote


def select(points, start, width, d, q, stop, trace, singles=None):
    """Return a center and (absolute depth, is_terminal) pairs."""
    r = budget(d, stop)[0]
    if not d:
        return 2 * q * min(points) - 1, [(1, True)]
    child_depth = 0 if d <= stop else (d - 1).bit_length()
    if singles is None:
        singles = d - child_depth
    if singles:
        while True:
            w, j, cells, remote = divide(points, start, width)
            if remote:
                break
            trace["concentrate"] += 1
            points, start, width = cells[j], start + j * w, w
        # Keep lower endpoints, even if the fullest cell is on the right.
        delta = (remote[0] - j) * w
        count = sum(x + delta in cells[remote[0]] for x in cells[j])
        if count < len(cells[j]):
            freq = Counter(y - x for x in cells[j] for i in remote for y in cells[i])
            delta, count = freq.most_common(1)[0]
        assert count * 4 * D * width >= len(points) ** 2
        trace["left" if delta < 0 else "right"] += 1
        new = {min(x, x + delta) for x in cells[j] if x + delta in points}
        child, sub = select(
            new, start + j * w + min(0, delta), w, d, q, stop, trace, singles - 1
        )
        g = q * abs(delta)
        assert g >= 8 * sub[-1][0]
        return child + g, [(g, False)] + [(g + h, end) for h, end in sub]
    if not child_depth:
        return 2 * q * min(points) - 1, [(1, True)]
    groups = []
    while len(groups) < d:
        w, j, cells, remote = divide(points, start, width)
        if remote:
            i = max(remote, key=lambda i: len(cells[i]))
            groups.append((cells[i], start + i * w, w))
        else:
            trace["skip"] += 1
        points, start, width = cells[j], start + j * w, w
    c = 2 * q * min(points) - (r + 1)
    out = []
    prev = 0
    for group, at, span in reversed(groups):
        child, sub = select(group, at, span, child_depth, q, stop, trace)
        trace["plus" if child > c else "minus"] += 1
        g = abs(child - c)
        assert g >= max(4 * prev, 8 * sub[-1][0])
        out.append((g, False))
        out.extend((g + h, end) for h, end in sub)
        prev = g
    return c, out


def check(points, width, d, stop, face, trace):
    r, leaves, t, h = budget(d, stop)
    q = 2 * r + 3
    c, ops = select(points, 0, width, d, q, stop, trace)
    assert len(ops) == t and sum(int(end) for _, end in ops) == leaves
    sense = "V" if face == "M" else "M"
    base = 6 * q * width
    phase = [(base + c, "R", "M")] + [
        (base + c - z, "R", sense if end else "M") for z, end in ops
    ]
    sites = {}
    for row in inverse["invert"](phase):
        assert min(row) > 0 and max(row) < 2 * base and sites.keys().isdisjoint(row)
        sites.update(row)
    hits = {x: y for x, y in sites.items() if x % q == 0}
    assert len(hits) == leaves << d
    assert all(
        y == face and x % (2 * q) == 0 and (x - base) // (2 * q) in points
        for x, y in hits.items()
    )
    load, height, writes = profile(phase, 2 << (d + r))
    assert (
        load == 2 << (d + r)
        and height == inverse["height"](sites) <= 2 * h
        and writes == len(sites)
    )
    return len(phase), len(hits), load, height


def planted(d, stop):
    """Force remote cells to both sides and hide some scales in full cells."""
    if not d:
        return {0}, 1
    child_depth = 0 if d <= stop else (d - 1).bit_length()
    pts, width = planted(child_depth, stop)
    if child_depth:
        # Break ties by proximity to the middle, alternating remote sides.
        for j in range(d):
            indices = (2048, 2048 + 600 * (-1) ** j)
            pts, width = {i * width + x for i in indices for x in pts}, width * D
            if j == 1:
                width *= D
    for i in range(d - child_depth):
        pts = {j * width + x for j in (100, 700) for x in pts}
        width *= D
    return pts, width


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("assertions required")
    rng = Random(120014)
    trace = Counter()
    for _ in range(40):
        pts = set(rng.sample(range(D), rng.randrange(40, 300)))
        check(pts, D**2, 1, 4, rng.choice("MV"), trace)
    for stop, d in [(4, i) for i in range(7)] + [(1, 3), (1, 4), (1, 5)]:
        pts, width = planted(d, stop)
        print(
            "cutoff",
            stop,
            "depth",
            d,
            "turns, requests, hinge, stack",
            check(pts, width, d, stop, "V", trace),
        )
    assert all(
        trace[k] for k in ("concentrate", "left", "right", "plus", "minus", "skip")
    )
    for d in range(1, 1001):
        r, leaves, t, h = budget(d, 4)
        assert 1 + t <= 9 * leaves and h <= (3 * (1 << r) - 1) << d
    print("Selection checks passed", dict(trace))
