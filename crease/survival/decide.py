"""Exact three-target test for one cyclic digit mask. Python 3.10+.

A failure contains a finite prefix and a constant tail of digit triples.
A pass can be rechecked by the Lean decision or the independent graph.
All rational values serialize as strings. No floating-point decisions.
"""
from argparse import ArgumentParser
from fractions import Fraction as F
from itertools import product
import json


def triple(base, digits, prefix, tail):
    """Replay a proposed history. The tail must begin after the split."""
    labels = [0, 0, 0]
    for row in prefix:
        if len(row) != 3 or any(type(d) is not int or not 0 <= d < base for d in row):
            raise ValueError("invalid child labels")
        for p in set(labels):
            # An occupied parent gets one shift for all its children.
            possible = None
            for d, owner in zip(row, labels):
                if owner == p:
                    choices = {(d - i) % base for i in digits}
                    possible = choices if possible is None else possible & choices
            if not possible:
                raise ValueError("incompatible shifts at a shared parent")
        labels = [p*base+d for p, d in zip(labels, row)]
    if len(set(labels)) != 3 or len(tail) != 3 or any(d not in (0, base-1) for d in tail):
        raise ValueError("expected three separated paths with extreme tails")
    return tuple((p + F(d, base-1)) / base**len(prefix) for p, d in zip(labels, tail))


def report(m, ds, first, second, tail, passed, strict=False):
    prefix = (first, second)
    points = triple(m, ds, prefix, tail)
    x, y, z = points
    if not x < y < z:
        raise ArithmeticError("unordered certificate")
    signed = x+z-2*y
    if (signed != 0) != passed:
        raise ArithmeticError("certificate disagrees with decision")
    # The best equal-gap fit to this fixed triple balances the three
    # errors with signs (+,-,+) or (-,+,-).
    gap = (z-x)/2
    error = abs(signed)/4
    radius = error/gap
    result = dict(base=m, digits=ds, universal=passed, one_cut=strict,
                  root=first, children=second, repeat=tail, points=points,
                  first_target=x-signed/4, spacing=gap, error=error,
                  witness_ratio=radius)
    if passed:
        result["lean_lower_bound"] = F(1, 4*m-2)
        if radius < result["lean_lower_bound"] or (not strict and radius != result["lean_lower_bound"]):
            raise ArithmeticError("wrong spacing constant")
    return result


def decide(base: int, digits: tuple[int, ...]) -> dict:
    """Classify in O(K³) digit operations, independently of the depth."""
    m = base
    if type(m) is not int or m < 2 or not digits or any(
            type(d) is not int or not 0 <= d < m for d in digits):
        raise ValueError("expected a base >= 2 and a nonempty list of base digits")
    ds = tuple(sorted(set(digits)))
    if len(ds) != len(digits):
        raise ValueError("repeated digit")
    if len(ds) == 1:
        return dict(base=m, digits=ds, universal=True, one_cut=True,
                    singleton=True, lean_lower_bound=F(1,4*m-2))
    g = min((b-a) % m for a in ds for b in ds if a != b)
    last = m-1
    if g == 1:
        return report(m, ds, (0,0,1), (0,last,last), (0,last,last), False)

    # Two labels attached to one parent have span <= (m-g+1)/m.
    # Extremize them at its outermost retained endpoints.
    best = F((g-1)*m + m-g+1, (g-1)*m - (m-g+1))
    rows = ((0,0,g), (g-1,last,0), (0,last,0))
    for a in ds:
        # The smallest digit after cutting can always be moved to zero.
        offsets = [(b-a) % m for b in ds]
        for v, w in product(offsets, repeat=2):
            if not 0 < v < w:
                continue
            defect = w-2*v
            if abs(defect) <= 2:
                bits = next(t for t in product((0,last), repeat=3)
                            if defect*last + t[0]+t[2] == 2*t[1])
                return report(m, ds, (0,v,w), bits, bits, False)
            # Exact extremizer for distinct labels, by hand (see README).
            ratio = F(w, abs(defect)-2)
            if ratio > best:
                best = ratio
                bits = (0,last,0) if defect > 0 else (last,0,last)
                rows = ((0,v,w), bits, bits)
    return report(m, ds, *rows, True, strict=g > 2)


if __name__ == '__main__':
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('base', type=int)
    parser.add_argument('digits', type=int, nargs='+')
    args = parser.parse_args()
    try:
        print(json.dumps(decide(args.base, tuple(args.digits)), default=str, indent=2))
    except ValueError as error:
        parser.error(str(error))
