"""Compile M/V words with a limit on straight crossings at a single hinge.

See CAPS.md. Every phase starts flat and preserves previously assigned signs
except where a later crossing changes them. Reopen completely between phases.
"""

from math import isqrt

from allfold import baseline, cube_depth, fan, localize, packet


def _halving(word, depth):
    """At depth b a perfect block has 2^(b+1)-1 sites and peak 2^b."""
    block = (2 << depth) - 1
    for left in range(0, len(word), block):
        for phase in baseline(word[left : left + block]):
            yield [(h + left, side, face) for h, side, face in phase]


def _segments(word, depth):
    """Exactly minimize turns over tilings by perfect halving blocks and repairs."""
    n = len(word)
    # cost[i] and jump[i] describe an optimal tiling of word[i:].
    cost = [n + 1] * n + [0]
    jump = [0] * n
    blocks = []
    # For a power of two s, diff[j] is the signed alternating sum from
    # word[j] along stride 2s. Subtraction gives all even-size votes.
    for j in range(depth + 1):
        step = 1 << j
        width = 2 * step - 1
        if width > n:
            break
        votes = [0] * (n + 2 * step)
        for pos in range(n - 1, -1, -1):
            votes[pos] = (1 if word[pos] == "V" else -1) - votes[pos + 2 * step]
        blocks.append((step, votes))
    # Central fold always has one vote and needs no repair. For all others
    # the first vote starts at i+s-1 and we take (width+1)/(2s) of them.
    for i in range(n - 1, -1, -1):
        for k, (mid, _) in enumerate(blocks):
            end = i + 2 * mid - 1
            if end > n:
                break
            imbalance = 0
            for j in range(k):
                s, votes = blocks[j]
                imbalance += abs(votes[i + s - 1] - votes[end + s])
            total = cost[end] + k + 1 + (2 * mid - 2 - imbalance) // 2
            if total <= cost[i]:
                cost[i] = total
                jump[i] = end
    i = 0
    while i < n:
        end = jump[i]
        for phase in baseline(word[i:end]):
            yield [(h + i, side, face) for h, side, face in phase]
        i = end


def _bits(seq):
    return int(seq[::-1].translate(str.maketrans("MV", "01")), 2) if seq else 0


def _lonely(bits, start, step, word):
    while bits:
        bit = bits & -bits
        j = start + step * (bit.bit_length() - 1)
        yield [(j, "R", word[j - 1])]
        bits ^= bit


