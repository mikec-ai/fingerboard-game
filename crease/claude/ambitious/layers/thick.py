"""Item 5: thickness.  For each thickness budget tau, search (N, rhomax) for the uniform word and
keep the cheapest program whose MEASURED peak stack thickness (check.mjs --thickness) is <= tau.
Also reports total crease work (layers creased, summed over turns)."""
import sys, os, json, subprocess, tempfile, math
import capfold as cf
from dump import dump
here = os.path.dirname(os.path.abspath(__file__)); tmp = tempfile.mkdtemp(prefix='layers_thick_')
n = int(sys.argv[1]) if len(sys.argv) > 1 else 20000
def run(N, rho):
    U = cf.Uniform(2 * N, rhomax=rho, Pmax=64 * (rho + 1)); out = []; U.emit(0, 1, n, out)
    f = os.path.join(tmp, 'p.txt'); dump(f, n, 2 * N, 'uniform', out)
    r = subprocess.run(['node', os.path.join(here, 'check.mjs'), f, '--thickness'], capture_output=True, text=True)
    assert r.returncode == 0, r.stdout
    return json.loads(r.stdout.strip().split('\n')[-1])
res = {}
for N in (1, 2, 3, 4, 6, 8, 12, 16, 24, 32, 48, 64):
    for rho in (1, 2, 3, 4, 6, 8, 12, 16, 32):
        r = run(N, rho); res[(N, rho)] = r
print(f'uniform word, n = {n}; single folds: {n} turns at thickness 2')
print(' tau | best turns  turns/n  saving | N  rho | measured peak | max layers creased | writes/n | 4n/tau (lower bd) | model 2(rho+1)(rho+1+lgN)/(rho tau) n')
for tau in (8, 16, 32, 64, 128, 256, 512, 1024):
    ok = [(r['turns'], k) for k, r in res.items() if r['peakThickness'] <= tau]
    if not ok: continue
    t, (N, rho) = min(ok); r = res[(N, rho)]
    model = 2 * (rho + 1) * (rho + 1 + math.log2(N)) / (rho * tau) * n
    print(f'{tau:5d} | {t:8d}   {t/n:.4f}  {n/t:6.2f} | {N:2d} {rho:3d} | {r["peakThickness"]:6d} | {r["maxStraight"]:4d} | {r["writes"]/n:.3f} | {4*n/tau:9.0f} | {model:9.0f}')
print('\npeak thickness of group phases as measured:  (N, rho) -> peak')
print('  ' + '  '.join(f'({N},{rho})->{res[(N, rho)]["peakThickness"]}' for N in (4, 16) for rho in (1, 3, 8)))
