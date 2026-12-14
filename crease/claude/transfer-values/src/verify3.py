#!/usr/bin/env python3
"""Independent exact checker for the k=3 endpoint-LP certificates written by ub3.py.

A certificate claims:  for every compact rho-avoider E with hull [0,1]
(mode 'case2': additionally with  v-u <= rho*u  at the root split),
some canonical cut other than the root has  sum len^s <= 1.

Checked here, in exact rational arithmetic (fractions) except for one
60-digit decimal evaluation per tangent line:
  S  canonical midpoint split of a leaf piece (adds the four valid inequalities)
  T  exhaustive case split on a triple i<j<k of points of E:
       A: pj-pi <= rho(pk-pj)     B: pk-pj <= rho(pj-pi)
  H  exhaustive case split on an arbitrary hyperplane  h<=0 / h>=0
  R  the case2 root restriction (allowed once, directly below the first S)
  L  leaf: pieces form a cut (maximal antichain, root excluded); each piece
     has a line alpha+beta*l >= l^s for all l>=0; weak LP duality with
     multipliers y>=0 gives  sum(alpha+beta*len) <= 1  on the polytope.
Usage: verify3.py cert.json [...]
"""
import sys, json
from fractions import Fraction as Fr
from decimal import Decimal, getcontext, ROUND_CEILING

getcontext().prec = 60
sys.setrecursionlimit(1000000)


def line_ok(alpha, beta, s):
    # need alpha >= sup_{l>=0}(l^s - beta l) = (1-s)(s/beta)^(s/(1-s)),  0<s<1, beta>0
    if beta <= 0 or not (0 < s < 1):
        return False
    b = Decimal(beta.numerator) / Decimal(beta.denominator)
    sd = Decimal(s.numerator) / Decimal(s.denominator)
    val = (1 - sd) * ((sd / b).ln() * (sd / (1 - sd))).exp()
    a = Decimal(alpha.numerator) / Decimal(alpha.denominator)
    return a >= val + Decimal(10) ** -40


class Checker:
    def __init__(self, cert):
        self.rho = Fr(cert['rho'])
        self.s = Fr(cert['s'])
        self.mode = cert['mode']
        assert 0 < self.rho < 1 and 0 < self.s < 1
        self.theta = self.rho / (1 + self.rho)
        self.leaves = 0
        self.nodes = 0
        self.usedR = False

    def check(self, tree):
        # state: order (list of point ids), nodes (list of [l,r,c1,c2]), cons (list of dict)
        assert tree[0] == "S" and tree[1] == 0
        self.walk(tree, [0, 1], [[0, 1, None, None]], [], 2, depth=0)
        if self.mode == 'case2':
            assert self.usedR
        return True

    def walk(self, t, order, nodes, cons, n, depth):
        # iterative on S chains, recursive on branches; lists are copied at branches
        while True:
            self.nodes += 1
            kind = t[0]
            if kind == "S":
                nd = t[1]
                l, r, c1, c2 = nodes[nd]
                assert c1 is None and c2 is None, "split of a non-leaf"
                u, v = n, n + 1
                n += 2
                th = self.theta
                cons = cons + [{l: Fr(1), u: Fr(-1)},                 # l <= u
                               {u: Fr(1), l: th - 1, r: -th},         # u-l <= th (r-l)
                               {v: Fr(-1), r: 1 - th, l: th},         # r-v <= th (r-l)
                               {v: Fr(1), r: Fr(-1)}]                 # v <= r
                pos = order.index(l)
                assert order[pos + 1] == r
                order = order[:pos + 1] + [u, v] + order[pos + 1:]
                nodes = [list(x) for x in nodes]
                a = len(nodes)
                nodes.append([l, u, None, None])
                nodes.append([v, r, None, None])
                nodes[nd][2] = a
                nodes[nd][3] = a + 1
                t = t[2]
                depth += 1
                continue
            if kind == "R":
                assert self.mode == 'case2' and depth == 1 and not self.usedR and n == 4
                self.usedR = True
                cons = cons + [{3: Fr(1), 2: -(1 + self.rho)}]       # v-u <= rho*u
                t = t[1]
                depth += 1
                continue
            if kind == "T":
                i, j, k = t[1], t[2], t[3]
                pi, pj, pk = order.index(i), order.index(j), order.index(k)
                assert pi < pj < pk
                rho = self.rho
                A = {j: 1 + rho, i: Fr(-1), k: -rho}
                B = {k: Fr(1), j: -(1 + rho), i: rho}
                self.walk(t[4], order, nodes, cons + [A], n, depth + 1)
                self.walk(t[5], order, nodes, cons + [B], n, depth + 1)
                return
            if kind == "H":
                coef = {int(a): Fr(b) for a, b in t[1].items()}
                assert all(0 <= a < n for a in coef)
                self.walk(t[2], order, nodes, cons + [coef], n, depth + 1)
                self.walk(t[3], order, nodes, cons + [{a: -b for a, b in coef.items()}], n, depth + 1)
                return
            if kind == "L":
                cut = t[1]
                cs = set(cut)
                assert len(cs) == len(cut) and 0 not in cs

                def covered(nd):
                    if nd in cs:
                        # no descendant may also be in the cut
                        return not below_any(nd)
                    l, r, c1, c2 = nodes[nd]
                    return c1 is not None and covered(c1) and covered(c2)

                def below_any(nd):
                    l, r, c1, c2 = nodes[nd]
                    if c1 is None:
                        return False
                    return c1 in cs or c2 in cs or below_any(c1) or below_any(c2)
                assert covered(0), "pieces do not form a cut"
                c = [Fr(0)] * n
                alpha = Fr(0)
                for nd, (a, b) in zip(cut, t[2]):
                    a, b = Fr(a), Fr(b)
                    assert line_ok(a, b, self.s), "tangent line invalid"
                    l, r = nodes[nd][0], nodes[nd][1]
                    c[r] += b
                    c[l] -= b
                    alpha += a
                assert len(t[2]) == len(cut)
                for js, w in t[3].items():
                    w = Fr(w)
                    assert w >= 0
                    for i, cf in cons[int(js)].items():
                        c[i] -= w * cf
                # points: p0=0, p1=1, others in [0,1]; all constraints are homogeneous (rhs 0)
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
            print(f"OK   {fn}: eps={cert.get('eps')} rho={cert['rho']} s={float(Fr(cert['s'])):.9f} mode={cert['mode']} nodes={ch.nodes} leaves={ch.leaves}")
        except AssertionError as e:
            ok = False
            print(f"FAIL {fn}: {e}")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
