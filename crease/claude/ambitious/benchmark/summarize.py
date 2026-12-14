"""Tables from bench.py output.  usage: python3 summarize.py out/results.jsonl"""
import json, sys, collections
import numpy as np
from detectors import PROVENANCE

CODE = ['gzip', 'bzip2', 'xz', 'zstd', 'brotli', 'markov', 'mlp', 'gru', 'stride', 'greedy', 'column', 'apc1']
STAT = ['acf_max_z', 'portmanteau_z', 'port_long_z', 'spec_max']
recs = [json.loads(l) for l in open(sys.argv[1] if len(sys.argv) > 1 else 'out/results.jsonl')]
groups = collections.OrderedDict()
order = ['iid', 'lfsr', 'thue', 'toeplitz', 'gpf', 'comb', 'rfp', 'mosaic', 'wprime', 'cube']
recs.sort(key=lambda r: (order.index(r['family']), r['n'], sorted((k, float(v)) for k, v in r['params'].items()), r['seed']))
for r in recs: groups.setdefault((r['family'], json.dumps(r['params'], sort_keys=True), r['n']), []).append(r)

def mean(v):
    v = [x for x in v if x is not None]
    return float(np.mean(v)) if v else None
def get(rs, role, key): return mean([r['det'][role].get(key) for r in rs])
def fmt(v, w=6, p=3): return ('%*.*f' % (w, p, v)) if v is not None else ' ' * (w - 1) + '-'
def label(fam, params, n):
    p = json.loads(params); s = fam + (''.join(' %s=%s' % kv for kv in sorted(p.items())) if p else '')
    return '%-22s n=%-7d' % (s, n)

null = {}                                   # per test length: null extremes from iid words
for (fam, params, n), rs in groups.items():
    if fam == 'iid':
        null[n] = {k: max(r['det']['S'][k] for r in rs) for k in STAT}
        null[n].update({'min_' + k: min(r['det']['S'][k] for r in rs if k in r['det']['S']) for k in CODE if any(k in r['det']['S'] for r in rs)})

print('DETECTOR PROVENANCE'); 
for k in CODE + STAT + ['lc_frac']: print('  %-14s %s' % (k, PROVENANCE.get(k, '?')))
print('\nNULL CALIBRATION (iid words, max of each statistic / min of each code length over seeds)')
for n in sorted(null): print('  n=%-7d' % n, ' '.join('%s=%.2f' % (k, null[n][k]) for k in STAT), '|', ' '.join('%s>=%.4f' % (k[4:], v) for k, v in null[n].items() if k.startswith('min_')))

print('\nTABLE 1. Certificate rates and code lengths of the STRUCTURED word, bits/symbol (mean over seeds).')
print('  turns = fold cost upper bound; naive = turns*(ceil(log2 n)+3)/len; code = explicit prefix code of the program (cube family);')
print('  cls12 = log2(size of 13-mer-matched class)/len (lower bound); ham = Hamming distance to the control / len.')
print('%-32s %3s %7s %6s %6s %5s %4s | %s' % ('family', 'sd', 'turns', 'naive', 'code', 'cls12', 'ham', ' '.join('%6s' % c for c in CODE)))
for (fam, params, n), rs in groups.items():
    m = [r['meta'] for r in rs]
    print('%-32s %3d %7s %s %s %s %s | %s' % (label(fam, params, n), len(rs),
          ('%d' % mean([x.get('cost') for x in m])) if rs[0]['certified'] else '-',
          fmt(mean([x.get('fold_rate') for x in m])), fmt(mean([x.get('code_rate') for x in m])),
          fmt(mean([r['ctrl']['C12a']['class_bps'] for r in rs]), 5, 2), fmt(mean([r['ctrl']['C12a']['hamming'] for r in rs]), 4, 2),
          ' '.join(fmt(get(rs, 'S', c)) for c in CODE)))

def gap(rs, c):
    g = []; nz = []
    for r in rs:
        d = r['det']
        if c not in d['S'] or c not in d['C12a']: continue
        g.append((d['C12a'][c] + d['C12b'][c]) / 2 - d['S'][c]); nz.append(abs(d['C12a'][c] - d['C12b'][c]))
    return (float(np.mean(g)), float(np.mean(nz))) if g else (None, None)

print('\nTABLE 2. DETECTION GAP vs the 13-mer-matched twin: (control bps) - (structured bps).  * = gap > max(0.002, 5 x |C12a-C12b|).')
print('%-32s | %s' % ('family', ' '.join('%7s' % c for c in CODE)))
verdict = {}
for (fam, params, n), rs in groups.items():
    cells = []
    for c in CODE:
        g, nz = gap(rs, c)
        if g is None: cells.append('      -'); continue
        hit = g > max(0.002, 5 * nz); verdict[(fam, params, n, c)] = hit
        cells.append('%6.3f%s' % (g, '*' if hit else ' '))
    print('%-32s | %s' % (label(fam, params, n), ' '.join(cells)))

