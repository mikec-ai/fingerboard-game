"""Exact minimax challenge for guarded digits, Python 3.10+, standard library."""
from fractions import Fraction as Q
from itertools import product
from math import ceil


def critical(pattern, row, width=0):
    """Least normalized closed error for hits in [x_i, x_i+width].

    At inverse scale u=1/lambda, optimal translation centers the extremes
    of x_i*u - p_i. The remaining range minus width*u, clipped at zero and
    halved, is the cost. Its minimum occurs at u=0 or a crossing. We only
    use width>0 for rows spanning more than width, so the tail grows.
    """
    assert not width or max(row) - min(row) > width
    # Evaluate at rational crossings via integer products.
    best = Q(max(pattern) - min(pattern), 2)
    for i, (x, p) in enumerate(zip(row, pattern)):
        for y, q in zip(row[:i], pattern[:i]):
            if x <= y:
                continue
            a, b = p - q, x - y
            z = [t*a - s*b for t, s in zip(row, pattern)]
            v = max(z) - min(z) - width*a
            if v < 2*b*best:
                best = max(Q(0), Q(v, 2*b))
    return best


def score(pattern, points, width=0):
    # Enumerate ALL assignments, including repeats and reversals.
    return min((critical(pattern, row, width), row)
               for row in product(points, repeat=len(pattern))
               if max(row) != min(row))


def rotate(pattern, digits, base):
    # Actually rotate through all shifts. Cache only exact translations.
    seen = {}
    for j in range(base):
        current = sorted((x+j) % base for x in digits)
        key = tuple(x-current[0] for x in current)
        if key not in seen:
            seen[key] = (score(pattern, key, 1), j)
    return min(seen.values()), len(seen)


def test(pattern, eps, reps, right, n):
    # Units of delta=1/n. Offset all the points by +1/6 grid unit so
    # floor genuinely moves each representative. Offsets cancel in score.
    rho = min(Q(max(pattern[i-1]-pattern[0], pattern[-1]-pattern[i]), 2)
              for i in range(1, len(pattern)))
    g = rho - eps
    assert g > 0
    T = pattern[-1]-pattern[0] + 2*eps + g
    K, A = ceil(3+T/eps), ceil(4+4*T/g)
    assert min(reps) >= 1 and max(reps)+right < n
    assert all(b-a >= right*(K-1) for a,b in zip(reps,reps[1:]))
    points = [x+d for x in reps for d in (-1,0,right)]
    old, row = score(pattern, points)
    print(f'{pattern} eps={eps} original minimum={old} at {row}')
    assert old >= eps
    digits = [4*x for x in reps]
    base = 4*n*A
    ((value, assignment), shift), classes = rotate(pattern, digits, base)
    e = eps+g/(8*n)
    print(f'  {base} shifts, {classes} classes, minimum={value} > {e}, '
          f'shift={shift}, translated row={assignment}')
    assert value > e
    return old, digits, base, value


def main():
    p, e = (0,1,2), Q(1,6)
    old, digits, base, value = test(p, e, [1,40,127], 2, 165)
    assert (old, digits, base, value) == (e, [4, 160, 508], 23760, Q(95,504))
    # Drop padding, retaining the original two-sided guards.
    ((bad, row), shift), _ = rotate(p, digits, 4*165)
    assert (bad, row, shift) == (0, (0,156,312), 152)
    print(f'No padding: exact AP at shift {shift}, translated row={row}')
    # Use only one-sided witnesses, keeping padding and separated centers.
    # Representatives 0,42,126 from the same extremal fixture.
    bad, row = score(p, (0,168,504), 1)
    assert bad == Q(83,504) < e
    print(f'One-sided: minimum={bad} < {e} at row={row}')
    old, _, base, value = test((0,1,4), Q(1,4), [1,40,89], 1, 100)
    assert (old, base, value) == (Q(15,44), 32000, Q(67,176))
    old, _, base, value = test((0,1,3,5,7), Q(3,4), [1,40,138], 1, 150)
    assert (old, base, value) == (Q(47,49), 32400, Q(195,196))


if __name__ == "__main__":
    main()
