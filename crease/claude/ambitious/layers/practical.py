"""Item 4: explicit capped programs for uniform, pleat and random words, replayed by the
independent checker check.mjs (which enforces the cap), compared with n single folds.
usage: python3 practical.py [--quick]     (program files go to $LAYERS_TMP or a temp dir)"""
import sys, os, json, subprocess, tempfile, time
import numpy as np
import capfold as cf
from dump import dump
quick = '--quick' in sys.argv
tmp = os.environ.get('LAYERS_TMP') or tempfile.mkdtemp(prefix='layers_')
os.makedirs(tmp, exist_ok=True)
here = os.path.dirname(os.path.abspath(__file__))
def check(path, *flags):
    r = subprocess.run(['node', os.path.join(here, 'check.mjs'), path, *flags], capture_output=True, text=True)
    out = r.stdout.strip().split('\n')[-1]
    if r.returncode != 0: raise SystemExit(f'CHECKER REJECTED {path}: {out} {r.stderr}')
    return json.loads(out)
Ns = [100, 1000, 10000] if quick else [100, 1000, 10000, 100000]
rows = []
print('family   n       K   turns   turns/n  saving  n/floor(K/2)  game-LB  maxLayers  phases')
for K in (4, 8, 16, 32):
    for n in Ns:
        prog = cf.uniform(n, K)
        lb = cf.lower_bound(n, K) if n <= 10000 else None
        for fam, p, tgt in (('uniform', prog, 'uniform'), ('pleat', cf.twist(prog), 'pleat')):
            f = os.path.join(tmp, f'{fam}_{n}_{K}.txt'); dump(f, n, K, tgt, p)
            r = check(f); os.remove(f)
            assert r['turns'] == cf.cost(p) and r['maxStraight'] <= K
            rows.append(dict(family=fam, n=n, K=K, turns=r['turns'], lb=lb, maxStraight=r['maxStraight'], phases=r['phases'], writes=r['writes']))
            print(f"{fam:8s} {n:6d} {K:3d} {r['turns']:7d}  {r['turns']/n:.4f}  {n/r['turns']:6.2f}  {n/(K//2):10.1f}  {str(lb):>7s}  {r['maxStraight']:5d}  {r['phases']:6d}", flush=True)
        seeds = (1, 2, 3) if n <= 10000 else (1,)
        ts = []
        for seed in seeds:
            w = np.random.default_rng(seed).choice([-1, 1], n)
            p = cf.majority(w, K)
            f = os.path.join(tmp, f'random_{n}_{K}_{seed}.txt'); dump(f, n, K, w, p)
            r = check(f); os.remove(f); ts.append(r['turns'])
            assert r['maxStraight'] <= K
        t = sum(ts) / len(ts)
        rows.append(dict(family='random', n=n, K=K, turns=t, seeds=len(seeds), maxStraight=r['maxStraight']))
        print(f"{'random':8s} {n:6d} {K:3d} {t:7.0f}  {t/n:.4f}  {n/t:6.2f}  {'':10s}  {'':>7s}  {r['maxStraight']:5d}  (mean of {len(seeds)} seeds)", flush=True)
with open(os.path.join(here, 'data', 'practical_quick.jsonl' if quick else 'practical.jsonl'), 'w') as f:
    for r in rows: f.write(json.dumps(r) + '\n')
print('all programs accepted by check.mjs with the cap enforced')
