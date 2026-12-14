"""Independent cross-check of Study 019 against the frozen Study 018 selector.

Use --cases to produce the stdin for the Lean executable. With an export path
verify the actual Lean rows, or call with no arguments for Python-only checks.
"""
from collections import Counter
from fractions import Fraction
from hashlib import sha256, shake_256
from functools import lru_cache
from pathlib import Path
import json
import sys


def ordered_scale_control():
    # The canonical widths floor(N/t^(2l)) arrive in descending order.
    return [32,[1,4,6,7,8,10,12,16,18,19,20,22,24,25,28,31],[],[8,2],2,2,3]


def fixtures():
    # All widths are small test choices. These are not asymptotic parameters.
    yield [2,[0],[],[2],2,2,2]
    yield [2,[0],[],[16],2,2,2]
    for j in (3,4):
        for active in ([1,8,10],[1,8,10,17]):
            yield [18,active,[] if len(active)==4 else [17],[2,16],2,3,j]
    for seed in range(24):
        order = shake_256(bytes([seed])).digest(32)
        sites = sorted(range(32), key=order.__getitem__)
        for m in (8,12,16):
            for j in (4,5,6,7):
                yield [32,sorted(sites[:m]),sorted(sites[m:16]),[4,8,16],4,4,j]
    # Non-dyadic widths, unsorted input sets and overlapping radius choices.
    for seed in range(32):
        order = shake_256(b'019' + bytes([seed])).digest(17)
        sites = sorted(range(17), key=order.__getitem__)
        m = seed%5+4
        yield [17,sites[:m],sites[m:8],[3,5,9],3,2,2+seed%2]
    yield ordered_scale_control()


def lines():
    for case in fixtures():
        yield json.dumps(case, separators=(',',':'))


@lru_cache(None)
def draws(widths):
    """Count actual ordered U,V draws. Keep radius zero in the common law."""
    law = Counter()
    for w in widths:
        prob = Fraction(1,len(widths)*w*w)
        for u in range(w):
            for v in range(w):
                law[abs(u-v)] += prob
    assert sum(law.values()) == 1
    return law


def oracle(case, mutant=None):
    """Recompute the score of every prefix from its history, without a live set."""
    n, ss, rr, widths, t, J, j = case
    S, R = set(ss), set(rr)
    tau = (1 + Fraction(1,J) - Fraction(len(R),n)) / Fraction(len(S),n)
    z = 1 + Fraction(1,J)
    K = 8*J*J
    law = draws(tuple(widths))
    weight = {x:tau for x in S} | {x:1 for x in R}
    expected = {}
    for c in range(n):
        expected[c] = sum(p * weight.get(c-r,0) * weight.get(c+r,0)
                          for r,p in law.items() if r or mutant != 'drop-zero')
    good = [c for c in expected if expected[c] >= z]
    if mutant == 'strict-cut':
        good = [c for c in expected if expected[c] > z]

    @lru_cache(None)
    def value(i,b):
        return tau**b * max(0, K-i-2*J*max(0,j-b))

    def score(prefix):
        credit, hits, live = 0, [], 0
        for c in good:
            b = 0
            for i,r in enumerate(prefix,1):
                if c-r not in weight or c+r not in weight:
                    break
                b += int(c-r in S) + int(c+r in S)
                if b >= j and mutant != 'no-stop':
                    credit += value(i,b)
                    if i == len(prefix):
                        hits.append(c)
                        live += 1
                    break
            else:
                credit += value(len(prefix),b)
                if b >= j:
                    hits.append(c)
                live += 1
        return credit, hits, live

    answer, history, trace, available = [good,[],[]], [], [], sorted(widths)
    if mutant == 'width-order':
        available.reverse()
    ties, overshoots = 0,0
    while available and good and len(history)<K:
        choices = [(w,r) for w in available for r in range(1,w) if r*t>=w]
        if mutant == 'last':
            choices.reverse()
        attempts = [(w,r,*score(history+[r])) for w,r in choices]
        w,r,total,arrivals,live = max(attempts,key=lambda a:a[2])
        ties += sum(a[2]==total for a in attempts)>1
        available.remove(w)
        history.append(r)
        scaled = total * (J*len(S))**(j+1)
        assert mutant or scaled == int(scaled)
        trace.append((r,scaled,live))
        if len(arrivals)>len(answer[2]):
            answer = [good,sorted(history),arrivals]
        if live == len(arrivals):
            break
    for c in answer[2]:
        sites = [c+s*r for r in answer[1] for s in [-1,1]]
        assert all(x in weight for x in sites)
        count = sum(x in S for x in sites)
        assert count>=j
        if mutant is None:
            assert count<=j+1
            overshoots += count>j
    return answer,trace,ties,overshoots


