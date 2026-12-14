"""Emit seeded test pairs with certificates.

  python3 emit_pairs.py --out DIR [--family cube --params '{"k": 11}'] [--n 262143] [--count 8] [--seed 1] [--h 12]
  python3 emit_pairs.py --verify DIR

Each pair i consists of two 0/1 text files pair_i/a.txt and pair_i/b.txt in random order: one is a
fold-structured word (M = 1, V = 0), the other a uniformly random word with identical counts of
every substring of length <= h+1 (Euler-tour shuffle) and the same first/last h letters.
answers.json says which is which and holds, for the structured member, the certificate: the fold
program (phases of [hinge, sense] turns; every turn reflects everything left of the hinge), its
number of turns, and the window [offset, length] of the parent word that the test string is.
--verify replays every certificate with the referee and re-checks the matched counts.
Nothing here downloads data or calls a model; everything is generated from the seed.
"""
import argparse, hashlib, json, os
import numpy as np
import foldgen as G, euler as E

def emit(a):
    os.makedirs(a.out, exist_ok=True); params = json.loads(a.params); answers = []
    for i in range(a.count):
        seed = a.seed * 100003 + i
        bits, prog, meta = G.generate(a.family, a.n, seed, **params)
        rng = np.random.default_rng([seed, 4242])
        ctrl, method = E.euler_shuffle(bits, a.h, rng)
        assert E.same_counts(bits, ctrl, a.h)
        swap = bool(rng.integers(0, 2)); d = os.path.join(a.out, 'pair_%03d' % i); os.makedirs(d, exist_ok=True)
        txt = [''.join(map(str, v.tolist())) for v in ((ctrl, bits) if swap else (bits, ctrl))]
        for name, t in zip('ab', txt): open(os.path.join(d, name + '.txt'), 'w').write(t + '\n')
        answers.append({'pair': i, 'structured': 'b' if swap else 'a', 'family': a.family, 'params': params, 'parent_n': a.n,
                        'seed': seed, 'h': a.h, 'shuffle': method, 'length': len(bits), 'window': meta.get('window', [0, a.n]),
                        'turns': meta['cost'], 'naive_rate': meta['fold_rate'], 'code_rate': meta.get('code_rate'),
                        'sha256': {n_: hashlib.sha256(t.encode()).hexdigest() for n_, t in zip('ab', txt)},
                        'program': [[[int(h), int(s)] for (h, s) in ph] for ph in prog]})
        print('pair %d: %s n=%d turns=%d naive=%.3f bps%s, control differs at %.1f%% of sites' % (i, a.family, len(bits), meta['cost'],
              meta['fold_rate'], (' code=%.3f bps' % meta['code_rate']) if 'code_rate' in meta else '', 100 * float((bits != ctrl).mean())))
    json.dump(answers, open(os.path.join(a.out, 'answers.json'), 'w'))
    print('wrote %d pairs to %s (answers.json holds labels and certificates)' % (a.count, a.out))

def verify(d):
    answers = json.load(open(os.path.join(d, 'answers.json'))); ok = 0
    for a in answers:
        s = {n_: open(os.path.join(d, 'pair_%03d' % a['pair'], n_ + '.txt')).read().strip() for n_ in 'ab'}
        for n_ in 'ab': assert hashlib.sha256(s[n_].encode()).hexdigest() == a['sha256'][n_]
        x = {n_: np.frombuffer(s[n_].encode(), dtype=np.uint8) - 48 for n_ in 'ab'}
        prog = [[(h, sg) for h, sg in ph] for ph in a['program']]
        word, _ = G.word_of(a['parent_n'], prog)                       # C referee, carried rule
        lo, ln = a['window']; st = a['structured']; other = 'b' if st == 'a' else 'a'
        assert np.array_equal(word[lo:lo + ln], x[st]), 'certificate does not reproduce the structured word'
        assert sum(len(ph) for ph in prog) == a['turns']
        assert E.same_counts(x[st], x[other], a['h']), 'control does not match the local counts'
        try: strict = bool(np.array_equal(G.replay_c(a['parent_n'], prog, strict=True)[0][1:-1] == 1, word == 1))
        except G.Illegal: strict = False
        ok += 1
        print('pair %d ok: %d turns reproduce the structured word; (h+1)=%d-mer counts match; strict-legal: %s' % (a['pair'], a['turns'], a['h'] + 1, strict))
    print('verified %d/%d pairs' % (ok, len(answers)))

if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--out'); ap.add_argument('--verify'); ap.add_argument('--family', default='cube')
    ap.add_argument('--params', default='{"k": 11}'); ap.add_argument('--n', type=int, default=2 ** 18 - 1)
    ap.add_argument('--count', type=int, default=8); ap.add_argument('--seed', type=int, default=1); ap.add_argument('--h', type=int, default=12)
    a = ap.parse_args(); G.build_lib()
    if a.verify: verify(a.verify)
    else: emit(a)