print('\nTABLE 3. Classical statistics: structured / 13-mer twin   (null max for this length in NULL CALIBRATION).')
print('  ! = structured > 2 x null max and > 2 x twin (distinguishes from the twin);  r = > 2 x null max only (distinguishes from random only).')
print('%-32s | %s | %s' % ('family', ' | '.join('%19s' % c for c in STAT), 'lc_frac  lin2_mdl'))
for (fam, params, n), rs in groups.items():
    cells = []
    for c in STAT:
        s = get(rs, 'S', c); t = (get(rs, 'C12a', c) + get(rs, 'C12b', c)) / 2; nm = null.get(n, {}).get(c)
        flag = ' '
        if nm is not None and s > 2 * nm: flag = '!' if s > 2 * max(t, 1.0) else 'r'
        verdict[(fam, params, n, c)] = flag
        cells.append('%8.1f /%8.1f%s' % (s, t, flag))
    print('%-32s | %s | %.4f   %.4f' % (label(fam, params, n), ' | '.join(cells), get(rs, 'S', 'lc_frac'), get(rs, 'S', 'lin2_mdl')))

print('\nTABLE 4. Cube sweep: certified code rate vs what detectors achieve (structured word; bits/symbol).')
print('  best-blind = min over compressors and Markov; best-arith = min(stride, greedy, column); port_long = long-lag Box-Pierce z of the')
print('  structured word, twin = same statistic on its 13-mer twin (iid null maxima are in NULL CALIBRATION).')
print('%-32s %6s %6s | %9s %9s %9s | %9s %9s' % ('family', 'naive', 'code', 'best-blind', 'best-arith', 'mlp', 'port_long', 'twin'))
for (fam, params, n), rs in groups.items():
    if fam != 'cube': continue
    bb = min(get(rs, 'S', c) for c in ('gzip', 'bzip2', 'xz', 'zstd', 'brotli', 'markov') if get(rs, 'S', c) is not None)
    ba = min(get(rs, 'S', c) for c in ('stride', 'greedy', 'column'))
    print('%-32s %s %s | %9.4f %9.4f %9.4f | %9.1f %9.1f' % (label(fam, params, n), fmt(mean([r['meta']['fold_rate'] for r in rs])),
          fmt(mean([r['meta']['code_rate'] for r in rs])), bb, ba, get(rs, 'S', 'mlp'), get(rs, 'S', 'port_long_z'),
          (get(rs, 'C12a', 'port_long_z') + get(rs, 'C12b', 'port_long_z')) / 2))
print('\nTABLE 5. Is fold cost predictive?  cert = min(naive, code) certified bits/symbol (capped at 1 for the rank correlation); best code length reached by each detector class.')
print('%-32s %6s | %10s %10s %10s %10s' % ('family', 'cert', 'compressors', 'blind-any', 'arith-aware', 'informed'))
rows = []
for (fam, params, n), rs in groups.items():
    if not rs[0]['certified']: continue
    cert = min(v for v in (mean([r['meta'].get('fold_rate') for r in rs]), mean([r['meta'].get('code_rate') for r in rs])) if v is not None)
    def best(cs):
        v = [get(rs, 'S', c) for c in cs]; v = [x for x in v if x is not None]
        return min(v)
    b1 = best(['gzip', 'bzip2', 'xz', 'zstd', 'brotli']); b2 = best(['gzip', 'bzip2', 'xz', 'zstd', 'brotli', 'markov', 'mlp', 'gru'])
    b3 = best(['stride', 'greedy']); b4 = best(['column', 'apc1'])
    rows.append((min(cert, 1.0), b1, b2, b3, b4, fam))
    print('%-32s %6.3f | %10.3f %10.3f %10.3f %10.3f' % (label(fam, params, n), cert, b1, b2, b3, b4))
from scipy.stats import spearmanr
for name, sel in (('all certified families', lambda r: True), ('lattice families (not cube)', lambda r: r[5] != 'cube'), ('cube only', lambda r: r[5] == 'cube')):
    R = [r for r in rows if sel(r)]
    print('  Spearman rank correlation of cert with best blind / best overall code length, %s (%d groups): %.2f / %.2f' % (
          name, len(R), spearmanr([r[0] for r in R], [r[2] for r in R])[0], spearmanr([r[0] for r in R], [min(r[1:5]) for r in R])[0]))
print('\nrecords: %d, total detector seconds: %.0f' % (len(recs), sum(r['secs'] for r in recs)))
