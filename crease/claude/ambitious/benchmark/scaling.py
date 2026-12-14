"""Where does the blind Box-Pierce test start to see cube words, as n grows?
usage: python3 scaling.py [--long]     (--long adds the 2^22 parent word)
Prints, per parent length and depth k: certified code rate and the long-lag Box-Pierce z of the
structured word (2 seeds), next to the maximum of the same statistic over 6 iid words."""
import sys, numpy as np
from multiprocessing import get_context
import foldgen as G, detectors as D

def job(a):
    n, k, seed = a
    if k == 0:
        b = G.generate('iid', n, seed)[0]; rate = 0.0
    else:
        b, _, m = G.generate('cube', n, seed, k=k); rate = m['code_rate']
    c = D.classical(b)
    return (len(b), k, seed, rate, c['port_long_z'], c['acf_max_z'])

if __name__ == '__main__':
    G.build_lib(); sizes = [16, 18, 20] + ([22] if '--long' in sys.argv else [])
    jobs = []
    for m in sizes:
        jobs += [(2 ** (m - 1), 0, s) for s in range(6)]
        jobs += [(2 ** m - 1, k, s) for k in range(max(6, m // 2 - 3), m // 2 + 3) for s in (1, 2)]
    with get_context('spawn').Pool(8) as p: res = p.map(job, jobs)
    null = {}
    for (n, k, s, rate, pl, ac) in res:
        if k == 0: null[n] = max(null.get(n, -9), pl)
    print('test length  k  code rate  port_long z (2 seeds)   iid null max   detected(z > 2 x null max)')
    seen = {}
    for (n, k, s, rate, pl, ac) in res:
        if k: seen.setdefault((n, k), []).append((rate, pl))
    for (n, k), v in sorted(seen.items()):
        z = [x[1] for x in v]
        print('%10d %3d %9.3f   %8.1f %8.1f        %6.1f        %s' % (n, k, np.mean([x[0] for x in v]), z[0], z[-1], null[n], 'yes' if min(z) > 2 * max(null[n], 1.0) else 'no'))
