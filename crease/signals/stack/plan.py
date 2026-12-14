"""Reuse a dyadic packet setup across up to three consecutive groups of hinges.

compile_word returns ordinary strict phases for constant or alternating words.
The independent replay and height checks live outside this planner.
"""

from functools import cache
from heapq import heappop, heappush
from pathlib import Path
import sys

if str(Path(__file__).resolve().parents[1]) not in sys.path:
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from allfold import packet  # noqa: E402
from strictfit import _partition  # noqa: E402


# Cell index of a base peak and successive radii measured in whole cells.
# For 2 and 3 the sets {center +/- radius} tile all cells within a pitch.
LAYOUTS = {
    1: ((0, (0,)), (1, (0,))),
    2: ((3, (1, 3)), (4, (1, 3))),
    3: (
        (7, (1, 3, 7)),
        (8, (1, 3, 7)),
        (17, (1, 5, 15)),
        (18, (1, 5, 15)),
        (27, (1, 3, 7)),
        (28, (1, 3, 7)),
    ),
}


def _runs(width, limit):
    """Retire a chain as soon as its height budget fills, then recycle its slot."""
    waiting, ready, runs = [], [], []
    for i in range(2, width):
        while waiting and waiting[0][0] <= i:
            _, j = heappop(waiting)
            heappush(ready, (-runs[j][-1], j))
        while ready and i > 2 * runs[ready[0][1]][0] - 2:
            heappop(ready)
        if ready:
            last, j = heappop(ready)
            gap = i + last
            runs[j].append(i)
        else:
            j, gap = len(runs), 1
            runs.append([i])
        if len(runs[j]) < limit:
            heappush(waiting, (i + gap + 1, j))
    return runs


def _choice(width, limit):
    direct = _runs(width, limit)
    # Each chain has at most limit slots, so this count cannot improve.
    if len(direct) == (width - 3 + limit) // limit:
        return direct
    return min(direct, _partition(width, limit), key=len)


def compile_word(word, cap, stack_cap, *, max_groups=3):
    """Minimize cost among feasible one-, two- and three-group layouts."""
    if not isinstance(word, str) or set(word) - set("MV") or word[2:] != word[:-2]:
        raise ValueError("expected a constant or alternating M/V word")
    if type(cap) is not int or cap < 1:
        raise ValueError("expected a positive integer hinge cap")
    if type(stack_cap) is not int or stack_cap < 2:
        raise ValueError("expected an integer stack cap of at least two")
    if type(max_groups) is not int or max_groups not in LAYOUTS:
        raise ValueError("expected one to three groups")
    budget = min(cap, stack_cap // 2)

    @cache
    def count(width, limit):
        return len(_choice(width, limit))

    @cache
    def best(n):
        cost, layout = n, None
        for depth in range(min(n, budget).bit_length() - 1, 1, -1):
            load = 1 << depth
            for groups in range(1, max_groups + 1):
                extra = int(groups > 1)
                setup = depth - extra
                repeats = 1 << (setup - 1)
                cells = len(LAYOUTS[groups]) * groups * (1 + extra)
                ncols = repeats * cells
                width, end = divmod(n, ncols)
                limit = (2 * (stack_cap // load) - groups - 1) // 2
                if width < 3 or limit < 1:
                    continue
                phases = len(LAYOUTS[groups])
                tails = phases * groups * (width - 2)
                each = phases * (setup + extra * groups)
                if tails + each * ((width - 3 + limit) // limit) >= cost:
                    continue
                price = tails + each * count(width, limit)
                if price >= cost:
                    continue
                price += 2 * best(ncols)[0] + best(end)[0]
                if price < cost:
                    cost = price
                    layout = groups, repeats, cells, width, limit, end
        return cost, layout

    def emit(n, first, stride):
        _, layout = best(n)
        if layout is None:
            for h in range(first, first + n * stride, stride):
                yield [(h, "L", word[h - 1])]
            return
        groups, repeats, cells, width, limit, end = layout
        pitch = cells * width
        gaps = [pitch << i for i in range(repeats.bit_length() - 2, -1, -1)]
        for run in reversed(_choice(width, limit)):
            offsets = [x - run[0] + 1 for x in run]
            for base, radii in LAYOUTS[groups]:
                c = base * width + run[0] - 1
                if groups == 1:
                    phase = packet(c, gaps, offsets, -1, "M")
                else:
                    # Use packet for the dyadic setup AND the first new center.
                    phase = packet(c, gaps, [radii[0] * width], -1, "M")
                    top = phase[-2][0]
                    for j, radius in enumerate(radii):
                        axis = top + radius * width
                        if j:
                            phase.append((axis, "L", "M"))
                        phase.extend((axis + d, "L", "M") for d in offsets)
                yield [
                    (h, side, word[h - 1])
                    for x, side, _ in phase
                    for h in (first + x * stride,)
                ]
        for seed in (0, 1):
            yield from emit(repeats * cells, first + seed * stride, width * stride)
        yield from emit(end, first + (n - end) * stride, stride)

    phases = list(emit(len(word), 1, 1))
    assert sum(map(len, phases)) == best(len(word))[0]
    return phases
