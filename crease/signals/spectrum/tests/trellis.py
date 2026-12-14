"""Python 3.10+. Exhaustive finite controls for the spectral exploration note."""
from collections import Counter, defaultdict
from itertools import product


def advance(state, layers, word):
    for layer, bit in zip(layers, word):
        state = layer[2 * state + bit]
    return state


def depths(layers):
    # Max number of disjoint intervals with two different words per interval.
    table = [{0: 0}]
    for j in range(1, len(layers) + 1):
        values = defaultdict(int)
        for i, earlier in enumerate(table):
            for u, d in earlier.items():
                counts = Counter(advance(u, layers[i:j], word)
                                 for word in product(range(2), repeat=j-i))
                for v, count in counts.items():
                    values[v] = max(values[v], d + (count > 1))
        table.append(values)
    return table[-1]


def peak(layers, tag):
    # Independent brute force. Traverse each full path once, then sum tagged
    # integers as unordered pairs, without using the interval calculation.
    words = defaultdict(set)
    for bits in product(range(2), repeat=len(layers)):
        q = w = 0
        for row, bit in zip(layers, bits):
            w = w * 2 + bit
            q = row[q * 2 + bit]
        words[q].add(w)
    result = {}
    for q, group in words.items():
        sums = defaultdict(set)
        for x, y in product(group, repeat=2):
            a, b = 4*x + 1, 4*y + tag
            sums[a+b].add(tuple(sorted((a, b))))
        result[q] = max(map(len, sums.values()))
    return result


def trellises():
    stats = Counter()
    for layers in product(product(range(2), repeat=4), repeat=3):
        candidates = peak(layers, 3)
        claim = depths(layers)
        assert candidates.keys() == claim.keys()
        for q, d in claim.items():
            assert candidates[q] >= 2**d
            stats[d, candidates[q]] += 1
    print('4096 trellises, reached end states', sum(stats.values()))
    print('(depth, multiplicity), count', sorted(stats.items()))
    layers = [(0, 0, 0, 0)] * 3
    assert depths(layers)[0] == 3 and peak(layers, 3)[0] == 8
    assert peak(layers, 1)[0] == 4
    print('Forget all digits, tag both tails equally: peak falls from 8 to 4')


def square_control(p, n):
    # Ordered pairs of formal graph prefixes, truncated modulo t^n.
    # If 2r<n, the normalized square has two roots and r unconstrained digits.
    words = list(product(range(p), repeat=n))
    square = {x: tuple(sum(x[i]*x[k-i] for i in range(k+1)) % p
                       for k in range(n)) for x in words}
    def plus(x, y):
        return tuple((i+j) % p for i, j in zip(x, y))
    sums = Counter((plus(x,y), plus(square[x],square[y]))
                   for x,y in product(words, repeat=2))
    for x,y in product(words, repeat=2):
        r = next((i for i in range(n) if x[i] != y[i]), n)
        expected = 2*p**r if 2*r < n else p**(n//2)
        assert sums[plus(x,y), plus(square[x],square[y])] == expected
    print('p, n, pair count, multiplicity histogram', p,n,len(words)**2,
          sorted(Counter(sums.values()).items()))
    # Reject interleaving as a map preserving the first n output coefficients.
    def interleave(x):
        return sum((p*a+b)*p**(2*(n-1-i)) for i,(a,b)
                   in enumerate(zip(x, square[x])))
    seen = {}
    for x,y in product(words, repeat=2):
        k = interleave(x) + interleave(y)
        s = plus(x,y), plus(square[x],square[y])
        if k in seen and seen[k][2] != s:
            print('Equal integer sum, unequal formal sums', k, seen[k], (x,y,s))
            return
        seen[k] = (x,y,s)
    raise AssertionError('Missing carry witness')


if __name__ == '__main__':
    trellises()
    square_control(3, 4)
