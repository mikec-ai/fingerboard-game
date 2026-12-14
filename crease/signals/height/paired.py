"""Two mirrored child trees with a common midpoint. No random choices.

Coordinates in the search are lane indices i.  In the strip each requests
offset + 6*i, and needs a final center one unit to its left.  Pass budget=None
to search every common sum.  A positive integer budget is a heuristic. The "proof" policy uses the
explicit sufficient condition, whose length threshold is enormous.
"""

from dataclasses import dataclass
from pathlib import Path
from runpy import run_path

geometry = run_path(str(Path(__file__).resolve().parents[1] / "stack/reuse.py"))


@dataclass(frozen=True)
class Group:
    mid2: int  # twice the center, in lane units
    tree: tuple | None
    selected: frozenset[int]


def windows(left, mid2, need):
    """Intervals of positive doubled radii with max/min <= 6/5."""
    j = 0
    for i, x in enumerate(left):
        small = mid2 - 2 * x
        if small < (3 if need == 1 else 16):
            continue
        j = max(j, i)
        while j < len(left) and 5 * (mid2 - 2 * left[j]) <= 6 * small:
            j += 1
        if j - i >= need:
            yield i, j, small, mid2 - 2 * left[j - 1]


def sums(a, budget):
    if budget is None:
        anchor = min(a) + max(a)
        yield from sorted(
            {x + y for x in a for y in a if x < y}, key=lambda s: (abs(s - anchor), s)
        )
        return
    seq = sorted(a)
    used = set()
    # Try the extremes first, then data-dependent and geometric centers.
    for i in range(len(seq)):
        for s in (seq[i] + seq[-1 - i], seq[0] + seq[-1] + i, seq[0] + seq[-1] - i):
            if s not in used:
                used.add(s)
                yield s
                if len(used) >= budget:
                    return


def sufficient(size, width, d):
    """Exact rational-power test. The short circuit avoids enormous powers."""
    if d == 0:
        return size >= 1
    k = (2**d - 1) << 31
    if width.bit_length() - 1 < 16 + 40 * k:
        return False
    return size**k >= width ** (k - 1) << (16 + 40 * k)


def select(points, d, budget=None):
    if d == 0:
        x = min(points)
        return Group(2 * x, None, frozenset([x]))
    need = 4 ** (d - 1)
    if len(points) < 4 * need:
        return None
    proof = budget == "proof"
    if proof and not sufficient(len(points), max(points) - min(points) + 1, d):
        return None
    for s in sums(points, None if proof else budget):
        left = sorted(
            (x for x in points if 2 * x < s and s - x in points), reverse=True
        )
        if len(left) < 2 * need:
            continue
        spans = list(windows(left, s, need))
        if proof:
            spans = [
                (i, j, r, t)
                for i, j, r, t in spans
                if sufficient(j - i, left[i] - left[j - 1] + 1, d - 1)
            ]
        if not spans:
            continue
        # A nearer child with a smaller outer radius can only help.
        near = None
        for lo, hi, small, large in spans:
            if 4 * large > spans[-1][2]:
                break
            near = select(set(left[lo:hi]), d - 1, budget)
            if near:
                boundary = 4 * large
                break
        if near is None:
            continue
        for lo, hi, small, large in reversed(spans):
            if small < boundary:
                break
            far = select(set(left[lo:hi]), d - 1, budget)
            if far:
                tree = tuple((3 * (s - g.mid2), g.tree) for g in (near, far))
                sites = near.selected | far.selected
                selected = sites | frozenset(s - x for x in sites)
                assert len(selected) == 4**d and selected <= points
                return Group(s, tree, selected)
    if proof:
        raise AssertionError("sufficient width but no separated branches")
    return None


def emit(g, offset, face):
    return geometry["compile_tree"](offset + 3 * g.mid2 - 1, g.tree, face)


def solve(word, cap, hinge, budget=32):
    """Return strict phases. Limited search can miss useful groups."""
    if (
        set(word) - set("MV")
        or cap < 2
        or hinge < 1
        or (budget not in (None, "proof") and budget < 1)
    ):
        raise ValueError("need M/V, height >= 2, hinge >= 1, positive search budget")
    phases = []

    def visit(w, origin, stride):
        if not w:
            return

        def add(p):
            phases.append([(origin + stride * h, side, face) for h, side, face in p])

        if len(w) < 3:
            for i, b in enumerate(w, 1):
                add([(i, "R", b)])
            return
        for offset in (3, 6):
            for face in "MV":
                a = {i for i, x in enumerate(w[offset - 1 :: 6]) if x == face}
                maxd = min(
                    ((cap + 2) // 6).bit_length() - 1,
                    (hinge // 2).bit_length() - 1,
                    (len(a).bit_length() - 1) // 2,
                )
                for d in range(maxd, 1, -1):
                    while len(a) >= 4**d:
                        g = select(a, d, budget)
                        if g is None:
                            break
                        add(emit(g, offset, face))
                        a -= g.selected
                for i in sorted(a):
                    add([(6 * i + offset, "R", face)])
        # Relative child coordinate 1 maps to material coordinate 1 or 2.
        for j in (1, 2):
            visit(w[j - 1 :: 3], origin + (j - 3) * stride, 3 * stride)

    visit(word, 0, 1)
    return phases
