"""Exact fixed-tolerance digit search, Python 3.10+.

Run python3 -B crease/tradeoff/search.py --through 64 --table
or  python3 -B crease/tradeoff/search.py --epsilon 1/14 --through 256

Each retained parent can independently rotate the whole fixed mask.
A threshold is inclusive, so no three open windows of the stated
relative radius can all meet the set. All comparisons use integers
or rational bounds. Logarithms from math only format the output.
"""
from argparse import ArgumentParser
from fractions import Fraction
from functools import cache
from itertools import combinations
from math import log
from typing import NamedTuple


class Optimum(NamedTuple):
    digits: tuple[int, ...]
    nodes: int


def _interval(base, lo, hi):
    """Inclusive bit interval intersected with [0,base)."""
    lo, hi = max(lo, 0), min(hi + 1, base)
    return (1 << hi) - (1 << lo) if lo < hi else 0


def _conflicts(base, p, q):
    """For each 0 < h < t < M, bit t records whether {0,h,t} fails.

    Each of the three cyclic gap pairs (a,b) must satisfy
    q*(|a-b|-2) >= 2p*(a+b). For a fixed h the bad t form the
    union of three intervals. Strict inequalities keep equality safe.
    """
    low, high = q-2*p, q+2*p
    masks = []
    for h in range(base):
        # Gap h against either t-h or M-t.
        lo = (low*h-2*q)//high + 1
        hi = (high*h+2*q-1)//low
        # The other two gaps sum to M-h.
        a = (low*(base-h)-2*q)//(2*q)+1
        b = (high*(base-h)+2*q-1)//(2*q)
        masks.append(_interval(base, h+lo, h+hi)
                     | _interval(base, base-hi, base-lo)
                     | _interval(base, h+a, h+b))
    return masks


