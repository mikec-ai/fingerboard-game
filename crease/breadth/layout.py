"""Independent checks for arithmetic address changes and equal windows, paper p. 8."""
from collections import Counter
from itertools import product
from random import Random


def direct(data, d, r, g, spaced):
    # Values distinguish every input position, including copies of the fixed one.
    length = len(data)*d
    gap = (d-1)*r if spaced else g
    fillers = iter(range(len(data), length))
    result = [next(fillers) for _ in range(g)]
    for start in range(0, len(data), r):
        result.extend(range(start, start+r))
        result.extend(next(fillers) for _ in range(min(gap, length-len(result))))
    return result + list(fillers)


def address(i, length, d, r, g, spaced):
    n = length // d
    gap = (d-1)*r if spaced else g
    if i < g:
        return n+i
    group, local = divmod(i-g, r+gap)
    if group >= n//r:
        return i  # trailing ones after all data
    if local < r:
        return group*r+local
    return n + g + gap*group + local-r


def census(word, k):
    return Counter(word[i:i+k] for i in range(len(word)-k+1))


def check(bits, d, r, g):
    n = len(bits)*d
    original = bits+'1'*(n-len(bits))
    results = []
    for spacing in (True, False):
        mapping = [address(i,n,d,r,g,spacing) for i in range(n)]
        assert mapping == direct(bits,d,r,g,spacing)
        assert sorted(mapping) == list(range(n))
        results.append(''.join(original[i] for i in mapping))
    first, other = results
    for k in range(1,g+2):
        assert census(first,k) == census(other,k)
    return census(first,g+2) != census(other,g+2)


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('Use Python with assertions enabled')
    fails = sum(check(''.join(word),2,2,1) for word in product('01',repeat=8))
    assert fails > 0
    print('256 messages have identical counts through length two.',
          fails, 'break at length three.')
    # Many more addresses and growing guard lengths. These are finite tests.
    rng = Random(143)
    checked = 0
    for d in [2,4,8,16]:
        for r in [4,8,16,32,64]:
            for g in [1,int(r**0.5),r//2]:
                bits = ''.join(rng.choices('01', k=64*r))
                check(bits,d,r,g)
                checked += 2*len(bits)*d
    print('Address permutations checked at',checked,'positions in 120 layouts.')
