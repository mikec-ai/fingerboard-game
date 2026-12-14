"""Strict, hinge-limited whole-side folds for period-one and -two targets.

The emitted program uses only ordinary triples. See strictfit.md for the
cell order, triangular partition and distinction between hinge and stack.
"""

from functools import cache
from heapq import heappop, heappush

from allfold import packet


def _triangular(width):
    """Partition offsets 2..width-1 by translated triangular numbers."""
    r = 1
    lo = 2
    runs = []
    while lo < width:
        hi = min(width, 1 + 2 * r * (r + 1))
        # A final short stage can keep the preceding modulus.
        def stage(modulus):
            groups = {}
            for j in range(1, modulus + 1):
                t = j * (j + 1) // 2
                if j == modulus:
                    t += modulus // 2  # Replace residue zero at T_0.
                for i in range(lo + t % modulus, hi, modulus):
                    groups.setdefault(i - t, []).append(i)
            return list(groups.values())

        chosen = stage(r)
        if r > 1:
            other = stage(r // 2)
            if len(other) < len(chosen):
                chosen = other
        runs.extend(chosen)
        lo = hi
        r *= 2
    return sorted(runs, key=lambda run: run[0])


def _latest(width):
    """Append to the eligible chain whose last use was most recent."""
    waiting, ready, runs = [], [], []
    for i in range(2, width):
        while waiting and waiting[0][0] <= i:
            _, j = heappop(waiting)
            heappush(ready, (-runs[j][-1], j))
        while ready and 2 * runs[ready[0][1]][0] - 2 < i:
            heappop(ready)
        if ready:
            last, j = heappop(ready)
            gap = i + last
            runs[j].append(i)
        else:
            j, gap = len(runs), 1
            runs.append([i])
        heappush(waiting, (i + gap + 1, j))
    return runs


def _partition(width, limit=None):
    def split(runs):
        if limit is None:
            return runs
        chunks = [run[i : i + limit] for run in runs for i in range(0, len(run), limit)]
        # A later piece may start beyond another run. Sort *all* new starts.
        return sorted(chunks, key=lambda row: row[0])

    return min(split(_triangular(width)), split(_latest(width)), key=len)


def compile_word(word, cap, *, stack_cap=None):
    """Emit ordinary triples with ≤cap fresh bends and optional global stack bound."""
    if not isinstance(word, str) or set(word) - set("MV") or word[2:] != word[:-2]:
        raise ValueError("expected a constant or alternating M/V word")
    if type(cap) is not int or cap < 1:
        raise ValueError("expected a positive integer hinge cap")

    if stack_cap is not None and (type(stack_cap) is not int or stack_cap < 2):
        raise ValueError("expected an integer stack cap of at least two")
    budget = cap if stack_cap is None else min(cap, stack_cap // 2)

    def limit(cells):
        # Setup can reach cells layers. Each tail adds at most cells.
        return None if stack_cap is None else stack_cap // cells - 1

    @cache
    def count(width, tails):
        return len(_partition(width, tails))

    @cache
    def best(n):
        # Plan by site count. Two seed columns and the clipped end use
        # the same smaller problem, in their own integer coordinates.
        cost, choice = n, 0
        b = min(budget, n // 3).bit_length() - 1
        for depth in range(b, 1, -1):
            cells = 1 << depth
            width, end = divmod(n, cells)
            tails = 2 * (width - 2)
            if tails >= cost:
                continue
            price = tails + 2 * depth * count(width, limit(cells))
            if price >= cost:
                continue
            price += 2 * best(cells)[0] + best(end)[0]
            if price < cost:
                cost, choice = price, cells
        return cost, choice

    def emit(n, first, step):
        _, cells = best(n)
        if not cells:
            for i in range(first, first + n * step, step):
                yield [(i, "L", word[i - 1])]
            return
        width, end = divmod(n, cells)
        gaps = [width * (1 << j) for j in range(cells.bit_length() - 2, 0, -1)]
        for run in reversed(_partition(width, limit(cells))):
            center = run[0] - 1
            offsets = [i - center for i in run]
            assert offsets[-1] <= center < width
            for parity in (0, 1):
                phase = packet(parity * width + center, gaps, offsets, -1, "M")
                # Every material site at a hinge shares its parity.
                yield [
                    (h, side, word[h - 1])
                    for x, side, _ in phase
                    for h in (first + step * x,)
                ]
        for seed in (0, 1):
            yield from emit(cells, first + seed * step, width * step)
        yield from emit(end, first + cells * width * step, step)

    phases = list(emit(len(word), 1, 1))
    assert sum(map(len, phases)) == best(len(word))[0]
    return phases
