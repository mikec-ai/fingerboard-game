"""Small-data tables for the report: cheapest words, m-sequences, linear complexity, Sturmian class-runs."""
import sys, os, math, itertools, json
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fold-compress'))
from words import *
from table_exact import T, code
from onephase import run as full_phases
from foldlib import half_phase
from accordion import predicted
def decode(v, n): return [-1 if (v >> i) & 1 else 1 for i in range(n)]

print('== cheapest words of model A at n = 2R+1 (carried): count with F = min, and how many are one-phase words ==')
for R in range(2, 9):
    n = 2 * R + 1; tab = T[n, 'carried']; mn = min(tab); mins = {v for v in range(2 ** n) if tab[v] == mn}
    one = set()
    for hs in full_phases(R, False):
        if len(hs) + 1 != mn: continue
        for ss in itertools.product((1, -1), repeat=len(hs)):
            z = half_phase(hs, ss, R)
            for s0 in (1, -1):
                w = [-z[c] for c in range(R, 0, -1)] + [s0] + [z[d] for d in range(1, R + 1)]
                one.add(code([int(x) for x in w]))
    hsets = [hs for hs in full_phases(R, False) if len(hs) + 1 == mn]
    print('n = %2d  min F = %d  #words at min = %4d  #one-phase words with min turns = %4d  equal sets: %s  hinge sets: %s' % (n, mn, len(mins), len(one), mins == one, hsets))

print('== model A_3 (Z-move = two hinges with nondecreasing gap at unit cost), exhaustive ==')
for line in open('data/exact3.log'):
    r = json.loads(line); h = {int(k): v for k, v in r['hist'].items()}
    print('n = %2d  uniform %2d  min %d (%d words)  mean %.3f  max %d' % (r['n'], r['uniform'], min(h), h[min(h)], r['mean'], r['max']))
for K in (1, 2):
    n = 2 * 3 ** K - 1; f = 'data/F3_carried_%d.bin' % n
    if not os.path.exists(f): continue
    tab = open(f, 'rb').read(); mn = min(tab); mins = {v for v in range(2 ** n) if tab[v] == mn}
    acc = set()
    for ss in itertools.product((1, -1), repeat=2 * K + 1):
        s = [{1: ss[1 + 2 * e], 2: ss[2 + 2 * e]} for e in range(K)]
        acc.add(code(predicted(3, K, ss[0], s)))
    leg = [code([g * x for x in toeplitz_legendre(n, 3)]) for g in (1, -1)]
    print('A_3, n = %d = 2*3^%d - 1: min cost %d = K+1; words at min: %d; radix-3 accordion words: %d; sets equal: %s; Legendre-3 Toeplitz word at min: %s'
          % (n, K, mn, len(mins), len(acc), mins == acc, all(v in mins for v in leg)))
if os.path.exists('data/F5_carried_9.bin'):
    tab = open('data/F5_carried_9.bin', 'rb').read(); mn = min(tab); mins = {v for v in range(2 ** 9) if tab[v] == mn}
    acc = {code(predicted(5, 1, ss[0], [{j: ss[j] for j in range(1, 5)}])) for ss in itertools.product((1, -1), repeat=5)}
    print('A_5, n = 9 = 2*5 - 1: min cost %d; words at min: %d; radix-5 accordion words: %d; sets equal: %s; cost of Legendre-5 Toeplitz word: %d; of the (+-+-) Toeplitz word: %d'
          % (mn, len(mins), len(acc), mins == acc, tab[code(toeplitz_legendre(9, 5))], tab[code(toeplitz_pattern(9, 5, [1, -1, 1, -1]))]))
for p in (5, 7):
    n = 2 * p - 1; tabA = T[n, 'carried']
    print('model A, n = %d = 2*%d - 1: F(Legendre-%d Toeplitz) = %d, min over words = %d' % (n, p, p, tabA[code(toeplitz_legendre(n, p))], min(tabA)))

print('== m-sequences, exact F (carried/strict) over all cyclic shifts and both signs ==')
for k in (3, 4):
    n = 2 ** k - 1; base = mseq(k); vals = []
    for sh in range(n):
        w = base[sh:] + base[:sh]
        vals.append((T[n, 'carried'][code(w)], T[n, 'strict'][code(w)]))
    tab = T[n, 'carried']
    print('k = %d n = %d: F over shifts min/mean/max = %d / %.2f / %d (carried); all words: mean %.2f max %d; linear complexity %d'
          % (k, n, min(v[0] for v in vals), sum(v[0] for v in vals) / n, max(v[0] for v in vals), sum(tab) / 2 ** n, max(tab), berlekamp_massey(base + base)))
w = mseq(5, 18)
print('k = 5, prefix n = 18 of the period-31 m-sequence: F = %d (mean over all words %.2f)' % (T[18, 'carried'][code(w)], sum(T[18, 'carried']) / 2 ** 18))

print('== linear complexity (Berlekamp-Massey over GF(2)) of cheap words ==')
for n in (255, 1023, 2047):
    print('n = %4d  paperfolding LC = %4d   Legendre-3 Toeplitz LC = %4d   Thue-Morse LC = %4d   (n/2 = %.1f)   F(paperfolding) = %d'
          % (n, berlekamp_massey(paperfolding(n)), berlekamp_massey(toeplitz_legendre(n, 3)), berlekamp_massey(thue_morse(n)), n / 2, round(math.log2(n + 1))))

print('== Sturmian words: total number of runs over the residue classes mod q (Theorem S), q = convergent denominator near sqrt(n) ==')
def convergents(alpha, qmax):
    qs = []; a = alpha; h0, h1, k0, k1 = 0, 1, 1, 0
    while True:
        ai = math.floor(a); h0, h1 = h1, ai * h1 + h0; k0, k1 = k1, ai * k1 + k0
        if k1 > qmax: return qs
        qs.append(k1)
        if a - ai < 1e-12: return qs
        a = 1 / (a - ai)
def class_runs(w, q):
    tot = 0
    for r in range(q):
        sub = w[r::q]; tot += 1 + sum(1 for i in range(1, len(sub)) if sub[i] != sub[i - 1])
    return tot
for name, alpha in (('Fibonacci (golden)', (math.sqrt(5) - 1) / 2), ('sqrt2-1', math.sqrt(2) - 1), ('pi-3', math.pi - 3), ('e-2', math.e - 2)):
    for n in (10 ** 4, 10 ** 5, 10 ** 6):
        w = sturmian(n, alpha, 0.123) if 'Fib' not in name else sturmian(n, alpha)
        qs = convergents(alpha, n); best = min(((class_runs(w, q), q) for q in qs if q <= n), key=lambda t: t[0])
        print('%-20s n = %8d  runs(w) = %7d  best q = %5d  sum of class runs = %6d  = %.2f sqrt(n)  (bound 5 sqrt(n) = %d)'
              % (name, n, class_runs(w, 1), best[1], best[0], best[0] / math.sqrt(n), 5 * math.sqrt(n)))
