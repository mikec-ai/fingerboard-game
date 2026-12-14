"""Check the normal sequence construction on an infinite strip.

Run python3 -B normal.py.  The generator emits only (axis, sense)
for right-to-left turns.  The interpreter sees no column or row data.
The probes are exhaustive for m=2 through 6, then deterministic samples.
"""


def bit(i, j):
    return (i >> j) & 1


def guard(i):
    return 1 if not i else 1 - bit(i, (i & -i).bit_length())


def target(m):
    def row(i):
        return [1 - bit(i, 0), guard(i)] + [bit(i, j) for j in range(m)]
    return [v for i in range(2**m) for v in row(i)]


def generate(m, length):
    B = m + 2
    rows = length // B
    cursor = 0
    for q in range(m, 1, -1):
        if not rows & (1 << q):
            continue
        for j in reversed(range(m)):
            fixed = {0, j}
            powers = [1 << u for u in reversed(range(q)) if u not in fixed]
            for residual in range(1 << len(fixed & set(range(q)))):
                index = cursor + bit(residual, 0)
                if 0 < j < q:
                    index += bit(residual, 1) << j
                a = B * index + 2 + j + sum(powers) * B // 2
                phase = [(a, 1)]
                for gap in powers:
                    a -= gap * B // 2
                    phase.append((a, 1))
                phase.append((a - 1, 1 - bit(index, j)))
                yield phase
        for i in (cursor, cursor + (1 << (q - 1))):
            yield [(B * i + 2, guard(i))]
        cursor += 1 << q
    for x in range(B * cursor, length):
        i, col = divmod(x, B)
        if col == 0:
            v = 1 - bit(i, 0)
        elif col == 1:
            v = guard(i)
        else:
            v = bit(i, col - 2)
        yield [(x + 1, v)]


def run(length, phases):
    memory = [None] * (length + 2)
    contacts, price = 0, 0
    for phase in phases:
        f = list(range(length + 2))
        for j, (a, s) in enumerate(phase):
            # Outside [0,length+1] the image recedes by one per site
            # on both rays after the first turn. The first turn is flat.
            assert a > f[0] and (j == 0 or a > f[-1]) and a <= max(f)
            hits = [i for i, z in enumerate(f) if z == a]
            assert hits and all(1 <= x <= length for x in hits)
            for x in hits:
                assert f[x - 1] != f[x + 1], 'old tip'
                memory[x] = s if f[x - 1] < f[x + 1] else 1 - s
                contacts += 1
            price += 1
            f = [a - abs(v - a) for v in f]
    return memory[1:-1], contacts, price


def main():
    for m in range(2, 9):
        w = target(m)
        B = m + 2
        probes = sorted({B * i - delta for i in range(1, 2**m + 1)
                         for delta in (0, 1) if i <= 40 or bin(i).count("1") <= 2 or i == 2**m - 1})
        if m <= 6:
            probes = range(1, len(w) + 1)
        for n in probes:
            result, contacts, cost = run(n, generate(m, n))
            assert result == w[:n]
            assert cost <= (4 * m * (m + 1) + 2) * (m - 1) + 4 * B
        assert contacts >= len(w) and cost <= 4 * m * (m + 1) + 2
        print(f'm={m} prefixes={len(probes)} full_length={len(w)} turns={cost} contacts={contacts}')
    # A simpler guard rule misses the odd class's setup on an even row.
    simpler = [1 - bit(i, 1) for i in range(4)]
    assert target(2)[1::4] == [1, 1, 1, 0] and simpler == [1, 1, 0, 0]
    print('The simpler guard fails at site 10.')
    # Mutate the final split. Body bits remain correct but a guard fails.
    phases = list(generate(2, 16))
    a, s = phases[-3][-2]
    phases[-3][-2] = (a, 1 - s)
    got, _, _ = run(16, phases)
    changed = [i + 1 for i, (a, b) in enumerate(zip(got, target(2))) if a != b]
    assert changed == [6, 14]
    print('Mutating the last split damages exactly sites 6 and 14.')


if __name__ == '__main__':
    main()
