#!/usr/bin/env python3
"""Certified lower bounds for d(k,eps) from interval IFS (general k>=3).

A configuration is a list of disjoint closed intervals I_1<...<I_m in [0,1] with rational
endpoints.  It is ADMISSIBLE if for every nondecreasing choice of k intervals, not all equal,
there is one option (A,B) (index pairs, A!=B) such that
        d_A*(span_B-2eps) - d_B*(span_A+2eps) >= 0
for ALL points b_0<=...<=b_{k-1} with b_i in its interval.  (Linear in b: checked at the
vertices of the ordered box.)  Then no k points of the self-similar set E=U f_i(E),
f_i:[0,1]->I_i affine increasing, form an open (k,eps)-AP (Lemma C and Lemma L of NOTES.md),
and dim_H E = s where sum |I_i|^s = 1 (open set condition).  Hence d(k,eps) >= s.

check(k,eps,pieces) is exact (fractions); the Moran exponent is evaluated with 50-digit
decimals and rounded down.
"""
import sys, json, itertools, math
from fractions import Fraction as Fr
from decimal import Decimal, getcontext

getcontext().prec = 50


def options(k, eps):
    pairs = [(i, j) for i in range(k) for j in range(i + 1, k)]
    out = []
    for A in pairs:
        for B in pairs:
            if A == B:
                continue
            sa = (A[1] - A[0]) + 2 * eps
            sb = (B[1] - B[0]) - 2 * eps
            coef = [0] * k       # value = d_A*sb - d_B*sa  (need >= 0)
            coef[A[1]] += sb
            coef[A[0]] -= sb
            coef[B[1]] -= sa
            coef[B[0]] += sa
            out.append(coef)
    return out


def box_vertices(labels, pieces):
    """vertices of {b_i in I_{labels[i]}, b nondecreasing}; labels nondecreasing."""
    groups = []
    i = 0
    k = len(labels)
    while i < k:
        j = i
        while j < k and labels[j] == labels[i]:
            j += 1
        l, r = pieces[labels[i]]
        g = j - i
        groups.append([[l] * t + [r] * (g - t) for t in range(g + 1)])
        i = j
    for combo in itertools.product(*groups):
        yield [x for part in combo for x in part]


def tuple_ok(labels, pieces, opts):
    verts = list(box_vertices(labels, pieces))
    for coef in opts:
        if all(sum(c * x for c, x in zip(coef, v)) >= 0 for v in verts):
            return True
    return False


def check(k, eps, pieces):
    eps = Fr(eps)
    pieces = [(Fr(a), Fr(b)) for a, b in pieces]
    assert all(0 <= a < b <= 1 for a, b in pieces)
    assert all(pieces[i][1] < pieces[i + 1][0] for i in range(len(pieces) - 1))
    opts = options(k, eps)
    m = len(pieces)
    for labels in itertools.combinations_with_replacement(range(m), k):
        if labels[0] == labels[-1]:
            continue
        if not tuple_ok(labels, pieces, opts):
            return False, labels
    return True, None


def moran_lower(pieces, digits=12):
    """largest s (rounded down to `digits` decimals) with sum len^s >= 1, by bisection in Decimal."""
    L = [Decimal(Fr(b).numerator - 0) / Decimal(Fr(b).denominator) - Decimal(Fr(a).numerator) / Decimal(Fr(a).denominator) for a, b in pieces]

    def f(s):
        return sum((x.ln() * s).exp() for x in L)
    lo, hi = Decimal(0), Decimal(1)
    for _ in range(80):
        mid = (lo + hi) / 2
        if f(mid) >= 1:
            lo = mid
        else:
            hi = mid
    q = Decimal(10) ** -digits
    s = (lo / q).to_integral_value(rounding='ROUND_FLOOR') * q
    assert f(s) >= 1
    return s


def two_piece(k, eps, J=None):
    """two-piece configuration of Theorem K with parameter J in {2..k-1} (default: balanced):
    left piece (J-1-2eps)/(k-2eps), right piece (k-J-2eps)/(k-2eps), gap (1+2eps)/(k-2eps)."""
    eps = Fr(eps)
    if J is None:
        J = (k - 1 + 1) // 2 + 1
    x = (J - 1 - 2 * eps) / (k - 2 * eps)
    z = (k - J - 2 * eps) / (k - 2 * eps)
    return [(Fr(0), x), (1 - z, Fr(1))]


conj_pieces = two_piece


def main():
    ok = True
    for fn in sys.argv[1:]:
        cert = json.load(open(fn))
        k = cert['k']
        res, bad = check(k, cert['eps'], cert['pieces'])
        if res:
            s = moran_lower(cert['pieces'])
            claimed = Decimal(cert.get('s', '0'))
            good = s >= claimed
            ok = ok and good
            print(f"{'OK  ' if good else 'FAIL'} {fn}: k={k} eps={cert['eps']} pieces={len(cert['pieces'])} admissible; d >= {s} (claimed {claimed})")
        else:
            ok = False
            print(f"FAIL {fn}: tuple of pieces {bad} not certainly avoiding")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