def frozen(case, module):
    n, ss, rr, widths, t, J, j = case
    S, R = set(ss), set(rr)
    trace = []
    good,_,_ = module['eligible'](S,R,n,widths,J)
    result = module['select'](S,R,n,widths,t,J,j,trace)
    radii, centers = result if result else ([],[])
    return [good,radii,sorted(centers)], trace


def compare(expected, actual):
    if (not isinstance(actual,list) or len(actual)!=3 or
        any(not isinstance(xs,list) or
            any(type(x) is not int or x<0 for x in xs) for xs in actual)):
        raise ValueError('expected three arrays of naturals')
    good,rs,cs = actual
    if [sorted(good),rs,sorted(cs)]!=expected:
        raise ValueError(f'expected {expected}, observed {actual}')


def chronology(case, answer, trace):
    """Check the actual first-hit condition before sorting for geometry."""
    _, S, R, _, _, _, j = case
    good,rs,cs = answer
    history = [r for r,_,_ in trace[:len(rs)]]
    assert sorted(history)==rs
    for c in cs:
        b = 0
        for r in history:
            assert b<j
            for x in (c-r,c+r):
                assert x in S or x in R
                b += x in S
        assert j<=b<=j+1
    return [good,history,cs]


def gates(case, stats):
    """Report how many stress cases also meet the proof's input bounds."""
    n,S,_,ws,t,J,_ = case
    stats['dense'] += n<=J*len(S)
    stats['canonical widths'] += sorted(ws,reverse=True)==[n//t**(2*l) for l in range(1,t+1)]
    stats['average width bound'] += all(2*w*(J*J+2*J)<=n for w in ws)
    # A necessary condition for Ready.allowed, even before using any width.
    excluded = sum(p for w in ws for r,p in draws((w,)).items() if r*t<w)
    stats['opening mass budget'] += excluded*8*J*J*(2*J)**2<=len(ws)


def boundary_controls():
    # One eligible center, no legal draw retaining it. This intentionally
    # violates the forbidden-mass hypothesis in the drift theorem.
    case = next(fixtures())
    assert draws((2,))[0] * 3**2 == Fraction(9,2)
    assert oracle(case)[:2] == ([[0],[],[]],[(1,0,0)])
    assert 0 < 32 - 4 * 2  # From 24 to zero in this first turn.
    assert Fraction(1,2)>Fraction(1,512)
    # J=2, K=32. Both Z and the excluded mass exactly at their thresholds.
    m = [0]*3 + [1]*507 + [2]*2
    tau = Fraction(3,2)
    assert sum(tau**x for x in m)==len(m)*Fraction(3,2)
    assert len(m)==32*(2*2)**2
    for j in (2,3):
        for b in range(j):
            for i in range(32):
                current = max(0,32-i-4*(j-b))
                # Forbid the final draw of increment two.
                new = sum(tau**x*max(0,31-i-4*max(0,j-b-x)) for x in m[:-1])
                assert new>=len(m)*current
    # Allow all draws, but replace the increments by zeros. No eligibility.
    assert sum(tau**0 for _ in m) < len(m)*Fraction(3,2)
    assert sum(tau**0*(31-4*2) for _ in m) < len(m)*(32-4*2)

    # Ascending vs. descending scales changes an exact tie even when the
    # permitted intervals are disjoint and the widths are floor(N/t^(2l)).
    case = ordered_scale_control()
    a, ta, *_ = oracle(case)
    b, tb, *_ = oracle(case,'width-order')
    assert ta[0][1]==tb[0][1]==2038431744
    assert ta[0][0]==1 and tb[0][0]==6
    assert a[1:]==[[1,5],[11,17,23]] and b[1:]==[[],[]]


def replay(winner, direction):
    """Lift one small selector output to a strict phase and a whole word."""
    _, rs, cs = map(sorted,winner)
    assert (rs,cs)==([1,8],[9])
    c, = cs
    n = 113
    lane = lambda i: 2+6*i
    offset = 2 if direction==1 else -1
    top = lane(c)+offset
    axes = (top,top-direction*3*sum(rs),top-direction*6*rs[-1],top-direction*6*rs[-1]-offset)
    before = {lane(17)}
    need = set(map(lane,[1,8,10]))
    target = ''.join('V' if i in before|need else 'M' for i in range(1,n+1))
    def play(pivots):
        # Set every site except the intended new valleys from flat by
        # individual turns. Sign on the already correct site is retained.
        ink = {i:'V' if i in before else 'M' for i in range(1,n+1) if i not in need}
        x = list(range(n+2))
        for step,h in enumerate(pivots,1):
            for a,b in [(0,1),(n+1,n)]:
                if (h-x[a])*(x[b]-x[a])<=0:
                    raise ValueError('exterior')
            cross = [i for i in range(1,n+1) if x[i]==h]
            assert cross
            for i in cross:
                if x[i-1]==x[i+1]:
                    raise ValueError(f'old tip at {i}')
                forward = x[i-1]<x[i+1]
                ink[i] = 'V' if forward==(step==4) else 'M'
            x = [2*h-y if direction*(y-h)>0 else y for y in x]
        # Reset again. Repair the two deferred classes by singleton turns.
        assert {i for i in cross if ink[i]=='V'} == need|before
        for i in range(1,n+1):
            if i%3!=2:
                ink[i] = 'M'
        assert ''.join(ink[i] for i in range(1,n+1))==target
    play(axes)
    if direction==1:
        try:
            play((*axes[:-1],4))
        except ValueError as e:
            assert str(e)=='old tip at 58'
        else:
            raise AssertionError('missed contact')
    return axes


def audit(args):
    from runpy import run_path
    ref = Path(__file__).resolve().parents[1]/'referee'/'credit.py'
    digest = sha256(ref.read_bytes()).hexdigest()
    assert digest=='9c3dba4d2e7b7bea84d71327696c43cbdba22e3e1fed15f49054141e54d5c525'
    cases = list(fixtures())
    if args:
        lean = [json.loads(line) for line in Path(args[0]).read_text().splitlines()]
        assert len(lean)==len(cases), (len(cases),len(lean))
    module = run_path(str(ref))
    stats, changed, timelines, conditions = Counter(), Counter(), Counter(), Counter()
    mutations = ('drop-zero','no-stop','last','width-order','strict-cut')
    for i,case in enumerate(cases):
        answer,trace,ties,over = oracle(case)
        assert frozen(case,module)==(answer,trace), (case,answer,trace)
        chronological = chronology(case,answer,trace)
        gates(case,conditions)
        if args:
            try:
                compare(chronological,lean[i])
            except ValueError as err:
                raise AssertionError(f'Lean row {i+1}, {case}: {err}') from err
        corrupt = []
        if i==2:
            for d in (1,-1):
                print('Strict replay with one reusable site',replay(lean[i] if args else answer,d))
            good,history,cs = chronological
            corrupt = [[good,history,[8]], [good,[1,1],cs],
                       [good[:-1],history,cs], [good,[True,8],cs]]
        if i==90:
            # Reversal keeps every endpoint but center 15 hits too early.
            good,history,cs = chronological
            assert history==[1,3,14] and 15 in cs
            assert sum(x in case[1] for x in (1,29,12,18))==case[6]
            corrupt.append([good,history[::-1],cs])
        for malformed in corrupt:
            try:
                compare(chronological,malformed)
            except ValueError:
                stats['rejected']+=1
            else:
                raise AssertionError('accepted corrupt certificate')
        stats[f'prefix {len(answer[1])}'] += 1
        stats['trace ties'] += ties
        stats['unsorted timelines'] += chronological[1]!=answer[1]
        stats['overshoot centers'] += over
        stats['overlapping draws'] += len(set(answer[1]))<len(answer[1])
        # Selector credit counts endpoint occurrences. Distinct physical
        # marks also need a separation argument. Exercise this boundary.
        for c in answer[2]:
            sites = {c+s*r for r in answer[1] for s in (-1,1)}
            stats['winning centers'] += 1
            stats['too few distinct active sites'] += len(sites.intersection(case[1]))<case[6]
        if i==6:
            assert answer[1:]==[[2,2],[4,8,20]] and case[6]==4
        for mutation in mutations:
            other, steps, *_ = oracle(case,mutation)
            changed[mutation] += other!=answer
            history = [r for r,_,_ in steps[:len(other[1])]]
            timelines[mutation] += [other[0],history,other[2]]!=chronological
    boundary_controls()
    print('Rows',len(cases),'Lean' if args else 'Python only')
    print('Coverage',dict(stats))
    print('Input hypotheses',dict(conditions))
    print('Output changes with sorted radii',dict(changed))
    print('Output changes with chronological radii',dict(timelines))
    assert stats['rejected']==5 and stats['overshoot centers'] and stats['trace ties']
    assert all(changed[m] for m in mutations)


def main():
    if not __debug__:
        raise SystemExit('Run without -O')
    if sys.argv[1:] == ['--cases']:
        print(*lines(),sep='\n')
        return
    if len(sys.argv)>2:
        raise SystemExit('usage: check.py [--cases | export.jsonl]')
    audit(sys.argv[1:])


if __name__ == '__main__':
    main()
