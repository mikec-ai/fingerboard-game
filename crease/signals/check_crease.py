"""Reproduce the Crease signal experiments. Python 3.10+, standard library.
Run with python3 check_crease.py. This uses backward search on vertex positions.
The separate interactive page uses forward search on panel centers.
"""
from collections import Counter, defaultdict
from functools import cache
from itertools import product


def corr(word):
    return tuple(sum(1 if a == b else -1 for a, b in zip(word, word[d:]))
                 for d in range(len(word)))


def fast(word):
    doubled = word * 2
    return all(len(set(doubled[i::2])) == 2 for i in (0, 1))


def margin(word):
    """Fewest sign flips in a single period needed to fail the parity test."""
    n = len(word)
    x = [1 if a == 'M' else -1 for a in word]
    dc = abs(sum(x))
    nyquist = abs(sum(x[::2]) - sum(x[1::2]))
    return (n - dc) // 2 if n % 2 else (n - dc - nyquist) // 4


@cache
def phases(n, strict):
    """List useful one-phase geometries. Bits encode marks 1..n.

    Reflecting world coordinates and reversing sense exchanges left and right,
    so each turn can move the left side. A turn with no straight crossings
    is either idle or reflects the entire image. Omit it. A phase using as
    many turns as marks touched can be replaced with singleton phases.
    """
    result = []

    def visit(x, used, steps):
        for h in set(x[1:-1]):
            # Include the guards themselves and the unbounded exterior rays.
            if ((h - x[0]) * (x[1] - x[0]) <= 0 or
                    (h - x[-1]) * (x[-2] - x[-1]) <= 0):
                continue
            up = down = 0
            contact = False
            for j in range(1, n+1):
                if x[j] != h:
                    continue
                if x[j-1] == x[j+1]:
                    contact = True
                elif x[j-1] < x[j+1]:
                    up |= 1 << (j-1)
                else:
                    down |= 1 << (j-1)
            fresh = up | down
            if not fresh or (strict and contact):
                continue
            assert not fresh & used
            hits = used | fresh
            path = steps + ((fresh, up),)
            if len(path) < hits.bit_count():
                result.append((hits, path))
            visit([h + abs(v-h) for v in x], hits, path)

    visit(list(range(n+2)), 0, ())
    return result


@cache
def optimum(word, strict):
    n = len(word)
    target = sum(1 << j for j, sign in enumerate(word) if sign == 'M')
    options = phases(n, strict)

    @cache
    def price(left):
        # Only positions outside the already fixed suffix remain constrained.
        best = left.bit_count()  # singleton phases
        # A single late correction can make a longer early phase feasible.
        # The all-singleton upper bound alone would miss these mixtures.
        bits = left
        while bits:
            bit = bits & -bits
            bits -= bit
            best = min(best, 1 + price(left ^ bit))
        for mask, steps in options:
            if len(steps) >= min(best, (left & mask).bit_count()):
                continue
            # Each turn has two senses. All still-needed hits must agree on one.
            if all(((target ^ up) & fresh & left) in (0, fresh & left)
                   for fresh, up in steps):
                best = min(best, len(steps) + price(left & ~mask))
        return best

    return price((1 << n)-1)


def negative(word):
    return word.translate(str.maketrans('MV', 'VM'))


def golay(n):
    # Normalize independent global signs, then remove pair order.
    groups = defaultdict(list)
    for tail in product('MV', repeat=n-1):
        w = 'M' + ''.join(tail)
        groups[corr(w)[1:]].append(w)
    return [(u, v) for key, words in groups.items()
            for u in words for v in groups.get(tuple(-x for x in key), ()) if u < v]


def main():
    for n in range(1, 17):
        for letters in product('MV', repeat=n):
            w = ''.join(letters)
            assert fast(w) == (margin(w) > 0)
    print('Spectral test agrees on every word of lengths 1 through 16.')
    for n in range(1, 10):
        classes = defaultdict(set)
        for letters in product('MV', repeat=n):
            w = ''.join(letters)
            classes[corr(w)].add(min(w, w[::-1], negative(w), negative(w[::-1])))
        assert sum(len(g) > 1 for g in classes.values()) == int(n == 9)
    for strict in (True, False):
        print('Strict' if strict else 'Contact allowed')
        for a, b, expected in [('MVVVMMVMM', 'MVVMVVVMM', (5, 6)),
                               ('VVMMVVMVMMMM', 'VVMVVMVVVMMM', (7, 7) if strict else (6, 7))]:
            assert corr(a) == corr(b)
            costs = (optimum(a, strict), optimum(b, strict))
            assert costs == expected
            print(a, b, costs, corr(a))
        histogram = Counter(optimum(''.join(w), strict) for w in product('MV', repeat=9))
        assert histogram == ({5:136, 6:316, 7:56, 8:4} if strict else
                             {4:24, 5:192, 6:240, 7:52, 8:4})
        print('All nine-mark costs', sorted(histogram.items()))
        for n in (8, 10):
            pairs = golay(n)
            totals = Counter(optimum(u, strict) + optimum(v, strict) for u,v in pairs)
            assert totals == ({10:20, 12:4} if n == 8 else ({13:8,12:8} if strict else {12:16}))
            print('Golay length', n, 'total cost and pair count', sorted(totals.items()))
        for a, b, cost in [('MMVMVMMM','MMMVVMVV',10), ('MMMMVMMV','MMVVVMVM',12)]:
            assert all(x+y == 0 for x,y in zip(corr(a)[1:],corr(b)[1:]))
            assert optimum(a, strict) + optimum(b, strict) == cost

    # Sharp example of the margin bound at N = 128.
    a = b = 'M'
    for _ in range(5):
        a, b = a+b, a+negative(b)
    def weave(u, v):
        return ''.join(x+y for x,y in zip(u,v))
    a, b = weave(a,b), weave(a,negative(b))
    a, b = a+b, a+negative(b)
    assert all(x+y == 0 for x,y in zip(corr(a)[1:],corr(b)[1:]))
    assert len(a) == 128 and margin(a) == 24
    print('Length 128 example, minimum flips to fail:', margin(a))


if __name__ == '__main__':
    main()
