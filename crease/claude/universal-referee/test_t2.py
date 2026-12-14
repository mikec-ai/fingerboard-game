# Replays (referee's own seg(), infinite line, carried) of
#   (i)  the referee's re-implementation of the Theorem 2 schedule, with the "arms are written once
#        and never touched again" claim checked through a crease hook, and
#   (ii) the claimant's foldlib.universal() programs,
# on random and adversarial words; then mutation controls.
import sys, math, random, time
sys.path.insert(0, '../fold-compress')
import foldlib
from ref import *
from t2 import *
random.seed(31337)
LONG = '--long' in sys.argv

def words(n, G):
    yield 'random', [random.choice([1, -1]) for _ in range(n)]
    yield 'uniform', [1] * n
    yield 'pleat', [1 if i % 2 else -1 for i in range(n)]
    yield 'thue-morse', [1 if bin(i).count('1') % 2 else -1 for i in range(n)]
    yield 'biased', [1 if random.random() < 0.93 else -1 for _ in range(n)]
    p = [random.choice([1, -1]) for _ in range(4 * G)]
    yield 'period-4G', [p[i % (4 * G)] for i in range(n)]
    p = [random.choice([1, -1]) for _ in range(2 * G + 1)]
    yield 'period-2G+1', [p[i % (2 * G + 1)] for i in range(n)]
    # one arm type on a geometric set of places, random elsewhere: forces long compaction runs
    w = [random.choice([1, -1]) for _ in range(n)]; c = (n + 2) // 2; j = 1
    while c + 2 * G * j + G <= n:
        for t in range(1, G): w[c + 2 * G * j + t - 1] = 1
        j = j * 2 + random.randint(0, 1)
    yield 'geometric-places', w
    blocks = [[random.choice([1, -1]) for _ in range(7 * G)] for _ in range(3)]
    w = []
    while len(w) < n: w += random.choice(blocks)
    yield 'three-blocks', w[:n]

def run(n, name, w, schedule, label):
    st = {}; t0 = time.time(); prog, meta = t2_program(w, schedule, st)
    last = {}; cnt = {}
    def hook(pi, j): last[j] = pi; cnt[j] = cnt.get(j, 0) + 1
    rs = {}
    ink = seg(n, prog, on_crease=hook, stats=rs)
    assert all(ink.get(j, 0) == w[j - 1] for j in range(1, n + 1)), (n, name, 'wrong word')
    arms = 0
    for pi, sites in meta:
        for j in sites: assert last[j] == pi, ('a finished right arm was rewritten', n, name, j); arms += 1
    return dict(n=n, word=name, sched=label, turns=cost(prog), per_n=round(cost(prog) / n, 3), stamp_phases=st['stamp_phases'], stamps=st['stamps'],
                arm_sites=arms, compactions=st['compactions'], singles=st['singles'], depth=st['maxdepth'], tip_touches=rs.get('tip_touches', 0),
                worst_phase_minus_bound=round(st['max_phase_minus_bound'], 1), sec=round(time.time() - t0, 1))

rows = []
# (a) small fixed schedules: many stamp phases at small n (exercise the recursion and the write order hard)
for n in [1, 2, 5, 30, 77, 300, 1000, 2500, 6000] + ([20000] if LONG else []):
    for (G, kappa, thr) in [(2, 2, 4), (2, 3, 16), (3, 3, 20), (3, 2, 3), (4, 4, 64), (5, 3, 9)]:
        for name, w in words(n, G):
            rows.append(run(n, name, w, fixed_schedule(G, kappa, thr), f'G={G},k={kappa},thr={thr}'))
print(f'(a) {len(rows)} programs with fixed small (G, kappa, threshold): legal (carried), exact, every finished right arm never rewritten')
agg = {}
for r in rows:
    if r['n'] >= 2500: a = agg.setdefault(r['sched'], [0, 0, 0, 0]); a[0] += r['turns']; a[1] += r['n']; a[2] += r['stamp_phases']; a[3] += r['arm_sites']
for k_, a in agg.items(): print(f'    {k_}: n>=2500 total turns/n = {a[0] / a[1]:.3f}, stamp phases {a[2]}, arm sites finished by stamps {a[3]}')
# (b) the theorem's own schedule; G = floor(log2 n / 4) >= 4 needs n >= 2^16, and a pool needs 4^G places
rows2 = []
for n in [70000, 2 ** 17, 2 ** 18 + 12345] + ([2 ** 20, 2 ** 21 + 7] if LONG else []):
    for name, w in words(n, int(math.log2(n) / 4)):
        if name not in ('random', 'geometric-places') and not LONG and n > 2 ** 17: continue      # the others take ~4 min each at this size; see data/test_t2_first_run.out
        r = run(n, name, w, theorem_schedule, 'theorem'); rows2.append(r)
        print('(b)', ' '.join(f'{k_}={v}' for k_, v in r.items()), flush=True)
print(f'(b) {len(rows2)} programs with the theorem schedule G = kappa = floor(log2 m / 4), threshold 4^kappa: legal (carried), exact, arms never rewritten')
assert all(r['worst_phase_minus_bound'] <= 0 for r in rows + rows2 if r['stamp_phases'])
print('    every stamp phase with a monotone chain obeyed turns <= 3k + G + 3 log2 m + 2')
# strict referee must reject as soon as there is a stamp phase with arm length >= 2
w = [random.choice([1, -1]) for _ in range(3000)]; prog, meta = t2_program(w, fixed_schedule(3, 3, 20))
try: seg(3000, prog, strict=True); print('UNEXPECTED: strict accepted')
except Illegal as e: print('strict rule rejects the construction (expected: unit rolls put old tips on hinges):', e)

# (ii) claimant's universal()
cnt = 0
for n in [1, 2, 3, 17, 100, 257, 1000, 3000, 20000] + ([100000] if LONG else []):
    for G in (2, 3, 4, 6):
        for name, w in words(n, G):
            for ch in ('mono', 'any'):
                prog = foldlib.universal(w, G=G, kmin=3, kmax=64, chain=ch)
                ink = seg(n, prog)
                assert all(ink.get(j, 0) == w[j - 1] for j in range(1, n + 1)); cnt += 1
print(f'(ii) {cnt} foldlib.universal() programs (G = 2,3,4,6; mono and arbitrary chains; n up to {100000 if LONG else 20000}): legal (carried) and exact under the referee replay')

