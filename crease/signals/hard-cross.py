"""Explicit de Bruijn words with a local parity obstruction. Python 3.10+.

Import word(n) for M/V text. Executing --word N prints just that text.
Default invocation challenges both the construction and the lower bound.
"""


def euler(order, vertex, allowed):
    """Initial edge symbols of an Euler circuit, trying 0 before 1."""
    mask = (1 << (order - 1)) - 1
    branch = bytearray(mask + 1)
    stack = [(vertex, 0)]
    reverse = []
    while stack:
        v, entering = stack[-1]
        if branch[v] == 2:
            reverse.append(entering)
            stack.pop()
        else:
            e = 2*v + branch[v]
            branch[v] += 1
            if allowed(e):
                stack.append((e & mask, e >> (order - 1)))
    return ''.join('MV'[b] for b in reverse[-2::-1])


def cycle(j):
    """Order 2j. The prefix of length 2*(2**j - 1) has all even sites M."""
    if j < 1:
        raise ValueError('positive exponent required')
    # All j-bit words except zero, interspersed with zeroes, then one loop.
    nonzero = euler(j, 0, bool)
    first = ''.join(c+'M' for c in nonzero) + 'M'
    # The remaining words contain a one on each parity.
    even = (4**j-1)//3
    odd = 2*even
    rest = euler(2*j, 1, lambda e: (e & even) and (e & odd))
    return first + rest


def exponent(n):
    if n < 1:
        raise ValueError('positive length required')
    return max(1, ((n-1).bit_length()+1)//2)


def word(n):
    return cycle(exponent(n))[:n]


def phase_template(n, turns):
    # Independent direct material trajectory including both guards.
    pos = list(range(n+2))
    ink = ['?']*(n+2)
    for h in turns:
        assert pos[0] < h
        if h != turns[0]:
            assert pos[-1] < h
        assert h <= n
        assert pos[h] == h
        for i in range(1, n+1):
            if pos[i] == h:
                assert ink[i] == '?' and pos[i-1] != pos[i+1]
                ink[i] = 'M' if pos[i-1] < pos[i+1] else 'V'
        pos = [min(x, 2*h-x) for x in pos]
    return ''.join(ink[1:-1])


def rank_counterexample():
    # An N by N row-major array indexed by sites 1..N^2.
    for e in range(1, 8):
        N = 1 << e
        axes = [(N+1)*(1 << j) for j in reversed(range(e))]
        mask = phase_template(N*N, axes)
        nonzero = {(i//N, i % N) for i, c in enumerate(mask) if c != '?'}
        # Row r+1 and column r for r=0,...,N-2. Signs irrelevant.
        assert nonzero == {(r+1, r) for r in range(N-1)}
    print('Rank counterexample:', e, 'strict turns, real rank', N-1)


def capacity(c):
    # Upper bound on how much a monochromatic parity interval can gain
    # in c turns, growing backwards from a suffix of complete phases.
    d = [0]
    for b in range(1, c+1):
        d.append(max(min(d[b-k] + (1 << (k-1)), 2*d[b-k]+k)
                     for k in range(1, b+1)))
    return d


def local_size(n):
    return min(n//2, (1 << exponent(n))-1)


def challenge_cycles():
    for j in range(1, 11):
        s = cycle(j)
        n = 4**j
        assert len(s) == n
        # Base-two rolling test across the cyclic join.
        window = 0
        seen = bytearray(n)
        for i, c in enumerate(s + s[:2*j-1]):
            window = (2*window+(c == 'V')) % n
            if i+1 >= 2*j:
                assert not seen[window]
                seen[window] = 1
        assert all(seen)
        h = local_size(n)
        assert s[1:2*h:2] == 'M'*h
        # The complete word has neither parity monochromatic.
        if j >= 2:
            assert all(set(s[q::2]) == {'M', 'V'} for q in [0, 1])
        # A one-bit perturbation spoils exact cyclic coverage by imbalance.
        bad = ('M' if s[0] == 'V' else 'V') + s[1:]
        assert bad.count('M') != n//2
        print(n, 'cyclic windows at length', 2*j,
              'restricted even sites', h, 'necessary turns', lower(h))


def lower(h):
    # This returns the first budget allowed by the relaxation. It can
    # underestimate the actual number of turns.
    if h == 0:
        return 0
    m = h.bit_length()
    return next(i for i, d in enumerate(capacity(2*m*m+1)) if d >= h)


def challenge_phases():
    from check_crease import phases, optimum
    from itertools import product
    count = 0
    for n in range(1, 13):
        w = word(n)
        H = local_size(n)
        assert w[1:2*H:2] == 'M'*H
        for strict in [False, True]:
            if n <= 9:
                assert optimum(w, strict) >= lower(H)
            for _, steps in phases(n, strict):
                # The analyzer omits phases replaceable by singletons.
                for t, (mask, up) in enumerate(steps):
                    hits = [i+1 for i in range(n) if mask >> i & 1]
                    assert len(hits) <= 1 << t
                    assert len({x % 2 for x in hits}) == 1
                    signs = [up >> (x-1) & 1 for x in hits]
                    assert all(a != b for a, b in zip(signs, signs[1:]))
                for chosen in product((0, 1), repeat=len(steps)):
                    s = ['?']*n
                    for (mask, up), sense in zip(steps, chosen):
                        for i in range(n):
                            if mask >> i & 1:
                                assert s[i] == '?'
                                s[i] = 'MV'[(up >> i & 1) ^ sense]
                    s = ''.join(s)
                    count += 1
                    for width in range(1, n+1):
                        f = {s[i:i+width] for i in range(n-width+1)}
                        assert len(f) <= 1 + 2*len(steps)*width
                    for i in range(2, n+1, 2):
                        a = s[1:i:2]
                        assert a.count('M') <= 2**(len(steps)-1)
                        assert a.count('M') <= a.count('V')+len(steps)
    print('Signed useful phases through n=12 across both tip rules', count)


def restricted():
    # Budget implied by short-phase counting and the product bound
    # for at most p phases longer than t. All arithmetic is integral.
    def bound(n, p, t=2):
        width = 2*exponent(n)
        def possible(k):
            covered = k*((1 << t)-1)//t
            return (n-width+1-width*covered)*p**p <= (p+2*k*width)**p
        lo, hi = -1, n
        while hi > lo+1:
            mid = (lo+hi)//2
            if possible(mid):
                hi = mid
            else:
                lo = mid
        return hi
    print('n, lower bound with unrestricted resets, then at most 1,2,3 phases longer than two')
    for j in (4, 8, 10, 16, 25):
        n = 4**j
        b = lower(local_size(n))
        print(n, b, *(max(b, bound(n, p)) for p in (1, 2, 3)))


if __name__ == '__main__':
    import sys
    if len(sys.argv) == 3 and sys.argv[1] == '--word':
        print(word(int(sys.argv[2])))
    elif len(sys.argv) == 1:
        challenge_cycles()
        challenge_phases()
        rank_counterexample()
        restricted()
    else:
        raise SystemExit('Usage: hard-cross.py [--word N]')
