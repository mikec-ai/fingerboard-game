"""Exact finite controls for circuits.md. Run with Python 3.10+ and assertions enabled."""
from itertools import product
from math import log, log2, sqrt

# Two two-bit prefix codes of lengths 1, 2, 3, 3 in opposite order.
# The oracle checks actual width-8 rows with budget m=5, independently
# of the large-n choice of m. A charged leaf may hit at most two addresses.
LENGTHS = ((1, 2, 3, 3), (3, 3, 2, 1))
WIDTH = 8
M = 5


def compile_word(word, cut, phase, capped):
    """Build a fan-in-two netlist, keeping only the local tables actually used."""
    n = len(word).bit_length() - 1
    gates = []

    def emit(op, x, y):
        gates.append((op, x, y))
        return n + 1 + len(gates)  # n and n+1 are constant zero and one

    def fold(op, wires):
        if not wires:
            return n + int(op == '&')
        out = wires[0]
        for wire in wires[1:]:
            out = emit(op, out, wire)
        return out

    neg = [emit('!', i, i) for i in range(n)]

    def equals(bits, offset):
        return fold('&', [i if val == '1' else neg[i]
                          for i, val in enumerate(bits, offset)])

    low = [equals(f'{j:03b}', n-3) for j in range(WIDTH)]
    masks = {}
    terminals = []
    for row in range(len(word) // WIDTH):
        start, end = row * WIDTH, (row+1) * WIDTH
        high = equals(f'{row:0{n-3}b}', 0)
        groups = []
        for i, (a, b) in enumerate(((0, cut), (cut, len(word)))):
            a, b = max(start, a), min(end, b)
            pos = a
            while pos < b:
                if pos % 2 != phase or pos+2 > b:
                    if word[pos] == '1':
                        groups.append(low[pos-start])
                    pos += 1
                    continue
                left, charge = pos, 0
                while pos+2 <= b:
                    tile = word[pos:pos+2]
                    price = LENGTHS[i][int(tile, 2)]
                    if capped:
                        price = max(price, 2*tile.count('1'))
                    if charge + price > M:
                        break
                    charge += price
                    pos += 2
                assert left < pos
                support = tuple(x-start for x in range(left, pos) if word[x] == '1')
                if support not in masks:
                    masks[support] = fold('|', [low[x] for x in support])
                groups.append(masks[support])
        if not capped:
            groups = [fold('|', groups)]
        terminals.extend(emit('&', high, wire) for wire in groups)
    leaves = list(dict.fromkeys(terminals))
    return gates, leaves, fold('|', leaves)


def replay(word, circuit, capped):
    """Read the gate list on all addresses in parallel using integer truth tables."""
    size = len(word)
    n = size.bit_length() - 1
    full = (1 << size) - 1
    wires = [sum(((address >> j) & 1) << address for address in range(size))
             for j in reversed(range(n))] + [0, full]
    gates, leaves, out = circuit
    for op, left, right in gates:
        a, b = wires[left], wires[right]
        wires.append({'&': a & b, '|': a | b, '!': full ^ a}[op])
    if capped:
        assert all(wires[i].bit_count() <= 2 for i in leaves)
    return wires[out] == int(word[::-1], 2)


def verify_gates():
    count = 0
    # Every eight-bit half mirrored by reverse complement. Also a constant
    # and a single mismatch to expose missing row addressing and edge tiles.
    words = [f'{x:08b}' + f'{255-x:08b}'[::-1] for x in range(256)]
    words += ['1'*16, '0'*8+'1'+'0'*7]
    for word, cut, phase, capped in product(words, range(17), range(2), (False, True)):
        assert replay(word, compile_word(word, cut, phase, capped), capped)
        count += 1
    word = words[-1]
    gates, leaves, out = compile_word(word, 8, 1, True)
    # Replace each row selector by constant true. Output now has an extra one.
    for idx in leaves:
        op, _, low = gates[idx-6]
        assert op == '&'
        gates[idx-6] = (op, 5, low)
    assert not replay(word, (gates, leaves, out), True)
    print(f'{count} gate replays passed. Broken row addressing rejected.')


def verify_fair():
    # Direct sum over four joint probabilities, independent of f or its derivative.
    for power in (6, 10, 14, 18):
        e = 2.0 ** -power
        a = e**1.5 / sqrt(2*log(2))
        q = sqrt(e/(2*log(2)))
        masses = (1-q, q)
        mi = sum(p * log2(2*p/masses[y])
                 for x, y in product(range(2), repeat=2)
                 for p in [(masses[y]+(e if x == y else -e))/2])
        assert a <= mi < a*(1+2*sqrt(e))
        print(f'epsilon=2^-{power}, explicit max/A {max(mi, e*q)/a:.6f}, '
              f'charged upper/A {2*max(mi,e*q)/a:.6f}')


if __name__ == '__main__':
    verify_gates()
    verify_fair()
