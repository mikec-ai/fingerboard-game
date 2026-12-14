"""Run the detector battery on structured words and their matched controls.

usage: python3 bench.py [--long] [--quick] [--out results.jsonl] [--jobs N]
One task = one (family, params, n, seed).  For each task: generate the structured word (with its
fold program when the family is a fold family), draw Euler-shuffle controls C8 (9-mer counts
matched) and two independent C12 (13-mer counts matched), run every detector on all four strings.
"""
import argparse, json, math, os, sys, time
import numpy as np

CODEC = '/Users/collier/projects/fingerboard-game-signals/crease/signals/codec.py'

def evaluate(x, nn_level, seed, codec=False):
    import detectors as D, nn
    r = {}; t0 = time.time()
    r.update(D.compressors(x))
    r.update(D.markov(x, 24))
    z = D.acf_z(x)
    r.update(D.classical(x, z)); r.update(D.lincomp(x))
    r.update(D.stride(x, z)); r.update(D.greedy(x, z)); r.update(D.column(x, z))
    if nn_level >= 1: r['mlp'] = nn.mlp_bps(x, seed=seed)
    if nn_level >= 2: r['gru'] = float(nn.gru_bps(x, seed=seed))
    if codec: r.update(D.apc1(x, CODEC))
    r['secs'] = round(time.time() - t0, 1)
    return {k: (float(v) if isinstance(v, (np.floating,)) else v) for k, v in r.items()}

def run_task(task):
    import foldgen as G, euler as E
    fam, params, n, seed, nn_level, codec = task
    t0 = time.time()
    bits, prog, meta = G.generate(fam, n, seed, **params)
    rec = {'family': fam, 'params': params, 'n': len(bits), 'parent_n': n, 'seed': seed, 'certified': prog is not None,
           'meta': {k: v for k, v in meta.items() if k != 'colmod'}}
    rng = np.random.default_rng([seed, n, 777])
    strings = {'S': bits}; rec['ctrl'] = {}
    for name, h in (('C8', 8), ('C12a', 12), ('C12b', 12)):
        y, method = E.euler_shuffle(bits, h, rng)
        assert E.same_counts(bits, y, h)
        strings[name] = y
        rec['ctrl'][name] = {'h': h, 'method': method, 'hamming': float((y != bits).mean()),
                             'class_bps': E.class_bits(bits, h) / len(bits)}
    rec['det'] = {name: evaluate(s, nn_level, seed, codec) for name, s in strings.items()}
    rec['secs'] = round(time.time() - t0, 1)
    return rec

def tasks(long=False, quick=False):
    T = []
    def add(fam, n, seeds, nn_level=1, codec=False, **params):
        for s in seeds: T.append((fam, params, n, s, nn_level, codec))
    N16, N18, N20, N22 = 2 ** 16 - 1, 2 ** 18 - 1, 2 ** 20 - 1, 2 ** 22 - 1
    if quick:
        add('iid', N16, [1, 2, 3]); add('wprime', N16, [1], nn_level=2, codec=True)
        add('cube', N18, [1], k=10); add('cube', N18, [1], k=12); add('mosaic', N16, [1], K=32, mbar=3)
        return T
    S2, S3 = [1, 2], [1, 2, 3]
    for n in (N16, 2 ** 17, N18, 2 ** 19):                              # nulls for every test length
        add('iid', n, S2, nn_level=2 if n <= 2 ** 17 else 1); add('iid', n, list(range(3, 11)), nn_level=0)
    for n in (N16, N18):
        g = 2 if n == N16 else 1
        add('lfsr', n, S2); add('thue', n, [1]); add('toeplitz', n, S2)
        add('gpf', n, S2, nn_level=g); add('comb', n, S2, nn_level=g)
        add('wprime', n, S3, nn_level=g, codec=True)
    for mbar in (1, 3, 10, 30, 100):                                    # fold-cost sweeps
        add('mosaic', N18, S2, codec=(mbar == 3), K=32, mbar=mbar)
    for mbar in (1, 3, 10, 30):
        add('mosaic', N16, S2, nn_level=2 if mbar in (1, 3) else 1, K=32, mbar=mbar)
    for k in (16, 128, 1024, 8192):
        add('rfp', N18, S2, k=k)
    for k in (7, 8, 9, 10, 11, 12, 13):
        add('cube', N18, S3, nn_level=2 if k in (10, 12) else 1, k=k)
    for k in (8, 9, 10, 11, 12, 13):
        add('cube', N20, S2, k=k)
    add('cube', N18, S2, k=10, mid=False)                               # whole word: the ends give it away
    if long:
        add('iid', N20, S2); add('iid', N20, list(range(3, 11)), nn_level=0)
        add('iid', 2 ** 21, S2); add('iid', 2 ** 21, list(range(3, 11)), nn_level=0)
        add('wprime', N20, S2, codec=True); add('gpf', N20, [1]); add('comb', N20, [1])
        for mbar in (3, 30, 300): add('mosaic', N20, [1], K=32, mbar=mbar)
        for k in (9, 10, 11, 12, 13, 14): add('cube', N22, S2, k=k)
    return T

if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--long', action='store_true'); ap.add_argument('--quick', action='store_true')
    ap.add_argument('--out', default='results.jsonl'); ap.add_argument('--jobs', type=int, default=max(1, (os.cpu_count() or 4) - 2))
    a = ap.parse_args()
    import foldgen; foldgen.build_lib()
    T = tasks(a.long, a.quick)
    T.sort(key=lambda t: -t[2] * (1 + 3 * (t[4] >= 1) + 4 * (t[4] >= 2)))                        # big jobs first
    import multiprocessing as mp
    t0 = time.time(); done = 0
    with mp.get_context('spawn').Pool(a.jobs) as pool, open(a.out, 'w') as f:
        for rec in pool.imap_unordered(run_task, T):
            f.write(json.dumps(rec) + '\n'); f.flush(); done += 1
            print('[%4.0fs] %3d/%d %-8s %-22s n=%d seed=%d (%.0fs)' % (time.time() - t0, done, len(T), rec['family'],
                  json.dumps(rec['params']), rec['n'], rec['seed'], rec['secs']), flush=True)
    print('total %.0fs, %d tasks -> %s' % (time.time() - t0, len(T), a.out))
