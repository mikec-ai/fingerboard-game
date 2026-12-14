"""Test full compiled words, actual intermediate phases and adverse controls."""
from collections import Counter
from itertools import product, combinations_with_replacement
from pathlib import Path
from random import Random
from runpy import run_path
from math import isqrt
import sys
from compiler import Trial, batch, compile_word, shortest, trials
from credit import eligible, select
from geometry import Illegal, sweep

SMALL = Trial((12,108,972), 0, 3, 5, 0, 512, 2, 3)
LARGE = Trial((72,648,5832), 0, 3, 5, 1, 96, 2, 3)


def local_checks():
    # Test credit drift before excluding scales. Numerators of a,b,c over 12.
    counter = Counter()
    for J in range(2, 6):
        for tau in range(2, 2*J+1):
            for a, ab, abc in combinations_with_replacement(range(13), 3):
                weights = (a, (ab-a)*tau, (abc-ab)*tau**2)
                if J*sum(weights) < 12*(J+1):
                    continue
                for j in range(J, 2*J):
                    for left in range(1, j+1):
                        for w in (1, 8*J*J-2*J*left):
                            value = sum(p*(w-1+2*J*min(i,left)) for i,p in enumerate(weights))
                            assert value >= 12*(w+1)
                            counter['drift'] += 1
                            counter['overshoot'] += bool(left == 1 and weights[2])
    assert counter['overshoot']
    print('Credit drift at extreme budgets', dict(counter))
    # The shortest group matters, even when another group's width fits.
    points = {129} | set(range(192,319))
    assert max(points)-min(points) < 8*64
    shift, base = shortest(points, 64)
    assert shift == 16 and base == {192,193}
    # Synthetic control. Here L and s are deliberately decoupled so that
    # a dense integer schedule can be exercised without astronomical words.
    N = 2**1799
    t, = trials(N, N//2, 0, 128, 256)
    assert (t.J, t.depth, t.new, min(t.widths)) == (2,2,3,128)
    assert not list(trials(N-2, N//2-1, 0, 128, 256))
    for n in (N, N-2):
        sparse, = trials(n, n//2-1, 0, 128, 256)
        assert (sparse.J, sparse.depth, sparse.new) == (0,6,1)
    # Exercise the sparse schedule at exact powers and adjacent budgets.
    for L in (8, 15, 16, 31, 40, 64, 257):
        for N in (113, 611, 2501):
            for m in (1, N//7, N//2):
                s = L.bit_length()
                P = L - L//isqrt(s)
                for t in trials(N,m,0,L,s):
                    assert t.k == t.J == 0
                    assert N**(1<<t.depth) <= (m**(1<<t.depth)) << P
                    assert N**(2<<t.depth) > (m**(2<<t.depth)) << P


def center_check():
    # Draw ordered (u,v) explicitly instead of evaluating the triangular law.
    rng = Random(1801)
    for _ in range(100):
        N = 41
        p = rng.sample(range(N), 20)
        S, R = set(p[:13]), set(p[13:])
        widths = [3, 7]
        good, a, b = eligible(S,R,N,widths,3)
        def weight(x):
            return a if x in S else b if x in R else 0
        def twice(c):
            return sum((21//w)**2*weight(c+x-y)*weight(c-x+y)
                       for w in widths for x in range(w) for y in range(w))
        assert good == [c for c in range(N) if 3*twice(c) >= 4*2*b*b*441]
    # Shortest-cell counts and even or odd fresh targets.
    S = set(range(500,1500))
    R = {x for x in S if x%4==0}
    S -= R
    for j in (3,4,5):
        path = []
        result = select(S,R,2048,SMALL.widths,3,3,j,path)
        assert result
        rs, centers = result
        for c in centers:
            sites = [c+r*s for r in rs for s in (-1,1)]
            assert set(sites) <= S | R and sum(x in S for x in sites) >= j


def witness():
    S, R = set(range(500,1500)), set()
    rows = []
    for i in range(3):
        phase, hits, radii, gaps, xs = batch(S,R,2048,2,'V',SMALL)
        assert radii == [4,36,324] and not gaps
        axes = [x for x,_,_ in phase]
        assert all(side == 'L' for _,side,_ in phase)
        writes = sweep(6*2048, axes, -1)
        assert all(x%3 == 1 for row in writes[:-3] for x in row)
        assert all(x%3 == (2 if orient>0 else 0)
                   for row in writes[-3:] for x,orient in row.items())
        forward = [[x for x,orient in row.items() if orient>0] for row in writes[-3:]]
        assert {x for row in forward for x in row} == {2+6*x for x in hits}
        assert len(hits & R) == (0,0,3)[i]
        bad = axes[:-1]+[2*axes[-2]-axes[-3]]
        try:
            sweep(6*2048,bad,-1)
        except Illegal as err:
            assert str(err) == 'contact'
        else:
            raise AssertionError('equal jumps escaped')
        rows.append(dict(axes=axes, forward=forward, counts=list(map(len,writes)),
                         reused=sorted(2+6*x for x in R & hits), bad=bad[-1]))
        R |= hits
        S -= hits
    return rows


def main(folder):
    replay = run_path(str(folder/'all-audit.py'))['replay']
    count = 0
    for j in range(11):
        for bits in product('MV', repeat=j):
            word = ''.join(bits)
            replay(word, compile_word(word))
            count += 1
    print('Exact default short replays', count)
    cases = [(2048,500,1500,SMALL,3), (12288,3000,9000,LARGE,1)]
    for N,lo,hi,settings,limit in cases:
        word = ['M']*(6*N)
        for i in range(lo,hi):
            word[1+6*i] = 'V'
        word = ''.join(word)
        stats = []
        def scaled(n,m,r,L,s):
            if n == N and len(stats) < limit:
                yield settings
        program = compile_word(word, schedule=scaled, stats=stats)
        turns = replay(word,program)
        assert len(stats) == limit
        if N == 2048:
            assert stats[-1] == (3,0,3,15,3)
            assert [p for p in program if len(p)==7 and p[0][1]=='L'] == [
                [(h,'L','M' if l < 4 else 'V') for l,h in enumerate(row['axes'])]
                for row in witness()]
        else:
            assert stats == [(3,1,2,24,0)]
        print('Scaled full replay', len(word), turns, stats)
        # Full program terminal corruption must be rejected.
        row = next(p for p in program if len(p)==7 and p[0][1]=='L')
        h,side,_ = row[-1]
        row[-1] = (h,side,'M')
        try:
            replay(word,program)
        except ValueError:
            pass
        else:
            raise AssertionError('spoiled terminal sign passed')
    rng = Random(1802)
    seen = Counter()
    for n in [3071,4097,8192,12288]:
        word = ''.join(rng.choices('MV',k=n))
        replay(word, compile_word(word))
        # A wide experimental margin means fully random words otherwise
        # fall back at every lane. Put the target minority inside the guards.
        bits = list(word)
        for i in range(0,n//6):
            bits[1+6*i] = 'V' if n//24 <= i < n//8 and rng.random()<.86 else 'M'
        word = ''.join(bits)
        stats = []
        def binary(*_):
            yield Trial((),0,1,1,1,32,2)
        replay(word,compile_word(word,schedule=binary,stats=stats))
        seen['binary'] += len(stats)
    assert seen['binary']
    print('Scaled binary packets',seen['binary'])


if __name__ == '__main__':
    if not __debug__:
        raise SystemExit('Run without -O')
    local_checks()
    center_check()
    main(Path(sys.argv[1]))
