"""End-to-end scaled replay of the contiguous-block sweep (source-rate note sections 1-2).

NOT the proof's schedule (its thresholds are tower-sized).  What is tested is the invariant the
proof needs: blocks are processed in descending start column q, both row parities, types in
decreasing frequency (type 1 initialised on dyadic blocks, later types written at addresses in
S u R where R = finished requests of this type + all later types); every phase is run through the
carried simulator on the whole line; last write wins on a global word; and
  (1) no crease ever lands on a frozen (finished) lane or outside 1..n,
  (2) every crease is a wanted block site or lies in columns [q-5k-1, q-1],
  (3) each lane equals its target when frozen, and the whole word is exact at the end
      (unfinished columns 1..6k and the last incomplete row are fixed singly, as the text allows).
Batches are found greedily from a random menu of admissible shapes; in 'exercise' mode a
batch is used whenever it writes more new block signs than it costs turns (maximal use of the
mechanism); in 'thrifty' mode only if it repairs more WRONG signs than it costs (singles cost one
turn per wrong sign), which is the fair comparison and uses far fewer batches.  Costs are reported honestly: at these sizes they say
nothing about the n / lg n law.
"""
import random, sys, math
import numpy as np
from collections import Counter
from sim import Phase, Illegal
from build import build, col


def shapes(rng, N, count):
    out = []
    for _ in range(count):
        mode = rng.choice(('sparse', 'sparse', 'dense'))
        direction = rng.choice((-1, 1))
        fan, e = [], rng.randint(1, 4)
        for _ in range(rng.randint(1, 2)):
            fan.append(direction * e); e = e * 32 + rng.randint(0, 9)
        extent = abs(fan[-1]); gaps = []
        for _ in range(rng.randint(1, 4)):
            width = extent + sum(gaps) + 1
            gaps.insert(0, 8 * width + rng.randint(0, 3 * width))
        Bw = extent + sum(gaps) + 1
        radii = []
        if mode == 'dense':
            r = 17 * Bw + rng.randint(0, 9 * Bw)
            for _ in range(rng.randint(1, 2)):
                radii.append(r); r = 7 * r + rng.randint(0, r)
        reach = (radii[-1] if radii else 0) + sum(gaps) + extent + 2
        if 2 * reach + 4 < N:
            out.append((mode, radii, gaps, fan, reach))
    return out


def offsets(radii, gaps, fan):
    subs = [0]
    for h in gaps: subs = subs + [s + h for s in subs]
    return sorted(e + r + s for e in fan for r in (radii or [0]) for s in subs)


def solve(word, k, Q, seed, menu=60, ascending=False, first_start=None, exercise=True):
    rng = random.Random(seed)
    n = len(word); w = np.zeros(n + 2, dtype=np.int8); w[1:n + 1] = word
    ink = np.zeros(n + 2, dtype=np.int8); frozen = np.zeros(n + 2, dtype=bool)
    rows = n // Q; P = 2 * Q
    st = Counter()

    def play(info, q, sense, allowed_sites):
        ph = Phase(n)
        for i, axis in enumerate(info['axes']):
            fresh, tips = ph.turn(axis)
            z = 1 if i < info['nsetup'] else -sense[i - info['nsetup']]
            for x, s in fresh.items():
                assert not frozen[x], f'crease on finished site {x} (col {col(x, Q)}, q={q})'
                c = col(x, Q)
                if c >= q and not (first_start and x not in allowed_sites):
                    assert x in allowed_sites and i >= info['nsetup'] and s == -1, 'stray crease in block columns'
                    st['block_writes'] += 1
                else:
                    assert ascending or first_start or q - 5 * k - 1 <= c <= q - 1, 'garbage outside guard columns'
                    st['garbage'] += 1
                ink[x] = z * s
            st['tip_contacts'] += len(tips)
        st['turns'] += len(info['axes']); st['phases'] += 1

    starts = list(range(first_start or 6 * k + 1, Q - k + 2, k))
    for q in (starts if ascending else reversed(starts)):
        for parity in (0, 1):
            N = (rows - parity + 1) // 2
            if N < 1: continue
            X = lambda i: q + Q * parity + P * i
            base = np.array([X(i) for i in range(N)])
            types = [tuple(int(v) for v in w[x:x + k]) for x in base]
            order = [t for t, _ in Counter(types).most_common()]
            tid = np.array([order.index(t) for t in types])
            # initialise type 0 on dyadic blocks
            a = 0
            for bit in reversed(range(N.bit_length())):
                if N >> bit & 1:
                    gaps = [1 << j for j in reversed(range(bit))]
                    info = build(k, Q, q, parity, a, 'init', (), gaps, ())
                    allowed = {int(base[i]) + j for i in range(a, a + (1 << bit)) for j in range(k)}
                    play(info, q, order[0], allowed); a += 1 << bit
            st['init_turns'] = st['turns'] - st['batch_turns'] - st['single_turns']
            for ti in range(1, len(order)):
                S = tid == ti
                allowed_mask = tid >= ti
                grid = base[:, None] + np.arange(k)[None, :]
                wrong = (ink[grid] != w[grid]).sum(axis=1).astype(np.int32)   # signs a single-turn finish would cost
                while S.any():
                    best = None
                    for mode, radii, gaps, fan, reach in shapes(rng, N, menu):
                        offs = offsets(radii, gaps, fan)
                        lo, hi = reach, N - reach
                        if hi <= lo: continue
                        ok = np.ones(hi - lo, dtype=bool); fr = np.zeros(hi - lo, dtype=np.int32)
                        for o in offs:
                            ok &= allowed_mask[lo + o:hi + o]; fr += (S * (k if exercise else wrong))[lo + o:hi + o]
                        fr[~ok] = 0
                        j = int(fr.argmax()); cost = 1 + len(radii) + len(gaps) + len(fan) + k
                        gain = int(fr[j]) - cost
                        if gain > 0 and (best is None or gain > best[0]):
                            best = (gain, mode, radii, gaps, fan, lo + j, offs, int(fr[j]))
                    if best is None: break
                    gain, mode, radii, gaps, fan, b, offs, f = best
                    info = build(k, Q, q, parity, b, mode, radii, gaps, fan)
                    assert info['lanes'] == [b + o for o in offs]
                    allowed = {int(base[i]) + j for i in info['lanes'] for j in range(k)}
                    t0 = st['turns']
                    play(info, q, order[ti], allowed)
                    st['batch_turns'] += st['turns'] - t0; st['batches'] += 1; st['batch_blocks'] += int(S[info['lanes']].sum())
                    for i in info['lanes']: S[i] = False
                    wrong[info['lanes']] = (ink[grid[info['lanes']]] != w[grid[info['lanes']]]).sum(axis=1)
                # singles for what is left of this type (a one-turn phase bends exactly its hinge)
                for i in np.nonzero(S)[0]:
                    x = int(base[i])
                    for j in range(k):
                        if ink[x + j] != w[x + j]:
                            ink[x + j] = w[x + j]; st['turns'] += 1; st['single_turns'] += 1
            sites = (base[:, None] + np.arange(k)[None, :]).ravel()
            assert (ink[sites] == w[sites]).all(), 'lane not exact when frozen'
            frozen[sites] = True
            st['lane_sites'] += len(sites)
    left = 0
    for x in range(1, n + 1):
        if not frozen[x]:
            left += 1
            if ink[x] != w[x]: ink[x] = w[x]; st['turns'] += 1; st['leftover_turns'] += 1
    assert (ink[1:n + 1] == w[1:n + 1]).all()
    st['leftover_sites'] = left
    return st


