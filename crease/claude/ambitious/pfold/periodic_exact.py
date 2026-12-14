"""Exact F of periodic words (prefixes of u^infinity) from the exhaustive tables, n <= 18: dependence on the period p."""
import itertools
from words import periodic
from table_exact import T, code
if __name__ == '__main__':
    for var in ('carried', 'strict'):
        print('== %s: max over u of F(u^inf[1..n]) (mean in brackets), by least period p ==' % var)
        print('  p  ' + ' '.join('    n=%2d   ' % n for n in (12, 14, 16, 18)))
        for p in range(1, 10):
            row = []
            for n in (12, 14, 16, 18):
                vals = []
                for u in itertools.product((1, -1), repeat=p):
                    if any(p % d == 0 and u == u[:d] * (p // d) for d in range(1, p)): continue
                    vals.append(T[n, var][code(periodic(list(u), n))])
                row.append('%2d (%5.2f)' % (max(vals), sum(vals) / len(vals)))
            print(' %2d  ' % p + ' '.join(row))
        print(' all ' + ' '.join('%2d (%5.2f)' % (max(T[n, var]), sum(T[n, var]) / 2 ** n) for n in (12, 14, 16, 18)))