def maximum(base: int, epsilon: Fraction) -> Optimum:
    """Maximize retained digits and choose the lexicographically first tie."""
    if type(base) is not int or base < 2:
        raise ValueError('integer base >= 2 required')
    if not isinstance(epsilon, Fraction) or not 0 < epsilon <= Fraction(1, 2):
        raise ValueError('require a Fraction in (0, 1/2]')
    p, q = epsilon.numerator, epsilon.denominator
    # For minimum cyclic distance g the repeated-cell condition is
    # ((q-2p)*M + q+2p)*(g-1) >= (q+2p)*M.
    minimum = 2 + ((q+2*p)*base-1)//((q-2*p)*base+q+2*p)
    if 2*minimum > base:
        return Optimum((0,), 1)

    conflicts = _conflicts(base, p, q)
    allowed = [[~(conflicts[j-i] << i) for i in range(j)] for j in range(base)]
    best = (0,)
    nodes = 0

    def visit(taken, candidates):
        nonlocal best, nodes
        nodes += 1
        if len(taken) > len(best):
            best = taken
        while len(taken) + candidates.bit_count() > len(best):
            # Interval scheduling bound. Ignore triple conflicts and
            # greedily place the needed points at least g apart. No later
            # placement can free more space to their right.
            need = len(best) - len(taken)
            available = candidates
            for _ in range(need):
                first = available & -available
                available &= -(first << g)
                if not available:
                    return

            bit = candidates & -candidates
            candidates ^= bit
            j = bit.bit_length()-1
            future = candidates & -(bit << g)
            compatible = allowed[j]
            for i in taken:
                future &= compatible[i]
            if len(taken) == 2:
                # Reflect about the fixed pair 0,g. The gap immediately
                # after g can be chosen no larger than the one before 0.
                future &= (1 << (base-(j-g)+1))-1
            if future.bit_count() >= need:
                visit(taken+(j,), future)

    # Anchor at a closest pair. Its distance is tried in increasing
    # order, as a lexicographically minimal rotation starts this way.
    for g in range(minimum, base//2+1):
        if (len(best)+1)*g > base:
            break
        visit((0, g), _interval(base, 2*g, base-g) & ~conflicts[g])
    return Optimum(best, nodes)


def copies(depth=6):
    """Explicit epsilon 1/14 construction. depth=6 gives 64 digits in 4073."""
    if type(depth) is not int or depth < 1:
        raise ValueError('positive integer depth required')

    def clearance(d):
        return (4*d + 9)//3  # ceil((4d+7)/3)

    digits = (0,)
    for _ in range(depth):
        span = digits[-1]
        shift = span + clearance(span)
        digits += tuple(shift + i for i in digits)
    span = digits[-1]
    # In a three-digit triple each internal gap is at most span-3.
    # A wrap gap >= clearance(span-3) suffices, saving four columns.
    return span + clearance(span-3), digits


def margin(base, digits):
    """Direct cubic replay. Cap the vacuous singleton guarantee at 1/2."""
    if type(base) is not int or base < 2 or not digits or any(
            type(d) is not int or not 0 <= d < base for d in digits):
        raise ValueError('invalid digit mask')
    ordered = sorted(digits)
    if len(set(ordered)) != len(ordered):
        raise ValueError('invalid digit mask')
    if len(ordered) == 1:
        return Fraction(1, 2)
    g = min(b-a for a, b in zip(ordered, ordered[1:]+[ordered[0]+base]))
    if g <= 1:
        return Fraction(0)
    sep, width = base*(g-1), base-g+1
    n, d = sep-width, 2*(sep+width)
    for a, b, c in combinations(ordered, 3):
        for x, y, z in ((a, b, c), (b, c, a+base), (c, a+base, b+base)):
            num = abs(x+z-2*y)-2
            den = 2*(z-x)
            if num <= 0:
                return Fraction(0)
            if num*d < n*den:
                n, d = num, den
    return Fraction(n, d)


@cache
def _series(t):
    # For 0 <= t <= 1/3, log((1+t)/(1-t)) is the sum of these odd
    # powers. Bound the positive tail by a geometric series.
    terms = 16
    lower = sum(2*t**i/i for i in range(1, 2*terms, 2))
    upper = lower + 2*t**(2*terms+1)/((2*terms+1)*(1-t*t))
    return lower, upper


@cache
def _log_bounds(n):
    b = n.bit_length()-1
    low, high = _series(Fraction(n-(1 << b), n+(1 << b)))
    a, c = _series(Fraction(1, 3))
    return low+b*a, high+b*c


@cache
def _dimension(base, k):
    lo, hi = _log_bounds(k)
    a, b = _log_bounds(base)
    return lo/b, hi/a


def compare(left, right):
    """Compare log K / log M on (M, digits) tuples. Refuse uncertified ties."""
    m, mask = left
    n, other = right
    k, h = len(mask), len(other)
    if (m, k) == (n, h):
        return 0
    lo, hi = _dimension(m, k)
    a, b = _dimension(n, h)
    if lo > b:
        return 1
    if hi < a:
        return -1
    # Prove rational ties, including zero and the different powers of four.
    s = ((lo+hi)/2).limit_denominator(m.bit_length())
    if all(count**s.denominator == base**s.numerator
           for count, base in ((k, m), (h, n))):
        return 0
    # Also allow two constructions that are common integer powers.
    if any(m**i == n**j and k**i == h**j
           for i in range(1, n.bit_length()) for j in range(1, m.bit_length())):
        return 0
    raise ArithmeticError(f'overlapping dimension bounds for {(m,k)} and {(n,h)}')


def best(through, epsilon):
    """Best dimension across 2..through. Ties choose the smallest base."""
    if type(through) is not int or through < 2:
        raise ValueError('through must be at least two')
    champion = (2, (0,))
    for base in range(2, through+1):
        row = base, maximum(base, epsilon).digits
        if compare(row, champion) > 0:
            champion = row
    return champion


def _events(through):
    """Every positive nonsingleton threshold is one of these fractions."""
    events = {Fraction(1, 2)}
    for m in range(4, through+1):
        for g in range(2, m//2+1):
            sep, width = (g-1)*m, m-g+1
            events.add(Fraction(sep-width, 2*(sep+width)))
    for total in range(7, through-1):
        # Consecutive gaps a and total-a, each at least two. By
        # reflection let a be smaller and require total-2a >= 3.
        for a in range(2, (total-3)//2+1):
            events.add(Fraction(total-2*a-2, 2*total))
    return sorted(events)


def frontier(through=64):
    """All best dimensions for 0 < epsilon <= 1/2, upper endpoints included.

    A winner remains optimal through its own exact tolerance. Then use
    the next possible threshold. A new winner of the same dimension
    replaces the previous row since it covers the whole previous range.
    """
    rows = []
    covered = 0
    for epsilon in _events(through):
        if epsilon <= covered:
            continue
        winner = best(through, epsilon)
        covered = margin(*winner)
        assert covered >= epsilon
        if rows and compare(rows[-1][1:], winner) == 0:
            rows.pop()
        rows.append((covered, *winner))
    return rows


TARGETS = tuple(Fraction(1, n) for n in (226, 30, 14, 10, 6))


def controls(through=12):
    """Enumerate all nonempty masks, with no symmetry or conflict pruning."""
    checked = probes = 0
    for base in range(2, through+1):
        thresholds = set(TARGETS) | set(_events(base))
        masks = []
        for k in range(base, 0, -1):
            for mask in combinations(range(base), k):
                rating = margin(base, mask)
                checked += 1
                if rating:
                    assert rating in thresholds
                    masks.append((rating, mask))
        for epsilon in sorted(thresholds):
            want = next(mask for r, mask in masks if r >= epsilon)
            got = maximum(base, epsilon).digits
            assert got == want, (base, epsilon, got, want)
            probes += 1

    # A positive margin on the linear row can still fail across its seam.
    assert margin(16, (0, 3, 10)) == 0
    assert compare((4, (0, 2)), (16, (0, 1, 2, 3))) == 0
    for depth in range(1, 8):
        base, digits = copies(depth)
        assert len(digits) == 2**depth
        assert margin(base, digits) >= Fraction(1, 14)
        assert (len(digits)**2 > base) == (depth >= 6)
    return checked, probes


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--through', type=int, default=64)
    parser.add_argument('--epsilon', type=Fraction, help='one tolerance, e.g. 1/14')
    parser.add_argument('--table', action='store_true',
                        help='show each base for one tolerance or the full frontier')
    parser.add_argument('--audit', action='store_true',
                        help='compare against all masks through base 12')
    args = parser.parse_args()
    if args.through < 2 or not __debug__:
        parser.error('require --through >= 2 and assertions enabled')
    if args.audit:
        checked, probes = controls()
        print(f'All {checked:,} masks through base 12 checked at {probes} base/tolerance pairs')

    def display(epsilon, base, digits):
        assert margin(base, digits) >= epsilon
        print(epsilon, base, len(digits), f'{log(len(digits), base):.12f}', digits)

    print('epsilon M K dimension digits')
    if args.epsilon is not None:
        if not 0 < args.epsilon <= Fraction(1, 2):
            parser.error('require 0 < --epsilon <= 1/2')
        champion = (2, (0,))
        nodes = 0
        for base in range(2, args.through+1):
            digits, count = maximum(base, args.epsilon)
            nodes += count
            assert margin(base, digits) >= args.epsilon
            if args.table:
                display(args.epsilon, base, digits)
            if compare((base, digits), champion) > 0:
                champion = base, digits
        print(f'Best through base {args.through} after {nodes:,} search nodes')
        display(args.epsilon, *champion)
        return

    rows = frontier(args.through)
    print(f'{len(rows)} dimension steps through base {args.through}, upper endpoints included')
    if args.table:
        for row in rows:
            display(*row)
    print('Fixed tolerances')
    for epsilon in TARGETS:
        winner = best(args.through, epsilon)
        hit = next(row for row in rows if row[0] >= epsilon)
        assert compare(winner, hit[1:]) == 0
        display(epsilon, *winner)
    base, digits = copies()
    print(f'Separated copies at 1/14 outside the census, M={base}, K={len(digits)}, '
          f'margin={margin(base, digits)}, K²−M={len(digits)**2-base}')


if __name__ == '__main__':
    main()
