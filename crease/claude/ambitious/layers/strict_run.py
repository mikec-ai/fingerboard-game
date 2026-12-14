"""Strict-rule (no tip may lie on a hinge) capped programs for the uniform word, replayed by
check.mjs --strict with the cap enforced.  usage: python3 strict_run.py [--quick]"""
import sys, os, json, subprocess, tempfile, time
import capfold as cf
from dump import dump
here = os.path.dirname(os.path.abspath(__file__)); tmp = os.environ.get('LAYERS_TMP') or tempfile.mkdtemp(prefix='layers_strict_')
os.makedirs(tmp, exist_ok=True)
quick = '--quick' in sys.argv
print('     n    K  kappa2  strict turns  turns/n  saving  n/kappa2  carried turns  maxLayers  tipContacts')
for K in (4, 8, 16, 32):
    for n in ((1000, 10000) if quick else (1000, 10000, 100000, 1000000)):
        U = cf.Uniform(K, strict=True); T = U.T(n); k2 = U.kap
        carried = cf.Uniform(K).T(n)
        if n <= 100000:
            out = []; U.emit(0, 1, n, out); assert cf.cost(out) == T
            f = os.path.join(tmp, f's_{n}_{K}.txt'); dump(f, n, K, 'uniform', out)
            r = subprocess.run(['node', os.path.join(here, 'check.mjs'), f, '--strict'], capture_output=True, text=True)
            assert r.returncode == 0, r.stdout
            j = json.loads(r.stdout.strip().split('\n')[-1]); os.remove(f)
            assert j['turns'] == T and j['tipContacts'] == 0 and j['maxStraight'] <= K
            extra = f"{j['maxStraight']:6d}  {j['tipContacts']:6d}   replayed --strict"
        else:
            extra = '                 planned cost only (not replayed)'
        print(f'{n:8d} {K:3d} {k2:5d}  {T:10d}   {T/n:.4f}  {n/T:6.2f}  {n/k2:8.0f}  {carried:10d}   {extra}', flush=True)
