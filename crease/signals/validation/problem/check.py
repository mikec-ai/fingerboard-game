"""Exact finite controls for StudyFSY.tex. Python 3.10+, no dependencies."""
from fractions import Fraction as Q
from itertools import product
from math import ceil


def feasible(pattern, intervals, e, closed=False):
    """Eliminate translation and intersect all bounds on the positive scale.

    A hit in [l_i, r_i] asks that a lie between l_i-lambda*(p_i+e)
    and r_i-lambda*(p_i-e). Every lower bound must precede every upper.
    """
    low, high = Q(0), None
    for i, (left, _) in enumerate(intervals):
        for j, (_, right) in enumerate(intervals):
            c = pattern[i] - pattern[j] + 2*e
            z = left - right
            if c == 0:
                if z > 0 or (z == 0 and not closed):
                    return False
            elif c > 0:
                low = max(low, z/c)
            else:
                high = z/c if high is None else min(high, z/c)
            if high is not None and (high < low or (high == low and not closed) or high <= 0):
                return False
    return True


def witness(pattern, points, e, closed=False):
    # Nearest points may be chosen nondecreasing for increasing targets.
    from itertools import combinations_with_replacement
    for z in combinations_with_replacement(sorted(points), len(pattern)):
        if feasible(pattern, [(v, v) for v in z], e, closed):
            return z
    return None


def check_cuts(pattern, digits, M, e):
    # Shifts within one wrap class change all positions by a common translation.
    # A new class begins precisely as some digit crosses M.
    starts = sorted({0, *(M - b for b in digits if b)})
    checked = shifts = 0
    for j, stop in zip(starts, starts[1:]+[M]):
        row = [(b+j) % M for b in digits]
        assert [(b+stop-1) % M for b in digits] == [v+stop-1-j for v in row]
        for assignment in product(row, repeat=len(pattern)):
            if len(set(assignment)) == 1:
                continue
            checked += 1
            if feasible(pattern, [(v, v+1) for v in assignment], e):
                raise ValueError((j, assignment))
        shifts += stop-j
    assert shifts == M
    return checked


def check_mask(k, reps, e, H=2, n=2048):
    pattern = tuple(range(k))
    D, rho = k-1, Q((k+1)//2 - 1, 2)
    g, delta = rho-e, Q(1, n)
    T = D + 2*e + g
    K, A = ceil(3+T/e), ceil(4+4*T/g)
    # Coordinates below are in grid units, so the largest witness displacement is H.
    assert all(b-a >= (K-1)*H for a, b in zip(reps, reps[1:]))
    E = [a+j for a in reps for j in (-1, 0, H)]
    assert min(E) >= 0 and max(E) <= n and g > 0
    assert witness(pattern, E, e) is None
    R = 4*n
    M, digits = A*R, [4*b for b in reps]
    count = check_cuts(pattern, digits, M, e+g*delta/8)
    print(f'k={k} e={e} reps={reps} shifts={M} classes*assignments={count}')


def check_threshold():
    # Odd lengths: directly test all windows at the proposed a, lambda.
    trials = 0
    for m in range(1, 16):
        for denominator in (9, 16, 128):
            g, gap = Q(1, denominator), Q(2, 2*m + 1)
            e, a = Q(m, 2)-g, (-Q(m, 2)+2*g)*gap
            for num in range(1, 33):
                y = 3*g + (Q(1, 2)-3*g)*num/32
                hits = [0]*m + [y] + [1]*m
                assert all(abs(a+i*gap-hit) < e*gap for i, hit in enumerate(hits))
                trials += 1
    # Even lengths: use exact elimination on all assignments to four
    # geometric child intervals. The proof permits any L giving this width.
    cases = 0
    for k in (4, 6):
        rho = Q(k//2-1, 2)
        D, g, q, L = k-1, Q(1, 1024), 128, 4
        b = g * Q(1, q**L) / (4*(D+2*rho))
        children = [Q(1, q**j) for j in range(1, L+1)]
        for row in product(children, repeat=k):
            if len(set(row)) == 1:
                continue
            assert not feasible(tuple(range(k)), [(x, x+b) for x in row], rho-g)
            cases += 1
    print(f'Threshold checks: {trials} odd configurations, {cases} even assignments.')


def main():
    p, e = (0, 1, 2), Q(1, 6)
    assert witness(p, (0, 1, 3), e) is None
    assert witness(p, (0, 1, 3), e, closed=True) == (0, 1, 3)
    assert witness(p, (0, Q(101, 100), 3), e) is not None
    # An unpadded digit set appears safe until it wraps.
    # 0, 10, 40 has no near AP at this tolerance. After rotation
    # by 20 modulo 50, the digits 20, 30, 10 form an exact AP.
    assert witness(p, (0, 10, 40), Q(1, 16)) is None
    try:
        check_cuts(p, (0, 10, 40), 50, Q(1, 16))
    except ValueError as err:
        assert err.args[0][0] == 10
    else:
        raise AssertionError("missing wrap obstruction")
    # At the cutoff, two points can each witness two adjacent windows
    # only in the closed convention. Repeated assignments must be allowed.
    assert witness(tuple(range(4)), (0, 2), Q(1, 2)) is None
    assert witness(tuple(range(4)), (0, 2), Q(1, 2), True) == (0, 0, 2, 2)
    assert witness(tuple(range(4)), (0, 2), Q(3, 5)) == (0, 0, 2, 2)
    for k in range(3, 7):
        check_mask(k, [2, 258, 1026], Q(1, 16))
    # The seemingly harmless H=2 fixture would violate the premise.
    assert witness(tuple(range(5)), (1, 2, 4), Q(3, 5)) == (1, 1, 2, 4, 4)
    check_mask(5, [2, 1026], Q(3, 5), H=3)
    check_threshold()
    print('Strict endpoint, displaced point, wrap and repeated-hit controls passed.')


if __name__ == "__main__":
    main()
