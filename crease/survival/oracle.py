"""Independent address-graph oracle for one fixed cyclic digit mask.

Order three infinite addresses by their real values. If the level labels
are X <= Y <= Z, the error X + Z - 2Y must stay in [-2, 2] for an exact
progression, because the remaining offsets lie in [0,1]. Conversely a
bounded error divided by base**depth tends to zero. Only equal prefixes
must agree on a shift. Thus the signed error and two equality flags give
at most 1 + 2 + 2 + 5 states.

A nonconstant progression eventually has three distinct prefixes. Once
distinct, the outer closed cells are disjoint, so no continuation collapses
to a single point. An infinite path through distinct states exists exactly
when a cycle of such states is reachable. Repeat that cycle as a witness.
"""

from fractions import Fraction
from itertools import combinations, combinations_with_replacement, product
from typing import NamedTuple


class State(NamedTuple):
    error: int
    xy: bool
    yz: bool


Triple = tuple[int, int, int]
Word = tuple[Triple, ...]


def _check(base: int, digits: tuple[int, ...]) -> None:
    if type(base) is not int or base < 2:
        raise ValueError('base must be an integer at least two')
    if (not digits or any(type(d) is not int or d < 0 or d >= base for d in digits)
            or len(set(digits)) != len(digits)):
        raise ValueError('digits must be a nonempty set of distinct base digits')


def witness(base: int, digits: tuple[int, ...]) -> tuple[Word, Word] | None:
    """Return a finite prefix and a nonempty repeating block of digit triples."""
    _check(base, digits)

    def choices(s):
        # Within a shared prefix, choose digits from one common rotation.
        # A point alone in a prefix can select any digit by rotating the mask.
        if not s.xy and not s.yz:
            yield from product(range(base), repeat=3)
            return
        for shift in range(base):
            row = sorted((d + shift) % base for d in digits)
            if s.xy and s.yz:
                yield from combinations_with_replacement(row, 3)
            else:
                for u, v in combinations_with_replacement(row, 2):
                    for t in range(base):
                        yield (u, v, t) if s.xy else (t, u, v)

    # Depth-first search. A cycle that still identifies two prefixes
    # would only witness a constant progression if repeated forever.
    active = {}
    done = set()

    def visit(s, path):
        if s in active:
            if not s.xy and not s.yz:
                return path[:active[s]], path[active[s]:]
            return None
        if s in done:
            return None
        active[s] = len(path)
        targets = set()
        for u, v, w in choices(s):
            error = base * s.error + u + w - 2*v
            if abs(error) > 2:
                continue
            child = State(error, s.xy and u == v, s.yz and v == w)
            if child in targets:
                continue
            targets.add(child)
            answer = visit(child, path + ((u, v, w),))
            if answer:
                return answer
        del active[s]
        done.add(s)
        return None

    return visit(State(0, True, True), ())


def unsafe(base: int, digits: tuple[int, ...]) -> bool:
    """Can some assignment of local shifts retain a nonconstant exact 3-AP?"""
    return witness(base, digits) is not None


def replay(
    base: int, digits: tuple[int, ...], prefix: Word, cycle: Word,
) -> tuple[Fraction, Fraction, Fraction]:
    """Validate an oracle witness by direct parent labels and rational points."""
    _check(base, digits)
    if not cycle:
        raise ValueError('empty cycle')
    for row in (*prefix, *cycle):
        if len(row) != 3 or any(type(d) is not int or not 0 <= d < base for d in row):
            raise ValueError('expected three base digits per row')
    labels = (0, 0, 0)
    for row in prefix:
        for parent in set(labels):
            wanted = {d for p, d in zip(labels, row) if p == parent}
            if not any(wanted <= {(d + s) % base for d in digits} for s in range(base)):
                raise ValueError('no common shift at a shared prefix')
        labels = tuple(base*p + d for p, d in zip(labels, row))
    if len(set(labels)) != 3:
        raise ValueError('cycle starts before separation')
    tail = (0, 0, 0)
    for row in cycle:
        tail = tuple(base*p + d for p, d in zip(tail, row))
    m = base**len(cycle) - 1
    x, y, z = (Fraction(p*m + t, base**len(prefix)*m) for p, t in zip(labels, tail))
    if not (x < y < z and x + z == 2*y):
        raise ValueError('limits fail the progression test')
    return x, y, z


def _controls() -> None:
    # A coarse hit at (0, 1/4, 1/2) on this mask dies at the next split.
    assert not unsafe(4, (0, 2))
    # Testing the unrotated mask alone misses an obstruction at base 14.
    assert replay(14, (0, 2, 7), ((0, 5, 12),), ((0, 13, 0),)) == (
        0, Fraction(3, 7), Fraction(6, 7))
    assert not unsafe(15, (0, 2, 7))
    # Splitting two addresses in a common parent requires consistent shifts.
    assert replay(3, (0, 1), ((0, 0, 1), (0, 1, 0)), ((0, 1, 0),)) == (
        0, Fraction(1, 6), Fraction(1, 3))
    for bad in [
        (4, (0, 2), ((0, 1, 2),), ((0, 0, 0),)),  # no shared shift
        (3, (0, 1, 2), ((0, 0, 0),), ((0, 0, 0),)),  # constant
        (3, (0, 1, 2), ((0, 1, 2),), ((0, 0, 1),)),  # wrong tail
        (3, (0, 1, 2), ((0, True, 2),), ((0, 0, 0),)),  # malformed
        (3, (0, 1, 2), ((0, 1, 2),), ()),  # no tail
    ]:
        try:
            replay(*bad)
        except ValueError:
            continue
        raise AssertionError(f'accepted invalid witness {bad}')


if __name__ == '__main__':
    from argparse import ArgumentParser

    parser = ArgumentParser(description='Check all nonempty masks up to a given base.')
    parser.add_argument('--through', type=int, default=10, metavar='M')
    args = parser.parse_args()
    if args.through < 2 or not __debug__:
        parser.error('use a base of at least two and run without -O')
    _controls()
    for m in range(2, args.through + 1):
        found = 0
        for k in range(1, m + 1):
            for mask in combinations(range(m), k):
                w = witness(m, mask)
                if w:
                    replay(m, mask, *w)
                    found += 1
        print(f'base {m}: {2**m - 1 - found} safe, {found} witnesses replayed')