def _proof_lane(word, first, limit, L, s):
    """Apply the localized extraction lemma to each sign directly."""
    seq = word[first - 1 :: 6]
    N = len(seq)
    C = L**4
    T = s * s
    P = L - L // isqrt(s)
    edge = 2 * ((N + C - 1) // C) + 1
    interior = (((1 << (N - edge)) - 1) ^ ((1 << edge) - 1)) if 2 * edge < N else 0
    allsites = (1 << N) - 1
    if interior.bit_count() < 2 * T:
        yield from _lonely(allsites, first, 6, word)
        return
    valleys = _bits(seq)
    yield from _lonely(allsites ^ interior, first, 6, word)
    for face, requests in (("V", valleys), ("M", allsites ^ valleys)):
        todo = requests & interior
        while todo:
            m = todo.bit_count()
            if m * L * L < N or P < 2:
                break
            d = min(limit, cube_depth(N, m, P) if 2 * m < N else P.bit_length() - 1)
            if d < 1 or (T << d) > m:
                break
            found = localize(todo, N, d, C, s)
            if found is None:
                break
            start, bases, gaps = found
            chosen, direction = fan(bases)
            if len(chosen) < T:
                break
            pivot = chosen[0]
            shift = 2 if direction == 1 else 1
            center = first + 6 * (start + pivot) + direction * shift
            offsets = [6 * abs(i - pivot) + shift for i in chosen]
            yield packet(center, [6 * g for g in gaps], offsets, direction, face)
            hits = sum(1 << i for i in chosen) << start
            for g in gaps:
                hits |= hits << g
            assert hits.bit_count() == len(chosen) * (1 << d) and (hits & todo) == hits
            todo ^= hits
        yield from _lonely(todo, first, 6, word)


def _greedy(mask, direction, max_tails):
    """Pick from the near end, then take each earliest legal next jump."""
    idx = []
    if direction == 1:
        i = mask.bit_length() - 1
    else:
        i = (mask & -mask).bit_length() - 1
    jump = 0
    while len(idx) < max_tails:
        idx.append(i)
        stop = i - direction * (jump + 1)
        if direction == 1:
            if stop < 0:
                break
            nexts = mask & ((1 << (stop + 1)) - 1)
            if not nexts:
                break
            j = nexts.bit_length() - 1
        else:
            nexts = mask >> stop
            if not nexts:
                break
            j = stop + (nexts & -nexts).bit_length() - 1
        jump = abs(j - i)
        i = j
    return idx


def _fast_lane(word, limit):
    """Use regularly spaced centers in a whole residue, with free tail senses."""
    seq = word[1::3]
    N = len(seq)
    remaining = (1 << N) - 1
    valleys = _bits(seq)
    for d in range(min(limit, N.bit_length() - 1), 0, -1):
        copies = 1 << d
        # Try distinct strides. Earlier packets have already fixed their sites.
        widest = (N - 2) // (2 * copies)
        for w in dict.fromkeys(
            widest * t // 100 for t in (100, 97, 89, 77, 66, 55, 44, 33)
        ):
            if w < 6:
                continue
            stride = 2 * w
            gaps = [3 * stride * (1 << j) for j in range(d - 1, -1, -1)]
            v = remaining & valleys
            m = remaining ^ v
            for j in range(d):
                delta = stride << j
                v &= v >> delta
                m &= m >> delta
            candidates = v | m
            span = N - (copies - 1) * stride
            window = (1 << w) - 1
            for left in range(0, span, w):
                direction = 1 if left == 0 else -1
                choices = (candidates >> left) & window
                while choices:
                    idx = _greedy(choices, direction, 64)
                    # One phase must beat singleton repairs on the same sites.
                    if len(idx) * (copies - 1) <= d + 1:
                        break
                    picks = sum(1 << i for i in idx)
                    hit = picks << left
                    for j in range(d):
                        hit |= hit << (stride << j)
                    if hit & remaining != hit:
                        # A different range at this stride used the same points.
                        blocked = remaining
                        for j in range(d):
                            blocked &= blocked >> (stride << j)
                        choices &= blocked >> left
                        continue
                    assert hit.bit_count() == copies * len(idx)
                    center = 2 + 3 * (left + idx[0]) + (2 if direction == 1 else -1)
                    offsets = [
                        3 * abs(i - idx[0]) + (2 if direction == 1 else 1) for i in idx
                    ]
                    phase = packet(center, gaps, offsets, direction, "M")
                    for k, i in enumerate(idx, d + 1):
                        h, side, _ = phase[k]
                        phase[k] = (h, side, seq[left + i])
                    yield phase
                    remaining ^= hit
                    choices ^= picks
    yield from _lonely(remaining, 2, 3, word)


def compile_word(word, cap, *, policy="auto", stats=None):
    """Return a list of phases of (world integer hinge, moving half, face)."""
    if not isinstance(word, str) or set(word) - set("MV"):
        raise ValueError("expected M/V word")
    if type(cap) is not int or cap < 1:
        raise ValueError("expected positive integer hinge budget")
    if policy not in ("proof", "base", "fast", "segments", "auto"):
        raise ValueError("unknown policy")
    if policy == "auto":
        best = None
        costs = {}
        for mode in ("base", "fast", "segments", "proof"):
            program = compile_word(word, cap, policy=mode)
            cost = costs[mode] = sum(map(len, program))
            if best is None or cost < best:
                best, selected, winner = cost, mode, program
        if stats is not None:
            stats.update(turns=best, phases=len(winner), selected=selected, costs=costs)
        return winner
    n = len(word)
    b = min(cap, max(1, n)).bit_length() - 1
    L = max(2, n.bit_length() - 1)
    s = L.bit_length()
    levels = 0
    while 2**levels * L * L > 3**levels:
        levels += 1
    phases = []

    def visit(w, origin, scale, level):
        if not w:
            return
        if policy == "base" or (policy == "fast" and len(w) < 768):
            program = _halving(w, b)
        elif policy == "segments":
            program = _segments(w, b)
        elif level == levels or len(w) < 2 or b < 2:
            program = ([(i, "R", c)] for i, c in enumerate(w, 1))
        else:
            if policy == "proof":
                for first in (2, 5):
                    for phase in _proof_lane(w, first, b - 1, L, s):
                        phases.append(
                            [(origin + scale * h, side, f) for h, side, f in phase]
                        )
            else:
                for phase in _fast_lane(w, b - 1):
                    phases.append(
                        [(origin + scale * h, side, f) for h, side, f in phase]
                    )
            visit(w[2::3], origin, 3 * scale, level + 1)
            visit(w[::3], origin - 2 * scale, 3 * scale, level + 1)
            return
        for phase in program:
            phases.append([(origin + scale * h, side, f) for h, side, f in phase])

    visit(word, 0, 1, 0)
    if stats is not None:
        stats.update(turns=sum(map(len, phases)), phases=len(phases), selected=policy)
    return phases
