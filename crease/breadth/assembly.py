"""A native reusable-join compiler, two exact small oracles and controls.

Run: python3 -B crease/breadth/assembly.py
Only the binary letters are free. A join above the ones cap is legal once.
The trace checker expands each gate, independent of the compiler's cache.
"""
from functools import lru_cache
from itertools import product
from math import ceil, log2
from random import Random


def check(condition):
    if not condition:
        raise AssertionError("invalid assembly result")


def compile_groups(parts, cap):
    """Merge balanced part trees, then merge their roots. Return ALL paid gates."""
    gates = []
    shared = {}

    def combine(x, y):
        piece = x[1] + y[1]
        if piece.count("1") <= cap and piece in shared:
            return shared[piece], piece
        gates.append((x[0], y[0]))
        index = len(gates) + 1
        if piece.count("1") <= cap:
            shared[piece] = index
        return index, piece

    def merge(items):
        if len(items) == 1:
            return items[0]
        mid = len(items) // 2
        return combine(merge(items[:mid]), merge(items[mid:]))

    # Do not memoize across levels with different bracketing. A larger
    # height from one parse could violate the other parse's depth budget.
    chunks = [merge([(int(s), s) for s in piece]) for piece in parts]
    shared.clear()
    root = merge(chunks)
    return gates, root[0]


def replay(target, trace, cap):
    words = ["0", "1"]
    depth = [0, 0]
    gates, out = trace
    for a, b in gates:
        check(0 <= a < len(words) and 0 <= b < len(words))
        words.append(words[a] + words[b])
        depth.append(1 + max(depth[a], depth[b]))
    check(words[out] == target)
    # Count unfolded occurrences. Even indirect copies of overweight gates
    # are forbidden, while the input symbols are always available.
    count = [0] * len(words)
    count[out] = 1
    for v in range(len(words) - 1, 1, -1):
        if words[v].count("1") > cap:
            check(count[v] == 1)
        for child in gates[v - 2]:
            count[child] += count[v]
    return len(gates), depth[out]


def pack(word, k, offset, rates, c, budget):
    """Fixed-alignment Kraft parser, charging at least ones/c per k-tile."""
    check(0 <= offset < k and c > 0 and all(v > 0 for v in rates.values()))
    largest = max(rates.values())
    check(sum(1 << (largest-v) for v in rates.values()) <= 1 << largest)
    parts = [word[:offset]] if offset else []
    part, paid = "", 0
    for i in range(offset, len(word), k):
        tile = word[i:i+k]
        if len(tile) < k:
            if part:
                parts.append(part)
            parts.append(tile)
            return parts
        charge = max(rates[tile], ceil(tile.count("1") / c))
        check(charge <= budget)
        if paid + charge > budget:
            parts.append(part)
            part, paid = "", 0
        part += tile
        paid += charge
    return parts + ([part] if part else [])


@lru_cache(None)
def shapes(lo, hi):
    """Enumerate full ordered binary trees as (depth, internal intervals)."""
    if hi - lo == 1:
        return ((0, ()),)
    return tuple((1 + max(a, b), x + y + ((lo, hi),))
                 for mid in range(lo+1, hi)
                 for a, x in shapes(lo, mid)
                 for b, y in shapes(mid, hi))


def all_shapes(word, caps):
    n = len(word)
    mindepth = (n-1).bit_length()
    best = {c: [n, n, n] for c in caps}
    for depth, nodes in shapes(0, n):
        seen = set()
        duplicates = []
        for i, j in nodes:
            w = word[i:j]
            if w in seen:
                duplicates.append(w.count("1"))
            seen.add(w)
        for c in caps:
            price = len(nodes) - sum(weight <= c for weight in duplicates)
            for i in range(min(2, depth - mindepth), 3):
                best[c][i] = min(best[c][i], price)
    return best


def dictionary_oracle(word, cap):
    """Independent shortest path over eligible dictionaries, then word breaks."""
    n = len(word)
    choices = {word[i:j] for i in range(n) for j in range(i + 2, n + 1)
               if sum(int(x) for x in word[i:j]) <= cap}
    best = n - 1
    queue = {frozenset(("0", "1"))}
    while queue:
        following = set()
        for bank in queue:
            price = len(bank) - 2
            if price >= best:
                continue
            pieces = [0]
            for i in range(1, n+1):
                pieces.append(1 + min(pieces[j] for j in range(i)
                                      if word[j:i] in bank))
            best = min(best, price + pieces[n] - 1)
            if price + 1 < best:
                for v in choices - bank:
                    if any(v[:j] in bank and v[j:] in bank
                           for j in range(1, len(v))):
                        following.add(bank | {v})
        queue = following
    return best


def small_cases():
    cases = improved = 0
    witness = None
    for n in range(1, 9):
        depth = (n-1).bit_length()
        for letters in product("01", repeat=n):
            w = "".join(letters)
            profile = all_shapes(w, (1, 2, 8))
            for cap, (zero, extra, any_depth) in profile.items():
                check(any_depth == dictionary_oracle(w, cap))
                check(zero >= extra >= any_depth >= ceil(w.count("1")/cap)-1)
                if n & (n-1) == 0:
                    check((zero, depth) == replay(w, compile_groups([w], cap), cap))
                for size in (2, 3):
                    parts = [w[j:j+size] for j in range(0, n, size)]
                    cost, height = replay(w, compile_groups(parts, cap), cap)
                    check(height <= depth+1 and cost >= extra)
                cases += 1
                if extra < zero:
                    improved += 1
                    if witness is None and n == 8:
                        witness = w, cap, zero, extra
    print(cases, "exact comparisons,", improved, "benefit from one more level")
    print("Dyadic example (word, cap, min-depth, extra-level):", witness)

    word = "11111111"
    bad = compile_groups([word], 8)
    check(replay(word, bad, 8) == (3, 3))
    try:
        replay(word, bad, 1)
    except AssertionError:
        pass
    else:
        raise AssertionError("overweight indirect reuse accepted")
    check(dictionary_oracle(word, 1) == 7)
    print("Eight ones: 3 joins at cap 8, 7 at cap 1, illegal reuse rejected")


def larger_cases():
    fees = {"00": 1, "01": 2, "10": 3, "11": 3}
    rng = Random(193)
    n = 1 << 15
    for source in ("zero", "all", "fair", "switch"):
        word = []
        for _ in range(n):
            if source == "switch":
                bit = int(word[-1]) if word else 0
                bit ^= rng.randrange(8) == 0
            else:
                bit = rng.randrange(2) if source == "fair" else int(source == "all")
            word.append(str(bit))
        word = "".join(word)
        for c in (0.25, 1.0):
            cap = int(c * log2(n))
            for offset in (0, 1):
                parts = pack(word, 2, offset, fees, c, 12)
                check(all(sum(map(int, v)) <= cap for v in parts))
                cost, _ = replay(word, compile_groups(parts, cap), cap)
                check(cost >= ceil(word.count("1")/cap)-1)
            for length in (3, 7, 13, 30, 61):
                parts = [word[i:i+length] for i in range(0, n, length)]
                cost, depth = replay(word, compile_groups(parts, cap), cap)
                check(depth <= 16 and cost >= ceil(word.count("1")/cap)-1)
    print("16 fixed-offset Kraft and 40 height-limited traces replayed at length", n)


if __name__ == "__main__":
    small_cases()
    larger_cases()
