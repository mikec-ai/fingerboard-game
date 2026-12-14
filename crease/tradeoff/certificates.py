"""Independent, all-rational replay of Fable's nine three-point case trees.

Input is the certs directory in crease/claude/transfer-values at e695a869.
No generator, solver, floating point, or original checker is imported.
"""
from argparse import ArgumentParser
from copy import deepcopy
from fractions import Fraction as F
from functools import cache
import json
from pathlib import Path

# All endpoints in thousandths. The interval endpoints are part of the claim.
ENDS = [50, 55, 60, 65, 70, 80, 90, 100, 110, 120]


@cache
def series(t):
    """Rational enclosures for log((1+t)/(1-t)), via its positive series."""
    assert 0 <= t <= F(1, 3)
    n = 40
    low = sum(2*t**i / i for i in range(1, 2*n, 2))
    return low, low + 2*t**(2*n+1) / ((2*n+1)*(1-t*t))


@cache
def logs(x):
    """Reduce to [1,2) so every series has the same tail guarantee."""
    assert x > 0
    k = x.numerator.bit_length() - x.denominator.bit_length()
    y = x / F(2)**k
    if y < 1:
        k -= 1
        y *= 2
    a, b = series((y-1)/(y+1))
    l, h = series(F(1, 3))
    return a + min(k*l, k*h), b + max(k*l, k*h)


@cache
def tangent(a, b, s):
    # max_{x>=0}(x^s - bx) = (1-s)*(s/b)^(s/(1-s)).
    # Compare logarithms with outward bounds on both sides.
    assert a > 0 and b > 0 and 0 < s < 1
    return (1-s)*logs(a/(1-s))[0] >= s*logs(s/b)[1]


def verify(cert, lo, hi):
    rho, s = F(cert['rho']), F(cert['s'])
    assert cert['mode'] == 'case2' and cert['k'] == 3
    assert F(cert['eps']) == lo and 0 < lo < hi < F(1, 2)
    assert rho == (1-2*lo)/(1+2*lo) and 0 < s < 1
    assert s*logs((3-2*hi)/(1-2*hi))[1] <= logs(F(2))[0]
    theta = F(1, 2)-lo
    assert cert['tree'][:2] == ['S', 0] and cert['tree'][2][0] == 'R'
    leaves = lines = 0

    def walk(node, order, cells, inequalities):
        # A cell is identified by its binary address and the two indices
        # of its endpoints. Positions in order may coincide geometrically.
        nonlocal leaves, lines
        kind, *args = node
        n = len(order)
        if kind == 'S':
            index, child = args
            assert 0 <= index < len(cells)
            address, i, j = cells[index]
            at = order.index(i)+1
            assert order[at] == j
            row = order[:at] + [n, n+1] + order[at:]
            inner = [(address+'0', i, n), (address+'1', n+1, j)]
            # Endpoint inequalities in the format sum c_i*x_i <= 0.
            extra = [{i:1, n:-1}, {n:1, i:theta-1, j:-theta},
                     {n+1:-1, j:1-theta, i:theta}, {n+1:1, j:-1}]
            return walk(child, row, cells+inner, inequalities+extra)
        if kind == 'R':
            assert n == 4 and len(inequalities) == 4 and len(args) == 1
            return walk(args[0], order, cells, inequalities+[{3:1, 2:-1-rho}])
        if kind in ('H', 'T'):
            if kind == 'T':
                i, j, k, first, second = args
                assert order.index(i) < order.index(j) < order.index(k)
                a = {i:-1, j:1+rho, k:-rho}
                b = {i:rho, j:-1-rho, k:1}
            else:
                plane, first, second = args
                a = {int(i): F(x) for i, x in plane.items()}
                assert all(0 <= i < n for i in a)
                b = {i:-x for i, x in a.items()}
            walk(first, order, cells, inequalities+[a])
            walk(second, order, cells, inequalities+[b])
            return
        assert kind == 'L'
        cut, majorants, dual = args
        assert len(majorants) == len(cut) and all(0 < i < len(cells) for i in cut)
        # Prefix-free and Kraft equality are equivalent to a complete cut.
        paths = sorted(cells[i][0] for i in cut)
        assert all(not y.startswith(x) for x, y in zip(paths, paths[1:]))
        assert sum(F(1, 2**len(path)) for path in paths) == 1
        c, intercept = [F(0)]*n, F(0)
        for idx, (a, b) in zip(cut, majorants):
            a, b = F(a), F(b)
            assert tangent(a, b, s)
            _, left, right = cells[idx]
            c[right] += b
            c[left] -= b
            intercept += a
            lines += 1
        for index, weight in dual.items():
            w = F(weight)
            assert w >= 0 and 0 <= int(index) < len(inequalities)
            for i, coefficient in inequalities[int(index)].items():
                c[i] -= w * coefficient
        # Residual linear functional on ordered endpoints, x0=0, x1=1.
        # Write x_i as a sum of successive nonnegative gaps totaling one.
        # Its maximum is the largest suffix sum of the coefficients.
        suffix = F(0)
        for i in reversed(order[1:]):
            suffix += c[i]
            assert intercept + suffix <= 1
        leaves += 1

    walk(cert['tree'], [0, 1], [('', 0, 1)], [])
    return leaves, lines


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('certs', type=Path)
    args = parser.parse_args()
    if not __debug__:
        parser.error('assertions must be enabled')
    certs = {}
    for file in args.certs.glob('k3_case2_*.json'):
        cert = json.loads(file.read_text())
        lo = F(cert['eps'])
        assert lo not in certs
        certs[lo] = cert
    assert set(certs) == {F(i, 1000) for i in ENDS[:-1]}
    leaves = lines = 0
    for a, b in zip(ENDS, ENDS[1:]):
        lo, hi = F(a,1000), F(b,1000)
        count, majorants = verify(certs[lo], lo, hi)
        leaves += count
        lines += majorants
        print(f'[{lo}, {hi}]  {count} leaves  {majorants} lines')
    lo, hi = F(7,100), F(8,100)
    original = certs[lo]
    for key, value in [('s','3/4'), ('rho','3/4'), ('s','1/2'), ('tree',['S',0,['R',['L',[],[],{}]]])]:
        bad = deepcopy(original)
        bad[key] = value
        try:
            verify(bad, lo, hi)
        except AssertionError:
            continue
        raise AssertionError(f'accepted corruption of {key}')
    print(f'{len(certs)} trees, {leaves} leaves, {lines} tangent bounds. Four corruptions rejected.')


if __name__ == '__main__':
    main()
