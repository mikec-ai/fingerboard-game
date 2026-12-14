"""Independent challenges to the Thue–Morse odd phases. Python 3.10+.

Read the actual linearOddPath outputs from Node. The symbolic step also
checks the mathematical template with an unbounded block parameter.
"""
import json
import subprocess
from pathlib import Path


def sign(i):
    return i.bit_count() % 2


def paths():
    code = """
    import {linearOddPath} from './cubic-cross.mjs'
    console.log(JSON.stringify(Array.from({length:26},(_,i)=>linearOddPath(i+1))))
    """
    data = subprocess.check_output(['node', '--input-type=module', '-e', code],
                                   cwd=Path(__file__).resolve().parent)
    return dict(enumerate(json.loads(data), 1))


def replay(n, hinges):
    """Follow material vertices including both guards and every old tip."""
    x = list(range(n+2))
    todo = set(range(1, n+1, 2))
    wrong = 0
    # Decreasing right folds leave both guards pointing left after turn 1.
    for h in hinges:
        if h <= x[0] or h >= max(x):
            raise AssertionError('idle or left exterior')
        if h != hinges[0] and h <= x[-1]:
            return 'exterior', h
        for i in range(1, n+1):
            if x[i] == h and x[i-1] == x[i+1]:
                return 'contact', h, i
        for i in list(todo):
            if x[i] == h:
                wrong += sign(i-1) ^ sign(h-1) ^ (x[i-1] > h)
                todo.remove(i)
        x = [z if z <= h else 2*h-z for z in x]
    return 'legal', wrong, len(todo)


def clipping(program):
    # A phase finishing every odd site must pair the whole prefix about
    # its first hinge. Test mirror signs independently of the path.
    good = [k for k in range(1, 2049)
            if all(sign(i) != sign(k-1-i) for i in range(k//2))]
    assert good == [1, 2, 3, 5, 8, 32, 128, 512, 2048]
    cases = {1: [1], 3: [3, 1], 5: [5, 2, 1]}
    cases.update({4**m//2: program[m] for m in range(1, 7)})
    for k in good:
        for n in (2*k-1, 2*k):
            assert replay(n, cases[k]) == ('legal', 0, 0)
    print('One-phase mirror test through 2048 odd sites, witnesses for', good)


# Coordinates a*b+c, b=4**j/32 >= 8.
STAGE = [(48, 0), (36, 0), (36, -2), (28, 0), (27, 0), (27, -2), (16, 0)]
FRONT = {(20, 2), (20, 4), (24, 0), (32, -4), (32, -2), (32, 0),
         (48, -4), (48, -2), (64, 0)}
TAIL = [96, 72, 66, 65, 32, 24, 18, 17, 8, 7, 3, 1]


def closure(program):
    tips = FRONT
    upper = 64
    checked = 0
    for a, c in STAGE:
        if c == 0:
            for i in range(a, upper):
                j = 2*a-1-i
                assert 0 <= j < a and sign(i) != sign(j)
                checked += 1
        else:
            # The only moving odd coordinate a*b-1 loses the low bit
            # of its odd-site index in reflecting to a*b-3.
            assert c == -2 and upper == a
        upper = a
        new = {(a, c)}
        for i, j in tips:
            # Sign of (i-a)*b+j-c on the whole ray b>=8.
            d = 8*(i-a)+j-c
            if d > 0:
                assert i >= a
                new.add((2*a-i, 2*c-j))
            else:
                assert d < 0 and i <= a
                new.add((i, j))
        tips = new
    assert checked == 48
    assert tips == {(a//4, c) for a, c in FRONT}
    # Last step b=8 leaves a frontier evaluated at b=2.
    t = {2*i+j for i, j in FRONT}
    for h in TAIL:
        assert h not in t
        t = {h} | {h-abs(h-z) for z in t}
    for m in range(4, 27):
        middle = [a*(4**j//32)+c for j in range(m-1, 3, -1) for a, c in STAGE]
        assert program[m] == [4**m//2] + middle + TAIL
        assert len(program[m]) == 7*m-15
    print('48 coarse sign pairs, affine tip closure, actual paths m=4..26')


def deletions(program):
    for m in [5, 6, 8]:
        hinges = program[m]
        n = 4**m-1
        assert replay(n, hinges) == ('legal', 0, 0)
        # Both short displacements in the final seven-turn stage.
        edits = hinges if m < 8 else [286, 214, 216, 65]
        results = {h: replay(n, [i for i in hinges if i != h]) for h in edits}
        assert ('legal', 0, 0) not in results.values()
        assert results[286] == ('contact', 96, 288)
        assert results[214] == ('contact', 24, 216)
        assert results[216][0] == 'legal' and results[216][1] and not results[216][2]
        assert results[65][0:2] == ('legal', 0) and results[65][2]
        print('Width', n+1, 'failed deletions', len(results),
              {h: results[h] for h in (286, 214, 216, 65)})


def retile():
    # Recover each interval and scale solely from its first and last hinge.
    code = """
    import {batches} from './batches.mjs'
    import {cubic} from './cubic.mjs'
    const summarize = p => p.map(a => [a[0].h, a.at(-1).h, a.length])
    for (let m=1; m<=25; m++) {
        const W = 4**m
        for (const n of [W-2, (W-1)/3]) {
            console.log(JSON.stringify([n, summarize(batches(n)), summarize(cubic(n))]))
        }
    }
    """
    lines = subprocess.check_output(['node', '--input-type=module', '-e', code],
                                    cwd=Path(__file__).resolve().parent).splitlines()
    assert len(lines) == 50
    for line in lines:
        n, old, new = json.loads(line)
        def decode(phases):
            out = {}
            for first, last, cost in phases:
                d = last & -last
                a = last//d-1
                assert first % d == 0
                w = 2*(first//d-a)
                assert w == 2 or (w >= 4 and w & (w-1) == 0 and w.bit_length()%2)
                assert a % w == 0
                out.setdefault(d, []).append((a, a+w, cost))
            assert sorted(out) == [1 << s for s in range(n.bit_length())]
            return out
        before, after = decode(old), decode(new)
        for d, cells in after.items():
            pos = 0
            parts = iter(before[d])
            for a, b, price in cells:
                assert a == pos
                paid = 0
                while pos < b:
                    lo, hi, p = next(parts)
                    assert lo == pos and hi <= b
                    pos, paid = hi, paid+p
                assert paid >= price
            assert next(parts, None) is None and pos == 2*((n//d+1)//2)
        if n >= 4**25-2 or n == (4**25-1)//3:
            print(n, 'old, new', sum(p for _, _, p in old), sum(p for _, _, p in new))
    print('Every new interval coarsens consecutive old intervals at no extra cost on 50 lengths')


if __name__ == '__main__':
    paths_by_exponent = paths()
    clipping(paths_by_exponent)
    closure(paths_by_exponent)
    deletions(paths_by_exponent)
    retile()
