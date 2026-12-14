# Mutation controls for the T2 programs; n small enough for the literal referee to arbitrate as well.
import sys, random
sys.path.insert(0, '../fold-compress')
from ref import *
from t2 import *
random.seed(2718)
# mutation controls, n small enough for the literal referee to arbitrate as well
n = 700; w = [random.choice([1, -1]) for _ in range(n)]
prog, meta = t2_program(w, fixed_schedule(3, 3, 5)); stamp_idx = [pi for pi, _ in meta]
assert as_word(seg(n, prog), n) == w and len(stamp_idx) > 10
print(f'base program: n={n}, {len(prog)} phases, {len(stamp_idx)} stamp phases, {cost(prog)} turns')
def verdict(P, f):
    try: return 'accepted' if as_word(f(P), n) == w else 'wrong word'
    except Illegal: return 'illegal'
kinds = {}
for trial in range(400):
    P = [list(ph) for ph in prog]; kind = random.choice(['flip single', 'flip roll sense', 'flip stacking sense', 'shift stacking hinge', 'shift roll hinge', 'drop stamp turn', 'drop phase', 'stamp phase moved to the end', 'reverse program'])
    pi = random.choice(stamp_idx); ph = P[pi]; G = 3
    if kind == 'flip single':
        qi = random.choice([i for i, p_ in enumerate(P) if len(p_) == 1]); H, s = P[qi][0]; P[qi][0] = (H, -s)
    elif kind == 'flip roll sense': t = random.randint(len(ph) - (G - 1), len(ph) - 1); ph[t] = (ph[t][0], -ph[t][1])
    elif kind == 'flip stacking sense': t = random.randint(0, len(ph) - G); ph[t] = (ph[t][0], -ph[t][1])
    elif kind == 'shift stacking hinge': t = random.randint(1, len(ph) - G); ph[t] = (ph[t][0] + random.choice([-1, 1]) * random.choice([1, G]) * 1, ph[t][1])
    elif kind == 'shift roll hinge': t = random.randint(len(ph) - (G - 1), len(ph) - 1); ph[t] = (ph[t][0] + random.choice([-1, 1]), ph[t][1])
    elif kind == 'drop stamp turn': del ph[random.randint(0, len(ph) - 1)]
    elif kind == 'drop phase': del P[random.randrange(len(P))]
    elif kind == 'stamp phase moved to the end': P.append(P.pop(pi))
    elif kind == 'reverse program': P.reverse()
    v1 = verdict(P, lambda Q: seg(n, Q)); v2 = verdict(P, lambda Q: literal(n, Q, 60000))
    assert v1 == v2, (kind, v1, v2)
    d = kinds.setdefault(kind, {}); d[v1] = d.get(v1, 0) + 1
print('mutation controls on a 700-site program (seg and literal referees agree on all 400 mutants):')
for k_, d in sorted(kinds.items()): print(f'    {k_:30s} {d}')
