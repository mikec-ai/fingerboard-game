"""Local lemma (source-rate note section 1), tested independently of the lane arithmetic.

Make a configuration with many peaks at one top level by random strict-legal setups (random
increasing-jump descents; any hinge is allowed as long as the simulator accepts it), MEASURE its
true clean band W from the piece list (not from any proof), then roll at depths 1..K.
Claims checked, turn t of the roll:
  fresh creases == {c-t: forward, c+t: reversed for every peak c}            (nothing else)
  old tips on the hinge == {c+i : |i| <= t-2, i = t mod 2}                    (only roll/peak tips)
  strict rule: turn 1 legal, turn 2 illegal, and the offending tips are exactly the peaks.
Beyond the measured band (K > W) the conclusion must FAIL (the band hypothesis is needed).
"""
import random
from math import inf
from sim import Phase, Illegal
from bandtools import band, BIG

rng = random.Random(7)


def random_setup():
    ph = Phase(BIG)
    top = BIG // 2 + rng.randint(-10 ** 6, 10 ** 6)
    ph.turn(top)
    for _ in range(rng.randint(0, 9)):
        peaks, W = band(ph, top)
        if W == inf: W = 10 ** rng.randint(2, 9)
        if W < 40: break
        a = rng.randint(max(1, int(W) // 50), int(W) - 1) if rng.random() < 0.7 else int(W) - rng.randint(3, 120) if W > 130 else rng.randint(1, int(W) - 1)
        q = Phase(BIG); q.pieces = list(ph.pieces)
        try:
            q.turn(top - a)
        except Illegal:
            continue
        ph, top = q, top - a
    return ph, top


stats = dict(cfg=0, turns=0, peaks=0, maxpeaks=0, maxk=0, strict=0, beyond=0, beyond_fail=0)
for trial in range(400):
    ph, top = random_setup()
    peaks, W = band(ph, top)
    Wi = int(min(W, 10 ** 6))
    if Wi < 3: continue
    K = min(Wi - 1, rng.choice((2, 3, 5, 8, 13, 21, 34, 60)))
    if K < 2: continue
    base = list(ph.pieces)
    # carried roll
    r = Phase(BIG); r.pieces = list(base)
    for t in range(1, K + 1):
        fresh, tips = r.turn(top - t)
        assert fresh == {c + u * t: -u for c in peaks for u in (-1, 1)}, ('fresh', trial, t)
        assert tips == {c + i for c in peaks for i in range(2 - t, t - 1, 2)}, ('tips', trial, t)
        stats['turns'] += 1
    stats['cfg'] += 1; stats['peaks'] += len(peaks); stats['maxpeaks'] = max(stats['maxpeaks'], len(peaks)); stats['maxk'] = max(stats['maxk'], K)
    # strict roll: dies at turn 2, on exactly the peaks
    r = Phase(BIG, strict=True); r.pieces = list(base)
    r.turn(top - 1)
    try:
        r.turn(top - 2); raise AssertionError('strict accepted turn 2')
    except Illegal:
        pass
    c = Phase(BIG); c.pieces = list(r.pieces); _, tips = c.turn(top - 2)
    assert tips == peaks
    stats['strict'] += 1
    # beyond the band: the lemma's conclusion must break somewhere in (W, W+extra]
    if W < 200:
        r = Phase(BIG); r.pieces = list(base); ok = True
        for t in range(1, int(W) + 4):
            try:
                fresh, tips = r.turn(top - t)
            except Illegal:
                ok = False; break
            if fresh != {c + u * t: -u for c in peaks for u in (-1, 1)} or tips != {c + i for c in peaks for i in range(2 - t, t - 1, 2)}:
                ok = False; break
        stats['beyond'] += 1; stats['beyond_fail'] += (not ok)
        assert t >= W, ('failed inside band', trial, t, W)
print('t_local:', stats)
assert stats['beyond_fail'] == stats['beyond'], 'a roll past the measured band satisfied the lemma'

# planted violations of the roll order
ph, top = None, None
while True:
    ph, top = random_setup(); peaks, W = band(ph, top)
    if 40 < W < 10**7 and len(peaks) >= 8: break
base = list(ph.pieces)
# (a) depths 1,2,3 in a different order: 2,1 -> the second hinge is above the new top, bends nothing
r = Phase(BIG); r.pieces = list(base); r.turn(top - 2)
try: r.turn(top - 1); raise AssertionError
except Illegal as e: print('planted: depth order 2,1 ->', str(e)[:40])
# (b) the pair ending of entropy.md (depths 2 then 3): strict-legal, second turn bends c+-1 and c+-3 together
r = Phase(BIG, strict=True); r.pieces = list(base); r.turn(top - 2); f, _ = r.turn(top - 3)
assert set(f) == {c + u for c in peaks for u in (-3, -1, 1, 3)}
print('planted: depths 2,3 strict-legal; second turn bends c+-1 and c+-3 (the strict pair ending; a third unit step would meet a tip)')
try: r.turn(top - 4); raise AssertionError
except Illegal as e: print('planted: strict third step after 2,3 ->', str(e)[:28])
# (c) repeated depth: bends nothing
r = Phase(BIG); r.pieces = list(base); r.turn(top - 1)
try: r.turn(top - 1); raise AssertionError
except Illegal as e: print('planted: repeated depth ->', str(e)[:40])
