"""Exact F (from fold-compress/data) for named families, n <= 18."""
import os, sys
from words import *
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fold-compress', 'data')
def load(n, var): return open(os.path.join(D, f'F_{var}_{n}.bin'), 'rb').read()
T = {(n, v): load(n, v) for n in range(1, 19) for v in ('carried', 'strict')}
fams = {'uniform': uniform, 'paperfold': paperfolding, 'T3=Leg3': lambda n: toeplitz_legendre(n, 3),
        'Leg5': lambda n: toeplitz_legendre(n, 5), 'Leg7': lambda n: toeplitz_legendre(n, 7),
        'acc5(+-+-)': lambda n: toeplitz_pattern(n, 5, [1, -1, 1, -1]),
        'chi-8': lambda n: chi8(n, -8), 'chi+8': lambda n: chi8(n, 8), 'ThueMorse': thue_morse,
        'RudinShap': rudin_shapiro, 'perdoubl': period_doubling, 'Fibonacci': fibonacci,
        'mseq4': lambda n: periodic(mseq(4), n), 'mseq5': lambda n: mseq(5, n)}
if __name__ == '__main__':
    ns = list(range(6, 19))
    print('carried/strict exact F;  last columns: mean over all words (carried)')
    print('%-11s' % 'n', ' '.join('%5d' % n for n in ns))
    for name, f in fams.items():
        print('%-11s' % name, ' '.join('%2d/%-2d' % (T[n, 'carried'][code(f(n))], T[n, 'strict'][code(f(n))]) for n in ns))
    print('%-11s' % 'mean', ' '.join('%5.2f' % (sum(T[n, 'carried']) / 2 ** n) for n in ns))
    print('%-11s' % 'min', ' '.join('%5d' % min(T[n, 'carried']) for n in ns))
    print('%-11s' % 'max', ' '.join('%5d' % max(T[n, 'carried']) for n in ns))
