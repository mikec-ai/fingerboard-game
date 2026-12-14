"""Study 021. Run python3 -B crease/balance/check.py from the repo root.

Finite floating-point diagnostic for local shift selection, with an exact
integer counterexample to a single shift shared by every parent.
"""
from cmath import exp as cexp
from fractions import Fraction
from math import cosh, exp, fsum, log, sqrt, tau

TOL = 1e-10


def peak(values):
    return max(max(abs(z.real), abs(z.imag)) for z in values)


def replay(size, parents, m, digits, shifts):
    """Direct DFT of two endpoint laws, independent of the weight updates."""
    retained = [m*p + (d+s) % m for p, s in zip(parents, shifts) for d in digits]
    full = [m*p + d for p in parents for d in range(m)]
    result = []
    for j in range(size):
        omega = -1j*tau*j/size
        result.append(sum(cexp(omega*x) for x in retained)/len(digits)
                      - sum(cexp(omega*x) for x in full)/m)
    return result  # Unnormalized over parents


def reproduces(q, size, r):
    """Check multipliers of (r F_{rQ} - F_Q)/(r-1), scaled by (r-1)Q.

    Sampling on a grid with 'size' points folds frequencies modulo size.
    Each mode |k| < Q must reproduce itself without any nonzero alias.
    """
    residues = [[] for _ in range(size)]
    for b in range(1-r*q, r*q):
        multiplier = (r*q-abs(b)) - max(0, q-abs(b))
        residues[b % size].append((b, multiplier))
    return all(residues[k % size] == [(k, (r-1)*q)] for k in range(1-q, q))


def experiment(p_grid, parents, m, digits, r=None):
    assert parents and len(set(parents)) == len(parents)
    assert all(0 <= p < p_grid for p in parents)
    assert digits and len(set(digits)) == len(digits)
    assert all(0 <= d < m for d in digits)
    q, n = p_grid*m, len(parents)
    size = (r+1)*q if r else q*q
    if r:
        assert r > 1 and reproduces(q, size, r)
        assert not reproduces(q, size-2, r)
    t = sqrt(log(4*size)/n)/2
    roots = [cexp(-1j*tau*k/size) for k in range(size)]

    def potential(zs):
        # The pair exp(tx) + exp(-tx) groups the two signs of a probe.
        return 2*fsum(cosh(t*z.real) + cosh(t*z.imag) for z in zs)

    # Translation wraps digits within a parent. Factor the parent phase out.
    masks = []
    for s in range(m):
        coeff = [int((d-s) % m in digits)/len(digits) - 1/m for d in range(m)]
        masks.append([sum(c*roots[j*d % size] for d, c in enumerate(coeff))
                      for j in range(size)])
    assert all(abs(sum(row)) < TOL for row in zip(*masks))
    assert max(abs(z) for mask in masks for z in mask) <= 2 + TOL

    current = [0j]*size
    cost = 4*size
    shifts = []
    for p in parents:
        phase = [roots[j*p*m % size] for j in range(size)]
        choices = [[a+b*c for a, b, c in zip(current, mask, phase)] for mask in masks]
        costs = [potential(choice) for choice in choices]
        mean = fsum(costs)/m
        assert mean <= cost*exp(4*t*t)*(1+TOL)
        # Break numerical ties by the smallest shift.
        best = min(costs)
        s = next(k for k, c in enumerate(costs) if c <= best*(1+1e-13))
        cost, current = costs[s], choices[s]
        assert cost <= mean*(1+TOL)
        shifts.append(s)

    direct = replay(size, parents, m, digits, shifts)
    assert max(abs(x-y) for x, y in zip(current, direct)) < TOL
    assert peak(direct) <= 4*sqrt(n*log(4*size)) + TOL
    shared = replay(size, parents, m, digits, [0]*n)
    if r:
        dense = replay(q*q, parents, m, digits, shifts)
        assert peak(dense) <= (r+1)/(r-1)*peak(direct) + TOL
        print(f'{r+1}Q selection, Q² replay peak={peak(dense)/n:.6f}')
    print(f'Q={q} N={n} K={size} shifts={shifts} normalized component peak '
          f'local={peak(direct)/n:.6f} shared(0)={peak(shared)/n:.6f}')
    if m == 4 and digits == (0, 2):
        assert abs(shared[size//2] - n) < TOL
        assert peak(direct) < peak(shared)


def shared_shift_counterexample():
    # After nine base-four levels with two children each, xi=Q/2 is a
    # mesh frequency. Parent phases equal 1, digit phases are (-1)^d.
    n, q = 2**9, 4**10
    assert 4*q*q == 2**42
    assert sum((-1)**d for d in range(4)) == 0
    values = [Fraction(sum((-1)**((d+s) % 4) for d in (0, 2)), 2)
              for s in range(4)]
    assert values == [1, -1, 1, -1]
    assert (n//2)*(values[0] + values[1]) == 0  # Local resonance cancellation
    # exp(x) > 1 + x + x²/2 + x³/6 > 2, so log(2) < x.
    x = Fraction(7, 10)
    assert 1 + x + x*x/2 + x**3/6 > 2
    assert all((n*v)**2 > 16*n*42*x for v in values)
    print(f'Q={q} N={n} all shared shifts violate the component bound at xi={q//2}')


if __name__ == '__main__':
    if not __debug__:
        raise SystemExit('Assertions required. Run without -O.')
    experiment(16, (0, 2, 8, 10), 4, (0, 2))
    experiment(16, range(16), 4, (0, 2))
    experiment(9, (0, 1, 3, 4, 7, 8), 7, (0, 1, 3))
    experiment(16, range(16), 4, (0, 2), r=2)
    experiment(9, (0, 1, 3, 4, 7, 8), 7, (0, 1, 3), r=2)
    # For r=31 and Q >= 2^7, the interpolation loss fits inside the
    # original bound: 16² (7 + log₂ Q) <= 15² (2 + 2 log₂ Q).
    assert 16**2 * (7+7) <= 15**2 * (2+2*7) and 16**2 < 2*15**2
    experiment(32, (0, 2, 8, 10, 16, 18, 24, 26), 4, (0, 2), r=31)
    shared_shift_counterexample()
