"""Cross-check sim.py against universal-referee/ref.py (seg and literal), random programs, both rules."""
import random, sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'universal-referee'))
import ref
from sim import Phase, Illegal

rng = random.Random(20261214)
agree = illegal = tipcases = 0
for trial in range(6000):
    n = rng.randint(3, 40)
    strict = trial % 2 == 0
    phase = []
    for _ in range(rng.randint(1, 7)):
        phase.append((rng.randint(-2, n + 3), rng.choice((1, -1)), rng.choice('LR')))
    # mine
    try:
        ph = Phase(n, strict); mine = {}; anytip = False
        for h, z, side in phase:
            fresh, tips = ph.turn(h, side); anytip |= bool(tips)
            for x, s in fresh.items(): mine[x] = z * s
        tipcases += anytip
    except Illegal:
        mine = None
    outs = []
    for f in (lambda: ref.seg(n, [phase], strict=strict), lambda: ref.literal(n, [phase], 4 * n + 60, strict=strict)):
        try: outs.append(dict(f()) if not isinstance(f(), tuple) else dict(f()[0]))
        except ref.Illegal: outs.append(None)
    for o in outs:
        if o is not None: o = {k: v for k, v in o.items() if v}
        assert o == mine, (trial, n, strict, phase, mine, o)
    agree += 1; illegal += mine is None
print(f't_sim: {agree} random phases agree with ref.seg and ref.literal ({illegal} illegal, {tipcases} legal-with-carried-tips)')

# guided generator: prefer hinges that are legal under the carried rule, so tip contacts are common
import copy
legal = withtips = strictdiff = 0
for trial in range(1500):
    n = rng.randint(4, 48)
    ph = Phase(n, False); phase = []; anytip = False; mine = {}
    for _ in range(rng.randint(2, 8)):
        cands = []
        for h in range(1, n + 1):
            for side in 'LR':
                q = Phase(n, False); q.pieces = list(ph.pieces)
                try:
                    fr, tp = q.turn(h, side); cands.append((h, side, bool(tp)))
                except Illegal: pass
        if not cands: break
        tipc = [c for c in cands if c[2]]
        h, side, _ = rng.choice(tipc if tipc and rng.random() < 0.7 else cands)
        z = rng.choice((1, -1)); fresh, tips = ph.turn(h, side); anytip |= bool(tips)
        for x, s in fresh.items(): mine[x] = z * s
        phase.append((h, z, side))
    for strict in (False, True):
        exp = mine if (not strict or not anytip) else None
        for f in (lambda: ref.seg(n, [phase], strict=strict), lambda: ref.literal(n, [phase], 4 * n + 60, strict=strict)):
            try:
                o = f(); o = dict(o[0]) if isinstance(o, tuple) else dict(o); o = {k: v for k, v in o.items() if v}
            except ref.Illegal: o = None
            assert o == exp, (trial, strict, phase, exp, o)
    legal += 1; withtips += anytip
print(f't_sim: {legal} guided carried-legal phases agree with both referees under both rules; {withtips} of them touch old tips (strict-illegal in all three simulators)')
