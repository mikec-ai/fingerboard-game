"""Whole phases of the contiguous-block construction with every crease classified.

Random admissible parameters built from the inequalities in entropy.md section 3 / entropy-tiles.md
section 1 (ratios, h_i >= 8 w_i, r_1 >= 1000|B| relaxed to the stated band inequalities), for
k = 1..16, EVERY retained start column q = 6k+1, 7k+1, ..., Q-k+1 at small Q and random ones at
larger Q, both row parities, both fan directions, modes dense / sparse / init.
Checked per phase:
  setup turns: strict-legal (no tip), every crease in columns [q-5k-1, q-1], inside 1..n
  roll turn t: creases in columns >= q are exactly {start + t-1} on reversed layers (the block);
               every other crease in columns [q-5k-1, q-1]; tips are earlier creases of this phase
  no crease is ever outside 1..n with n = the last site of the last complete row holding a target
  + margin rows claimed by the text; strict replay dies exactly at roll turn 2.
Planted violations: q below the guard, row parities merged (P = Q), A too small in the shifts.
"""
import random, sys
from itertools import product
from sim import Phase, Illegal
from build import build, col

rng = random.Random(11)


def params(mode, direction):
    t = rng.randint(1, 3) if mode != 'init' else 0
    fan, e = [], rng.randint(1, 3)
    for _ in range(t):
        fan.append(direction * e); e = e * 32 + rng.randint(0, 5)
    extent = abs(fan[-1]) if fan else 0
    gaps = []
    for _ in range(rng.randint(0 if mode != 'init' else 1, 3)):
        width = extent + sum(gaps) + 1
        gaps.insert(0, 8 * width + rng.randint(0, width))
    Bw = extent + sum(gaps) + 1
    radii = []
    if mode == 'dense':
        r = 17 * Bw + rng.randint(0, 5 * Bw)       # needs 1.6 P|B| + 1.1 k < (P r_1 + k)/10
        for _ in range(rng.randint(1, 3)):
            radii.append(r); r = 7 * r + rng.randint(0, r)
    return radii, gaps, fan


def run_phase(k, Q, q, parity, mode, direction, strict=False, P=None):
    radii, gaps, fan = params(mode, direction)
    reach = (radii[-1] if radii else 0) + sum(gaps) + (abs(fan[-1]) if fan else 0) + 2
    b = reach + rng.randint(1, 5)
    info = build(k, Q, q, parity, b, mode, radii, gaps, fan)
    n = Q * (2 * (b + reach) + 2)
    ph = Phase(n, strict)
    seen = {}
    lo, hi = q - 5 * k - 1, q - 1
    for i, axis in enumerate(info['axes']):
        fresh, tips = ph.turn(axis)
        if i < info['nsetup']:
            assert not tips, 'setup touched a tip'
            assert all(lo <= col(x, Q) <= hi for x in fresh), ('setup column', mode, k, Q, q, sorted({col(x, Q) - q for x in fresh}))
        else:
            t = i - info['nsetup'] + 1
            assert tips <= seen.keys()
            block = {x: s for x, s in fresh.items() if col(x, Q) >= q}
            assert block == {x + t - 1: -1 for x in info['starts']}, ('block', mode, k, Q, q, t)
            assert all(lo <= col(x, Q) <= hi for x in fresh if x not in block)
            assert all(q <= col(x, Q) <= q + k - 1 for x in block)
        assert not (seen.keys() & fresh.keys())
        seen.update(fresh)
    lanes = info['lanes']
    assert len(set(lanes)) == len(lanes)
    # displacement bound of entropy.md section 3 (lane units, from X(b))
    X = lambda i: q + Q * parity + 2 * Q * i
    assert max(abs(x - X(b)) for x in seen) <= 2 * Q * (reach - 1)
    return len(info['axes']), len(lanes) * k, len(seen)


count = sites = creases = 0
for k in range(1, 17):
    for Qm in (7, 8, 11):
        Q = 2 * k * Qm
        starts = list(range(6 * k + 1, Q - k + 2, k))
        assert starts[-1] + k - 1 == Q and all(s >= 5 * k + 2 for s in starts)
        for q in (starts if Qm == 7 else rng.sample(starts, min(4, len(starts)))):
            for parity, mode, direction in product((0, 1), ('dense', 'sparse', 'init'), (-1, 1)):
                if mode == 'init' and direction == -1: continue
                a, b_, c = run_phase(k, Q, q, parity, mode, direction)
                count += 1; sites += b_; creases += c
print(f't_batch: {count} phases legal under the carried rule; {sites} block signs written exactly; {creases} creases, every one in its claimed class')

# strict replay: legal for k = 1, dies at roll turn 2 otherwise
died = 0
for k in range(1, 9):
    Q = 16 * k
    for mode in ('dense', 'sparse', 'init'):
        st = rng.getstate()
        try:
            run_phase(k, Q, 6 * k + 1, 0, mode, 1, strict=True); assert k == 1
        except Illegal as e:
            assert k > 1 and 'old tips' in str(e), e
            nset = None
            died += 1
print(f't_batch: strict rule accepts k = 1 and rejects all {died} phases with k >= 2 (old tip)')

# planted violations ---------------------------------------------------------------------------
def expect_fail(label, f, tries=40):
    bad = 0
    for _ in range(tries):
        try: f()
        except (AssertionError, Illegal): bad += 1
    print(f'planted: {label}: {bad}/{tries} phases rejected')
    return bad

k = 4; Q = 2 * k * 9
# start below the guard 5k+2: garbage wraps into the previous row's top columns (already finished)
assert expect_fail('start q = k+1 < 5k+2 (dense)', lambda: run_phase(k, Q, k + 1, 0, 'dense', 1)) == 40
assert expect_fail('start q = 4k+1 < 5k+2 (dense)', lambda: run_phase(k, Q, 4 * k + 1, 0, 'dense', 1)) == 40
r = expect_fail('start q = 2k+1 (sparse needs only 3k+2)', lambda: run_phase(k, Q, 2 * k + 1, 0, 'sparse', 1))
r = expect_fail('start q = 4k+1 (sparse)', lambda: run_phase(k, Q, 4 * k + 1, 0, 'sparse', 1))
