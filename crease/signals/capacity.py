"""Count distinct completed words. No numerical optimizer or periodicity assumption."""
from itertools import product
from collections import Counter
from check_crease import phases, margin, fast, optimum


def class_masks(m):
    """Alternating base signs on each 2-adic class and free class flips."""
    base = 0
    groups = [0]*m
    for j in range(1, 1 << m):
        v = (j & -j).bit_length() - 1
        groups[v] |= 1 << (j-1)
        base |= ((j >> (v+1)) & 1) << (j-1)
    return base, groups


def perfect(m):
    base, groups = class_masks(m)
    words = {base}
    for group in groups:
        words |= {w ^ group for w in words}
    return words


def predicted(m):
    n = (1 << m) - 1
    starts = perfect(m)
    one = starts | {w ^ (1 << j) for w in starts for j in range(n)}
    two = one | {w ^ (1 << j) for w in one for j in range(n)}
    radius_two = len(two)
    for w in starts:
        good = 0
        for i in range(n):
            for k in range(i+2, n, 2):
                if ((w >> i) ^ (w >> k)) & 1:
                    good += 1
                    two.add(w ^ (1 << i) ^ (1 << ((i+k)//2)) ^ (1 << k))
        assert good == (n*n-1)//8
    assert len(one) == (n+1)*(n-1)
    return starts, one, two, radius_two


def census(n, strict, limit):
    """All affordable schedules. Discard only branches lacking raw write capacity.

    One-phase vertex enumerator omits phases no better than singleton writes.
    One mask per turn carries both senses until final expansion. All required
    sites are initially blank. Later phases erase earlier contributions.
    """
    full = (1 << n) - 1
    options = [(1 << j, ((1 << j, 0),)) for j in range(n)]
    options.extend(phases(n, strict))
    options.sort(key=lambda item: -item[0].bit_count())
    words = [set() for _ in range(limit+1)]

    def visit(covered, turns):
        left = limit - len(turns)
        missing = n - covered.bit_count()
        if not missing:
            family = {0}
            # Enumerate every turn sense. Later visits overwrite earlier signs.
            for bits, plus in turns:
                family = {(w & ~bits) | v for w in family for v in (plus, bits ^ plus)}
            words[len(turns)].update(family)
        if left <= 0:
            return
        for mask, moves in options:
            rest = left - len(moves)
            if rest < 0 or mask.bit_count() + (1 << rest)-1 < missing:
                continue
            union = covered | mask
            if n - union.bit_count() <= (1 << rest)-1:
                visit(union, turns + moves)

    visit(0, ())
    for k in range(1, len(words)):
        words[k].update(words[k-1])
    assert all(0 <= w <= full for w in words[-1])
    return words


def margin_audit():
    """Independent multi-source distance on the single-bit-flip graph."""
    for n in range(1, 17):
        labels = [''.join(seq) for seq in product('MV', repeat=n)]
        queue = [i for i,w in enumerate(labels) if not fast(w)]
        distance = [-1]*len(labels)
        for i in queue:
            distance[i] = 0
        for i in queue:
            for j in range(n):
                other = i ^ (1 << j)
                if distance[other] == -1:
                    distance[other] = distance[i]+1
                    queue.append(other)
        assert distance == [margin(w) for w in labels]
    print('Exact edit distances through 16 verified by hypercube BFS')


def main():
    margin_audit()
    for strict in (True, False):
        for n in range(1, 10):
            # Sample all attainable costs using the backward recurrence.
            prices = Counter(optimum(''.join(w), strict) for w in product('MV', repeat=n))
            k = min(n, n.bit_length()+1)
            sets = census(n, strict, k)
            assert [len(a) for a in sets] == [sum(v for c,v in prices.items() if c<=j)
                                             for j in range(k+1)]
            print('n',n,'strict',strict,'minimum cost frequencies', sorted(prices.items()))
        assert optimum('MMMMMMM', strict) == 6
    for m in (3,4,5):
        n = (1 << m)-1
        p, a, b, ball = predicted(m)
        sets = census(n, True, m+2)
        assert not sets[m-1] and sets[m] == p and sets[m+1] == a
        if m >= 4:
            assert sets[m+2] == b
        print('n',n,'strict at budgets m..m+2:',*[len(s) for s in sets[m:]],
              'radius two',ball,'extra outside prediction',len(sets[m+2]-b))
        if m < 5:
            loose = census(n, False, m+1)
            print('n',n,'carried at m+1',len(loose[-1]),'outside radius one',len(loose[-1]-a))
    # Challenge the reviewer's closed-form refinement with actual bit strings.
    for m in range(4,8):
        N = 1 << m
        _, _, two, ball = predicted(m)
        assert ball == N * (N*N - 5*N + 2)//2
        assert len(two) == N * (5*N*N - 28*N + 16)//8
        print('Two-edit ball and two-turn count', N-1, ball, len(two))
        del two
    for n in range(4,32):
        full = [path for mask,path in phases(n,True) if mask == (1 << n)-1]
        assert len(full) == int(n & (n+1) == 0)
    print('One-phase rigidity checked through 31')


if __name__ == '__main__':
    main()
