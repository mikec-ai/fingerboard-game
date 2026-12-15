"""Exhaustive binary adder and causal tag checks for bridge.md."""
from itertools import combinations, combinations_with_replacement, product
from math import comb


# Polynomial basis, coefficient of X^i at bit i. Check each field below.
MOD = (None, 3, 7, 11, 19, 37, 67, 131, 283)


def multiply(x, y, n):
    result = 0
    while y:
        if y & 1:
            result ^= x
        x <<= 1
        if x >> n:
            x ^= MOD[n]
        y >>= 1
    return result


def bits(x, n):
    return tuple((x >> i) & 1 for i in range(n))


def checks(x, n, h):
    square = multiply(x, x, n)
    for _ in range(h - 1):
        x = multiply(x, square, n)
        yield from bits(x, n)


def bit_sums(words):
    return tuple(map(sum, zip(*words)))


def blocks():
    for n in range(1, len(MOD)):
        alphabet = range(1 << n)
        for x in alphabet[1:]:
            assert len({multiply(x, y, n) for y in alphabet}) == len(alphabet)

    for h, largest in ((2, 8), (3, 6), (4, 5)):
        total = repeated = 0
        for n in range(1, largest + 1):
            # Study 026 projection test specialized to binary messages.
            q = (2 * h).bit_length() - 1
            subsets = [sum(1 << i for i in indices) for d in range(2, q + 1)
                       for indices in combinations(range(n), d)]
            bch, projections = [], []
            for x in range(1 << n):
                bch.append(bits(x, n) + tuple(checks(x, n, h)))
                projections.append(bits(x, n) + tuple(int(x & s == s) for s in subsets))
            for code in (bch, projections):
                outputs = set()
                for group in combinations_with_replacement(code, h):
                    outputs.add(bit_sums(group))
                assert len(outputs) == comb(len(code) + h - 1, h), (h, n)
            total += len(outputs)
            repeated += len(outputs) - comb(1 << n, h)
        print(f"h={h}, n=1..{largest}, {total} multisets, {repeated} with repeats")

    # A doubled rectangle survives XOR, even with all the raw bit counts.
    words = [bits(x, 2) + tuple(checks(x, 2, 4)) for x in range(4)]
    a, b = (bit_sums(words[x] for x in row) for row in ((0, 0, 3, 3), (1, 1, 2, 2)))
    assert a != b and a[:2] == b[:2]
    assert all((x - y) % 2 == 0 for x, y in zip(a, b))
    print("XOR control", a, b)


def replay(paths, depth, paired=True):
    """Observe only column multisets and compare with actual prefix pairs."""
    registry = {}
    for ((x, a), (y, b)) in combinations_with_replacement(paths, 2):
        if paired:
            reading = tuple(tuple(sorted(col)) for col in zip(a, b))
        else:
            reading = tuple((tuple(sorted((i, j))), u + v)
                            for (i, u), (j, v) in zip(a, b))
        prefixes = tuple(sorted((x[:depth], y[:depth])))
        if registry.setdefault(reading, prefixes) != prefixes:
            return False
    return True


def rectangle():
    # Exhaust all tables allowing the second tag to inspect the current choice.
    expected = {(3, 2): [24, 12, 0], (4, 2): [24, 0, 0], (5, 2): [0, 0, 0],
                (3, 3): [48, 12, 0], (3, 4): [0, 0, 0], (2, 5): [192, 0, 2]}
    for (size, width), counts in expected.items():
        successes = [0, 0, 0]
        for tag in product(range(2), repeat=width * size):
            paths = [((i, j), ((i, 0), (j, tag[width*i+j])))
                     for i, j in product(range(size), range(width))]
            ok = replay(paths, 2)
            successes[0] += ok
            successes[1] += replay(paths, 2, paired=False)
            successes[2] += ok and all(tag[j::width] == tag[::width] for j in range(1, width))
        assert successes == counts, ((size, width), successes)
        print(f"L=({size},{width}), paired, separate, past-only", successes)

    # At m=4 attain the bound with two further ternary differences.
    for classes in (2, 4):
        paths = []
        for x in product(range(classes * 9), range(2), range(2), range(2)):
            label, j = x[:2]
            head, suffix = divmod(label, 9)
            tag = (head >> j) & 1 if classes == 4 else head
            tail = tuple(int(v == j) for v in divmod(suffix, 3))
            paths.append((x, tuple(zip(x, (0, tag, *tail)))))
        assert replay(paths, 2)
        assert not replay([(x, y[:-1]) for x, y in paths], 2)
        print(f"t=2, m=4, L1={classes * 9}, {comb(len(paths)+1, 2)} pairs")


def schedule():
    # h=2, variable fresh widths. All continuations count.
    sizes = (3,) + (2,) * 7
    paths = []
    for x in product(*map(range, sizes)):
        raw = bits(x[0], 2) + x[1:]
        tags = [0]
        for n in (1, 2, 4):
            assert n <= len(tags)
            value = sum(v << i for i, v in enumerate(raw[:n]))
            tags.extend(checks(value, n, 2))
        assert len(x) == len(tags)
        paths.append((x, tuple(zip(x, tags))))
    assert replay(paths, 3)
    assert not replay([(x, y[:4]) for x, y in paths], 3)
    print(f"t=3, m=8, {comb(len(paths)+1, 2)} pairs")


def old_schedule():
    # h=2, d=1, first primes 5, 11, 17 give two choices at levels 2, 3.
    # The prime bounds guarantee that both later tags fit at 8 and 27.
    # A coded prefix is in bijection with the raw one.
    paths = []
    for u, v in product(range(2), repeat=2):
        raw = (0, u, v) + (0,) * 24
        coded = []
        for j, letter in enumerate(raw, 1):
            d = sum(k**3 <= j for k in range(1, 4)) if j > 1 else 0
            coded.append((letter, raw[:d]))
        paths.append((raw, coded))
    assert not replay([(x, y[:26]) for x, y in paths], 3)
    assert replay(paths, 3)
    print("Full prefix control separates the crossed pair at 27")


def wider_tags():
    # Cost only, with h=2 and i fresh bits in slot i. Send ready jobs in order.
    next_depth = 1
    ready = sent = 0
    thresholds = {}
    r = 1
    for j in range(1, 23022):
        while r**3 < j*j:
            r += 1
        if j == next_depth + 1:
            ready += next_depth * (next_depth + 1) // 2
            thresholds[next_depth] = ready
            next_depth *= 2
        after = min(ready, sent + r)
        if j in (157, 23021):
            depth = 64 if j == 157 else 4096
            assert sent < thresholds[depth] <= after
            print(f"Wider tags, depth {depth} block finishes at {j}")
        sent = after


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without optimization so assertions execute")
    blocks()
    rectangle()
    schedule()
    old_schedule()
    wider_tags()
