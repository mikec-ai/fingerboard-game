#!/usr/bin/env python3
"""Independent exact checker for the general-k certificates written by ubk.py.

Claim of a certificate (k, eps, s): every compact set E with hull [0,1] containing no OPEN
(k,eps)-AP has a cut of its largest-gap tree, root excluded, with sum len^s <= 1.

Node types
  S  split a leaf piece [l,r] at its largest gap (u,v):  l<=u<=v<=r,
     v-u >= (2eps/(k-1))(r-l)  [Lemma G],  v-u <= gap of the parent piece.
  K  k points of E (ids in increasing position order).  Not being an open hit means that some
     option (A,B) holds:  d_A*(span_B-2eps) >= d_B*(span_A+2eps)  [Lemma C].
     The node lists children for a set of options; every omitted option must be dominated
     (as a cone in gap coordinates, exact Farkas test) by a listed one.
  H  arbitrary hyperplane split  h<=0 / h>=0.
  L  leaf: cut + tangent lines + LP multipliers, as in verify3.py.
Usage: verifyk.py cert.json [...]
"""
import sys, json
from fractions import Fraction as Fr
from decimal import Decimal, getcontext

getcontext().prec = 60
sys.setrecursionlimit(1000000)


def line_ok(alpha, beta, s):
    if beta <= 0 or not (0 < s < 1):
        return False
    b = Decimal(beta.numerator) / Decimal(beta.denominator)
    sd = Decimal(s.numerator) / Decimal(s.denominator)
    val = (1 - sd) * ((sd / b).ln() * (sd / (1 - sd))).exp()
    a = Decimal(alpha.numerator) / Decimal(alpha.denominator)
    return a >= val + Decimal(10) ** -40


def gap_vector(A, B, k, eps):
    # option region in gap coordinates g_1..g_{k-1} >= 0:  X.g >= 0
    sa = (A[1] - A[0]) + 2 * eps
    sb = (B[1] - B[0]) - 2 * eps
    return [(sb if A[0] < t <= A[1] else 0) - (sa if B[0] < t <= B[1] else 0) for t in range(1, k)]


def cone_subset(X, Y):
    # {g>=0, X.g>=0} subset {g>=0, Y.g>=0}  iff  Y - lam*X >= 0 for some lam >= 0
    lo, hi = Fr(0), None
    for x, y in zip(X, Y):
        if x > 0:
            hi = Fr(y) / x if hi is None else min(hi, Fr(y) / x)
        elif x < 0:
            lo = max(lo, Fr(y) / x)
        elif y < 0:
            return False
    return hi is None or lo <= hi


