"""Check the reversible table writer and an independent circuit enumerator.

Python 3.10+, standard library only. Bits at addresses 0 through 2**n-1
correspond to little-endian positions of the integer encoding a table.
A gate is (target, control, ...). No scratch is assumed precomputed.
"""
from collections import defaultdict
from itertools import combinations, product
from random import Random


def book(n, row_bits, code, cutoff, rate, pin_mode):
    """Construct every eligible mask before seeing any particular table.

    code maps fixed-size binary strings to positive integer lengths.
    rate is a pair (a,b) representing c=a/b, or None for uncapped.
    """
    k = len(next(iter(code)))
    size = 2**row_bits
    assert k >= 1 and len(code) == 2**k and all(len(w) == k for w in code)
    assert sum(2**(max(code.values())-v) for v in code.values()) <= 2**max(code.values())
    assert not (rate and pin_mode) and row_bits <= n
    score = {w: max(v, (w.count('1')*rate[1]+rate[0]-1)//rate[0] if rate else 0)
             for w,v in code.items()}
    assert 0 < min(score.values()) <= max(score.values()) <= cutoff <= n
    prep = []
    wires = n + 1

    def fresh():
        nonlocal wires
        wires += 1
        return wires - 1

    def select(bits):
        root = fresh()
        prep.append((root,))
        level = [root]
        for bit in reversed(bits):
            new = []
            for i in level:
                left, right = fresh(), fresh()
                prep.extend(((right, i, bit), (left, i), (left, right)))
                new.extend((left, right))
            level = new
        return level

    hi = select(range(row_bits, n))
    lo = select(range(row_bits))
    masks = {}
    def add(start, w):
        j = fresh()
        for index, flag in enumerate('1' * start + w + '1' * (size-start-len(w))):
            if flag == '1' and (pin_mode or start <= index < start+len(w)):
                prep.append((j, lo[index]))
        masks[start, w] = j

    def extend(start, w, price):
        if w:
            add(start, w)
        for block, delta in score.items():
            if price + delta <= cutoff and start+len(w)+k <= size:
                extend(start, w+block, price+delta)

    for start in range(size):
        extend(start, '', 0)
        if k > 1:
            add(start, '0')
            add(start, '1')

    def readout(table, offset):
        out = []
        for z, row in enumerate(hi):
            w = ''.join(str((table >> (z*size+i)) & 1) for i in range(size))
            idx = [i for i in range(size-k+1) if (z*size+i) % k == offset]
            phrases = [(s, w[s]) for s in range(idx[0] if idx else size)]
            i = 0
            while i < len(idx):
                start, total = idx[i], 0
                while i < len(idx) and total + score[w[idx[i]:idx[i]+k]] <= cutoff:
                    total += score[w[idx[i]:idx[i]+k]]
                    i += 1
                phrases.append((start, w[start:idx[i-1]+k]))
            if idx:
                phrases.extend((s, w[s]) for s in range(idx[-1]+k, size))
            ids = [masks[item] for item in phrases]
            if pin_mode:
                out.append((n, row, *ids))
            else:
                out.extend((n, row, j) for j in ids)
        return out
    return prep, readout, wires


def run(n, table, p, v, width, rate, pin_mode, damage=False):
    """Independently simulate every address for target initially 0 and 1."""
    N = 1 << n
    ones = (1 << (2*N))-1
    state = []
    for bit in range(n+1):
        state.append(sum(1 << j for j in range(2*N) if j & (1 << bit)))
    state += [0]*(width-len(state))
    expected = state.copy()
    expected[n] ^= table | (table << N)
    assert all(n not in g for g in p)
    assert all(g[0] == n for g in v)
    for g in p + v + list(reversed(p))[int(damage):]:
        assert len(g) == len(set(g)) and (pin_mode or len(g) <= 3)
        val = ones
        for ctrl in g[1:]:
            val &= state[ctrl]
        if g[0] == n and rate:
            assert val.bit_count()*rate[1] <= 2*n*rate[0], 'support'
        state[g[0]] ^= val
    assert state == expected, 'circuit'
    return (2*sum(map(len,p))+sum(map(len,v))) if pin_mode else (2*len(p)+len(v))


def omitted(n, table, p, v, width, j):
    """Simulate a missing readout separately, one input row at a time."""
    failures = 0
    for i in range(1 << n):
        bits = [(i >> k) & 1 for k in range(width)]
        initial = bits.copy()
        for target, *ctrl in p + v[:j] + v[j+1:] + p[::-1]:
            if all(bits[k] for k in ctrl):
                bits[target] ^= 1
        failures += bits[n] != ((table >> i) & 1)
        bits[n] = 0
        assert bits == initial
    return failures


def paired(d):
    """Omit the MSB from the row index, and include it in the low mask."""
    B, n = 8, 4 + d.bit_length() - 1
    H = n if d == 2 else n*(2*d-1)//2
    # Two rows per lane. Address bits n−1..4 (lane), 3 (row), 2..0 (slot).
    p = [(n+1,3), (n+2,), (n+2,3)]
    width = n+3
    def mask(bits, v, row):
        nonlocal width
        m = width
        width += 1
        for addr in range(B*d):
            if bits >> addr & 1:
                prev = None
                for i, bit in enumerate([0,1,2,*range(4,n)]):
                    literal = width
                    width += 1
                    if not (addr >> i & 1):
                        p.append((literal,))
                    p.append((literal,bit))
                    if prev is not None:
                        p.append((width,prev,literal))
                        prev = width
                        width += 1
                    else:
                        prev = literal
                p.append((m,prev))
        v.append((n,row,m))
    v = []
    word = 0x0ff0
    for row in range(2):
        block = (word >> (row*B)) & 255
        start, filled = len(v), 0
        for pos in range(0,B,n-1):
            chunk = block & (((1<<(n-1))-1) << pos)
            extra = min((d-1)*B-filled,H-chunk.bit_count())
            mask(chunk | (((1<<extra)-1) << (B+filled)),v,n+1 if row else n+2)
            filled += extra
        while filled < (d-1)*B:
            extra = min((d-1)*B-filled,H)
            mask(((1<<extra)-1) << (B+filled),v,n+1 if row else n+2)
            filled += extra
        assert len(v)-start == max(2,((d-1)*B+block.bit_count()+H-1)//H)
    table = word | (((1 << ((d-1)*16))-1) << 16)
    cost = run(n,table,p,v,width,(H,n),False)
    missed = [omitted(n,table,p,v,width,j) for j in range(len(v))]
    assert max(missed) <= H and sum(missed) == table.bit_count()
    print(d,'lanes: readouts, cost with cleanup, deletion sizes',len(v),cost,missed)


def layer_check():
    """Compare canonical layering with direct action on every input."""
    W = 3
    gates = [(t,*ctrl) for t in range(W) for k in range(3)
             for ctrl in combinations([i for i in range(W) if i != t], k)]
    perms = {g: tuple(x ^ ((all(x >> i & 1 for i in g[1:])) << g[0])
                      for x in range(1 << W)) for g in gates}
    def action(gs):
        y = tuple(range(1 << W))
        for g in gs:
            y = tuple(perms[g][x] for x in y)
        return y
    keys = set()
    for sequence in product(gates, repeat=4):
        layer = defaultdict(list)
        last = [0]*W
        for g in sequence:
            j = max(last[i] for i in g) + 1
            layer[j].append(g)
            for i in g:
                last[i] = j
        for j in range(2, len(layer)+1):
            assert all(any(set(g) & set(h) for h in layer[j-1]) for g in layer[j])
        key = tuple(tuple(sorted(layer[j])) for j in range(1,len(layer)+1))
        assert action(sequence) == action(g for group in key for g in group)
        keys.add(key)
    assert action([(0,), (1,0)]) != action([(1,0), (0,)])
    print(f'Layers: {len(gates)**4} sequences, {len(keys)} encodings. Global reordering fails.')


def main():
    layer_check()
    paired(2)
    paired(4)
    rng = Random(2731)
    code = {'00':1, '10':2, '01':3, '11':3}
    cases = [(3, 2, {'0':1, '1':1}, 2, list(range(256))),
             (5, 3, code, 4, [0, 2**32-1, 0x5a5a5a5a] + [rng.getrandbits(32) for _ in range(100)]),
             (7, 5, code, 6, [rng.getrandbits(128) for _ in range(100)])]
    for n, bits, code, cutoff, tables in cases:
        for pin in (True,False):
            cap = None if pin else (1,2)
            p, emit, width = book(n,bits,code,cutoff,cap,pin)
            costs = [run(n,t,p,emit(t,d),width,cap,pin)
                     for t in tables for d in range(len(next(iter(code))))]
            print(n,'pins' if pin else 'gates',len(costs),'checks. Total cost',min(costs),max(costs))
    p, emit, width = book(3,2,{'0':1,'1':1},2,None,False)
    v = emit(255,0)
    p0, emit0, width0 = book(3,2,{'0':1,'1':1},2,(1,2),False)
    v0 = emit0(255,0)
    assert {omitted(3,255,p0,v0,width0,j) for j in range(len(v0))} == {1}
    assert {omitted(3,255,p,v,width,j) for j in range(len(v))} == {2}
    print('Deleting one readout, eight all-one entries: 1 error capped, 2 uncapped.')
    for failure, cap, bad, read in [('support',(1,2),False,v), ('circuit',None,True,v),
                                     ('circuit',None,False,v[1:])]:
        try:
            run(3,255,p,read,width,cap,False,damage=bad)
        except AssertionError as exc:
            assert str(exc) == failure
        else:
            raise AssertionError('negative control passed')
    print('Detected uncapped firing, incomplete cleanup and missing readout.')


if __name__ == '__main__':
    main()
