"""Integer certificate for the follow-up experiment. No LP solver required.

The lift to every t and the connection to strict physical phases are hand
arguments in Parity.md. They are outside the Lean audit in this directory.
"""
from check_strip import shortest, windows, simulate

CHEAP = '110111100'
COSTLY = '111101100'
TRIPLES = [(0, 1, 2), (3, 5, 7), (4, 6, 8)]
UNIT = 160
# The 9 runs of 12 weights align with the nine bits of COSTLY.
WEIGHTS = (
    132,136,140,144,148,152,156,157,157,158,158,159,
    159,160,160,160,160,160,160,160,156,156,152,152,
    148,148,140,132,127,126,125,124,123,122,121,120,
    120,120,116,116,112,112,108,108,100,92,84,76,
    28,32,36,37,37,38,38,39,39,40,40,40,
    64,68,72,76,80,84,88,96,100,104,108,112,
    116,120,124,128,132,136,132,124,116,108,100,92,
    68,72,76,80,84,88,92,96,100,104,108,108,
    104,104,100,100,96,96,92,92,88,88,84,84,
)


def expand(w, s):
    return ''.join(v*s for v in w)


def certificate(weights):
    assert len(weights) == 108 and all(0 <= x <= UNIT for x in weights)
    signs = expand(COSTLY, 12)
    checks = 0
    for i, a in enumerate(signs):
        for j in range(i+1, len(signs)):
            if a == signs[j]:
                continue
            # Within-bin offsets can round the midpoint either way.
            for k in {(i+j)//2, (i+j+1)//2}:
                assert weights[i]+weights[k]+weights[j] <= 2*UNIT, (i,k,j)
                checks += 1
    assert sum(weights) == 11640 and sum(weights)*4 == 291*UNIT
    return checks


def test():
    assert [shortest(w) for w in (CHEAP, COSTLY)] == [6, 7]
    assert sorted(j for p in TRIPLES for j in p) == list(range(9))
    for i, k, j in TRIPLES:
        assert i+j == 2*k and CHEAP[i] != CHEAP[j]
    for s in (1, 2, 3, 6, 12, 24, 36):
        a, b = expand(CHEAP, s), expand(COSTLY, s)
        for j in (0, 1):
            assert a[j::2].count('1') == b[j::2].count('1')
        for k in range(1, 2*s+2):
            assert windows(a, k) == windows(b, k)
        assert windows(a, 2*s+2) != windows(b, 2*s+2)
        ink = {}
        for i, k, j in TRIPLES:
            for h in range(1, s+1):
                row, height = simulate(9*s, [(k*s+h, int(CHEAP[k])), (j*s+h, int(CHEAP[j]))])
                assert height <= 4 and set(row) == {i*s+h, k*s+h, j*s+h}
                ink.update(row)
        assert ''.join(ink[i+1] for i in range(9*s)) == a
    checks = certificate(WEIGHTS)
    # Keep the total fixed while invalidating an active triple.
    corrupted = list(WEIGHTS)
    corrupted[0] += 1
    corrupted[-1] -= 1
    try:
        certificate(corrupted)
    except AssertionError as err:
        assert err.args
    else:
        raise AssertionError('expected an overpaid triple')
    print(f'{checks} midpoint inequalities passed. Sum {sum(WEIGHTS)}. Corruption rejected.')


if __name__ == '__main__':
    test()