class Checker:
    def __init__(self, cert):
        self.k = int(cert['k'])
        self.eps = Fr(cert['eps'])
        self.s = Fr(cert['s'])
        assert self.k >= 3 and 0 < self.eps < Fr(1, 2) and 0 < self.s < 1
        self.eta = 2 * self.eps / (self.k - 1)
        k = self.k
        self.pairs = [(i, j) for i in range(k) for j in range(i + 1, k)]
        self.allopts = [(A, B) for A in self.pairs for B in self.pairs if A != B]
        self.gv = {(A, B): gap_vector(A, B, k, self.eps) for (A, B) in self.allopts}
        self.cover_cache = {}
        self.leaves = 0
        self.nodes = 0

    def covers(self, listed):
        key = tuple(sorted(listed))
        if key not in self.cover_cache:
            ok = True
            for o in self.allopts:
                if o in listed:
                    continue
                if not any(cone_subset(self.gv[o], self.gv[p]) for p in listed):
                    ok = False
                    break
            self.cover_cache[key] = ok
        return self.cover_cache[key]

    def check(self, tree):
        assert tree[0] == "S" and tree[1] == 0
        self.walk(tree, [0, 1], [[0, 1, None, None, None]], [], 2)

    def walk(self, t, order, nodes, cons, n):
        k = self.k
        while True:
            self.nodes += 1
            kind = t[0]
            if kind == "S":
                nd = t[1]
                l, r, c1, c2, pgap = nodes[nd]
                assert c1 is None
                u, v = n, n + 1
                n += 2
                eta = self.eta
                new = [{l: Fr(1), u: Fr(-1)}, {u: Fr(1), v: Fr(-1)}, {v: Fr(1), r: Fr(-1)},
                       {u: Fr(1), v: Fr(-1), r: eta, l: -eta}]
                if pgap is not None:
                    pu, pv = pgap
                    c = {}
                    for i, w in ((v, 1), (u, -1), (pv, -1), (pu, 1)):
                        c[i] = c.get(i, Fr(0)) + w
                    new.append({i: w for i, w in c.items() if w != 0})
                cons = cons + new
                pos = order.index(l)
                assert order[pos + 1] == r
                order = order[:pos + 1] + [u, v] + order[pos + 1:]
                nodes = [list(x) for x in nodes]
                a = len(nodes)
                nodes.append([l, u, None, None, (u, v)])
                nodes.append([v, r, None, None, (u, v)])
                nodes[nd][2] = a
                nodes[nd][3] = a + 1
                t = t[2]
                continue
            if kind == "K":
                tup = t[1]
                assert len(tup) == k
                pos = [order.index(i) for i in tup]
                assert all(pos[i] < pos[i + 1] for i in range(k - 1))
                listed = []
                for A, B, child in t[2]:
                    A, B = tuple(A), tuple(B)
                    assert (A, B) in self.gv
                    listed.append((A, B))
                assert self.covers(listed), "options not exhaustive"
                for A, B, child in t[2]:
                    A, B = tuple(A), tuple(B)
                    sa = (A[1] - A[0]) + 2 * self.eps
                    sb = (B[1] - B[0]) - 2 * self.eps
                    c = {}
                    for p, w in ((B[1], sa), (B[0], -sa), (A[1], -sb), (A[0], sb)):
                        c[tup[p]] = c.get(tup[p], Fr(0)) + w
                    self.walk(child, order, nodes, cons + [c], n)
                return
            if kind == "H":
                coef = {int(a): Fr(b) for a, b in t[1].items()}
                assert all(0 <= a < n for a in coef)
                self.walk(t[2], order, nodes, cons + [coef], n)
                self.walk(t[3], order, nodes, cons + [{a: -b for a, b in coef.items()}], n)
                return
            if kind == "L":
                cut = t[1]
                cs = set(cut)
                assert len(cs) == len(cut) and 0 not in cs

                def below_any(nd):
                    c1, c2 = nodes[nd][2], nodes[nd][3]
                    if c1 is None:
                        return False
                    return c1 in cs or c2 in cs or below_any(c1) or below_any(c2)

                def covered(nd):
                    if nd in cs:
                        return not below_any(nd)
                    c1, c2 = nodes[nd][2], nodes[nd][3]
                    return c1 is not None and covered(c1) and covered(c2)
                assert covered(0), "pieces do not form a cut"
                assert len(t[2]) == len(cut)
                c = [Fr(0)] * n
                alpha = Fr(0)
                for nd, (a, b) in zip(cut, t[2]):
                    a, b = Fr(a), Fr(b)
                    assert line_ok(a, b, self.s), "tangent line invalid"
                    c[nodes[nd][1]] += b
                    c[nodes[nd][0]] -= b
                    alpha += a
                for js, w in t[3].items():
                    w = Fr(w)
                    assert w >= 0
                    for i, cf in cons[int(js)].items():
                        c[i] -= w * cf
                bound = alpha + c[1] + sum((x for x in c[2:] if x > 0), Fr(0))
                assert bound <= 1, "leaf bound exceeds 1"
                self.leaves += 1
                return
            raise AssertionError("unknown node " + str(kind))


def main():
    ok = True
    for fn in sys.argv[1:]:
        cert = json.load(open(fn))
        try:
            ch = Checker(cert)
            ch.check(cert['tree'])
            print(f"OK   {fn}: k={cert['k']} eps={cert['eps']} d <= s={float(Fr(cert['s'])):.9f} nodes={ch.nodes} leaves={ch.leaves}")
        except AssertionError as e:
            ok = False
            print(f"FAIL {fn}: {e}")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
