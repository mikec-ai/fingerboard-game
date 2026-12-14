"""Every word, strict whole-side turns. See ALL.md for proof and costs.

A phase consists of (world hinge, moving side, face-up sign) triples.
Reopen completely between phases. All integer operations, no dependencies.
"""

from math import isqrt

FLIP = {"M": "V", "V": "M"}


def baseline(word):
    """Fold each perfect interval once, choosing the majority sense per turn."""
    phases = []
    repairs = []
    left = 0
    while left < len(word):
        size = 1 << ((len(word) - left + 1).bit_length() - 1)
        phase = []
        step = size // 2
        while step:
            sites = range(left + step, left + size, 2 * step)
            votes = [
                FLIP[word[x - 1]] if i & 1 else word[x - 1] for i, x in enumerate(sites)
            ]
            face = "M" if 2 * votes.count("M") >= len(votes) else "V"
            phase.append((left + step, "R", face))
            repairs.extend(
                [(x, "R", word[x - 1])] for x, v in zip(sites, votes) if v != face
            )
            step //= 2
        phases.append(phase)
        left += size - 1
    return phases + repairs


def packet(center, gaps, offsets, direction, face):
    """Centers start at center and have independent positive even gaps.
    direction=1 writes to their left, -1 to their right.
    """
    side = "R" if direction == 1 else "L"
    h = center + sum(gaps) // 2
    phase = [(h, side, "M")]
    span = 0
    for g in reversed(gaps):
        assert g % 2 == 0 and g // 2 > span + offsets[-1]
        span += g // 2
    for g in gaps:
        h -= direction * (g // 2)
        phase.append((h, side, "M"))
    diff = prev = 0
    for t in offsets:
        assert t - prev > diff
        diff, prev = t - prev, t
        phase.append((h - direction * t, side, face))
    return phase


def localize(bits, length, depth, cells, s):
    """Find a large intersection of a set and separated translates.

    At each level keep the LOWER base, even when the dense cell is on
    the right. Coordinates of the next search are relative to that base.
    """
    start = 0
    gaps = []
    while len(gaps) < depth:
        m = bits.bit_count()
        if m < 2 or length <= 1:
            return None
        width = (length + cells - 1) // cells
        mask = (1 << width) - 1
        # Early exit on a full cell is exact.
        best = -1
        for j in range(0, length, width):
            cell = (bits >> j) & mask
            v = cell.bit_count()
            if v > best:
                best, at, part = v, j, cell
                if v == width:
                    break
        low = max(at - 9 * width, 0)
        high = min(at + 10 * width, length)
        near = ((bits >> low) & ((1 << (high - low)) - 1)).bit_count()
        if cells >= 64 * s and near * s > m:
            bits = part
            start += at
            length = width
            continue
        if near == m:
            return None
        threshold = (best * (m - near) + length + width - 1) // (length + width)
        # Test integer translations in increasing order of distance.
        for distance in range(8 * width, length):
            for h in (distance, -distance):
                dest = at + h
                if dest >= length or dest + width <= 0:
                    continue
                translated = bits >> dest if dest >= 0 else bits << (-dest)
                match = part & translated
                if match.bit_count() >= threshold:
                    break
            else:
                continue
            break
        else:
            raise AssertionError("shift averaging bound")
        gaps.append(distance)
        bits = match
        start += min(at, dest)
        length = width
    return start, bits, gaps


def fan(bits):
    """Choose a pivot and many well-separated points on one side of it."""
    ends = {1: [], -1: []}
    while bits.bit_count() > 1:
        lo = (bits & -bits).bit_length() - 1
        hi = bits.bit_length() - 1
        mid = (hi + lo) // 2
        left = bits & ((1 << (mid + 1)) - 1)
        right = bits ^ left
        if left.bit_count() >= right.bit_count():
            ends[-1].append(hi)
            bits = left
        else:
            ends[1].append(lo)
            bits = right
    pivot = bits.bit_length() - 1
    direction = max(ends, key=lambda k: len(ends[k]))
    # Start next to the pivot. Accept all legal extra offsets.
    indices = [pivot]
    previous = 1 if direction == -1 else 2
    for i in reversed(ends[direction]):
        jump = 6 * abs(i - indices[-1])
        if jump > previous:
            indices.append(i)
            previous = jump
    return indices, direction


def wide_fan(bits):
    """Try both extremes as well as the dense pivot."""
    choices = [fan(bits)]
    for side in (1, -1):
        i = bits.bit_length() - 1 if side == 1 else (bits & -bits).bit_length() - 1
        hits = [i]
        jump = 0
        while True:
            stop = i - side * (jump + 1)
            if side == 1:
                if stop < 0:
                    break
                avail = bits & ((1 << (stop + 1)) - 1)
                if not avail:
                    break
                j = avail.bit_length() - 1
            else:
                avail = bits >> stop
                if not avail:
                    break
                j = stop + (avail & -avail).bit_length() - 1
            jump = abs(j - i)
            hits.append(j)
            i = j
        choices.append((hits, side))
    return max(choices, key=lambda x: len(x[0]))


def cube_depth(N, m, budget):
    """Largest d with (N/m)^(2^d) <= 2^budget, using integers only."""
    if not 0 < m < N:
        raise ValueError("proper subset required")
    d = 0
    a, b = N, m
    while a * a <= (b * b) << budget:
        a, b = a * a, b * b
        d += 1
    return d


def compile_word(
    word, *, depth=None, tails=None, cells=None, stats=None, policy="auto"
):
    """Return a strict program. 'proof' always uses the asymptotic policy.
    'cube' exposes the finite tuning parameters. 'fast' uses local halving
    and three choices of pivot. 'auto' includes the whole-word baseline.
    """
    if set(word) - set("MV") or policy not in ("proof", "base", "cube", "auto", "fast"):
        raise ValueError("expected an M/V word and a known policy")
    if any(
        v is not None and (type(v) is not int or v < lo)
        for v, lo in ((cells, 12), (depth, 0), (tails, 1))
    ):
        raise ValueError("bad cube parameter")
    if policy == "proof" and (depth, tails, cells) != (None, None, None):
        raise ValueError("the proof policy has no tuning parameters")
    n = len(word)
    L = max(2, n.bit_length() - 1)
    s = L.bit_length()
    if policy == "auto":
        # Run one candidate at a time. A tie keeps the earlier witness.
        winner = None
        best = None
        costs = {}
        for mode in ("base", "fast", "cube", "proof"):
            opts = (
                {}
                if mode in ("base", "proof")
                else dict(depth=depth, tails=tails, cells=cells)
            )
            trial = {}
            program = compile_word(word, policy=mode, stats=trial, **opts)
            cost = costs[mode] = sum(map(len, program))
            if best is None or cost < best:
                winner, best, chosen = program, cost, trial
        if stats is not None:
            stats.update(chosen)
            stats["costs"] = costs
        return winner
    proof = policy == "proof"
    fast = policy == "fast"
    if fast and depth is None:
        depth = 1
    cells = L**4 if proof else (cells or 24)
    tails = s * s if proof else (tails or 3)
    budget = L - L // isqrt(s)
    levels = 0
    while 2**levels * L**2 > 3**levels:
        levels += 1
    st = dict(
        batches=0,
        max_depth=0,
        max_tails=0,
        forward=0,
        reflected=0,
        singles=0,
        background=0,
        selected="proof" if proof else ("fast" if fast else "cube"),
    )
    phases = []

    def put(origin, scale, phase):
        phases.append([(origin + scale * h, side, face) for h, side, face in phase])

    def single(x):
        phases.append([(x, "R", word[x - 1])])
        st["singles"] += 1

    def lane(origin, scale, length, first):
        # x = 2 mod 3. Offset +2 gives center y=1, mirror z=0.
        count = len(range(first, length + 1, 6))
        N = len(range(first, length - 3, 6))
        if not count:
            return
        if N < count:
            single(origin + scale * (first + 6 * N))
        if not N:
            return
        a = origin + scale * first
        seq = word[a - 1 : a - 1 + 6 * N * scale : 6 * scale]
        majority = "M" if 2 * seq.count("M") >= N else "V"
        minority = FLIP[majority]
        # All lattice setup and mirror sites are outside this entire class.
        j = 0
        while j < N:
            d = (N - j).bit_length() - 1
            gaps = [6 << i for i in reversed(range(d))]
            put(origin, scale, packet(first + 6 * j + 2, gaps, [2], 1, majority))
            st["background"] += 1
            j += 1 << d
        edge = 2 * ((N + cells - 1) // cells) + 1
        # Mark only interior requests as candidates. No phase may use an
        # exterior mirror even if the mirror would be repaired later.
        bad = bytes(int(v == minority) + 48 for v in seq)
        bits = int(bad[::-1], 2)
        todo = (
            bits & (((1 << (N - edge)) - 1) ^ ((1 << edge) - 1)) if 2 * edge < N else 0
        )
        while todo:
            m = todo.bit_count()
            if m * L * L < N:
                break
            d = (
                cube_depth(N, m, budget)
                if proof
                else (depth if depth is not None else (2 if N > 4000 else 1))
            )
            if d < 1 or (1 << d) * tails > m:
                break
            found = localize(todo, N, d, cells, s)
            if not found:
                break
            start, base, gaps = found
            chosen, side = wide_fan(base) if fast else fan(base)
            if len(chosen) < tails:
                break
            pivot = chosen[0]
            shift = 2 if side == 1 else 1
            center = first + 6 * (start + pivot) + side * shift
            offsets = [6 * abs(i - pivot) + shift for i in chosen]
            put(
                origin,
                scale,
                packet(center, [6 * g for g in gaps], offsets, side, minority),
            )
            hits = sum(1 << i for i in chosen) << start
            for g in gaps:
                hits |= hits << g
            assert hits.bit_count() == len(chosen) * (1 << d) and (hits & todo) == hits
            todo ^= hits
            bits ^= hits
            st["batches"] += 1
            st["max_depth"] = max(st["max_depth"], d)
            st["max_tails"] = max(st["max_tails"], len(chosen))
            st["forward" if side == 1 else "reflected"] += 1
        while bits:
            bottom = bits & -bits
            single(a + 6 * scale * (bottom.bit_length() - 1))
            bits ^= bottom

    def visit(origin, scale, length, level):
        if fast and length < 2048:
            a = origin + scale - 1
            local = word[a : a + scale * length : scale]
            for phase in baseline(local):
                put(origin, scale, phase)
            return
        if length < 2 or level == levels or (not proof and length < 24):
            for i in range(1, length + 1):
                single(origin + scale * i)
            return
        for first in (2, 5):
            lane(origin, scale, length, first)
        visit(origin, 3 * scale, length // 3, level + 1)
        visit(origin - 2 * scale, 3 * scale, (length + 2) // 3, level + 1)

    if policy == "base":
        phases = baseline(word)
        st["selected"] = "base"
    else:
        visit(0, 1, n, 0)
    st["turns"] = sum(map(len, phases))
    if stats is not None:
        stats.update(st)
    return phases