def iid(rng, n, p): return [1 if rng.random() < p else -1 for _ in range(n)]
def markov(rng, n, e):
    x = rng.choice((-1, 1)); out = []
    for _ in range(n):
        if rng.random() < e: x = -x
        out.append(x)
    return out
def periodic(rng, n, per, e):
    base = [rng.choice((-1, 1)) for _ in range(per)]
    return [base[i % per] * (-1 if rng.random() < e else 1) for i in range(n)]


if __name__ == '__main__':
    quick = '--quick' in sys.argv
    n = 60000 if quick else 240000
    rng = random.Random(2026)
    H2 = lambda p: 0 if p in (0, 1) else -p * math.log2(p) - (1 - p) * math.log2(1 - p)
    cases = [('iid p=0.10', iid(rng, n, 0.10), 2, H2(0.10)), ('iid p=0.10', iid(rng, n, 0.10), 4, H2(0.10)),
             ('iid p=0.50', iid(rng, n, 0.5), 3, 1.0),
             ('Markov e=0.05', markov(rng, n, 0.05), 3, H2(0.05)), ('Markov e=0.05', markov(rng, n, 0.05), 6, H2(0.05)),
             ('Markov e=0.30', markov(rng, n, 0.30), 4, H2(0.30)),
             ('period 7, flips 0.02', periodic(rng, n, 7, 0.02), 5, H2(0.02))]
    print('source | k | Q | n | h | phases | batches | new blocks by batch | block signs written | garbage creases | tip contacts | turns in lanes / lane sites | total turns / n | thrifty: batches, turns in lanes / lane sites')
    for name, word, k, h in cases:
        Q = 2 * k * 8
        st = solve(word, k, Q, seed=k)
        st2 = solve(word, k, Q, seed=k, exercise=False)
        lane_turns = st['turns'] - st['leftover_turns']
        print(f"{name} | {k} | {Q} | {n} | {h:.3f} | {st['phases']} | {st['batches']} | {st['batch_blocks']} | {st['block_writes']} | {st['garbage']} | {st['tip_contacts']} | {lane_turns / st['lane_sites']:.3f} | {st['turns'] / n:.3f} | {st2['batches']}, {(st2['turns'] - st2['leftover_turns']) / st2['lane_sites']:.3f}", flush=True)
    # planted violations: the sweep order and the guard are both needed
    word = markov(rng, 20000, 0.1)
    for label, kw in (('ascending start order', dict(ascending=True)), ('no guard columns (first start k+1)', dict(first_start=4))):
        try:
            solve(word, 3, 48, seed=1, **kw); raise SystemExit('planted violation not detected: ' + label)
        except (AssertionError, Illegal) as e:
            print(f'planted: {label} -> {str(e)[:60]}')
    print('t_pipeline: every word exact; no crease on a finished lane; every crease in a block or in columns [q-5k-1, q-1]')
