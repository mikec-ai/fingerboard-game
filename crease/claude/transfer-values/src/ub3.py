#!/usr/bin/env python3
"""Certified upper bounds for d(3,eps): the endpoint-LP prover.

Setting.  rho=(1-2eps)/(1+2eps), theta=rho/(1+rho)=1/2-eps.  A set E is a
rho-avoider if every x<y<z in E has  y-x <= rho(z-y)  or  z-y <= rho(y-x)
(the open-window avoiders of the draft; closed-window avoiders are a subset).

Statement proved by a successful run (mode 'full'):
    every compact rho-avoider E with hull [0,1] has a canonical cut with
    sum_i len_i^s <= 1,  root excluded,
hence dim_H E <= s (standard Moran covering induction; see NOTES.md, Lemma U).
Mode 'case2' proves the same only for avoiders with G <= rho*x at the root
split (x = length of left root child, G = root gap).

Canonical tree: a piece [l,r] (l,r in E) is split at the gap containing its
midpoint: u=max(E cap [l,mid]), v=min(E cap [mid,r]); then u-l<=theta(r-l),
r-v<=theta(r-l).  All tree endpoints are points of E.

The search uses floating LPs (scipy/HiGHS) only as an oracle.  Every leaf is
re-verified in exact rational arithmetic, and the whole tree is written as a
JSON certificate checked independently by verify3.py.
"""
import sys, json, math, argparse
from fractions import Fraction as Fr
from decimal import Decimal, getcontext, ROUND_CEILING
import numpy as np
from scipy.optimize import linprog

getcontext().prec = 60
sys.setrecursionlimit(1000000)


def astar_upper(beta, s):
    """rational upper bound for sup_l (l^s - beta*l) = (1-s)(s/beta)^(s/(1-s))."""
    b = Decimal(beta.numerator) / Decimal(beta.denominator)
    sd = Decimal(s.numerator) / Decimal(s.denominator)
    val = (1 - sd) * ((sd / b).ln() * (sd / (1 - sd))).exp()
    q = (val * Decimal(10) ** 30).to_integral_value(rounding=ROUND_CEILING) + 1
    return Fr(int(q), 10 ** 30)


class State:
    __slots__ = ('n', 'order', 'nodes', 'active', 'cons', 'cuts')

    def copy(self):
        t = State()
        t.n = self.n
        t.order = list(self.order)
        t.nodes = [list(x) for x in self.nodes]
        t.active = set(self.active)
        t.cons = list(self.cons)
        t.cuts = {k: list(v) for k, v in self.cuts.items()}
        return t


GRID = [0.62 ** j for j in range(0, 30)]


class Prover:
    def __init__(self, rho, s, maxpts=24, maxnodes=200000, case2=False, verbose=False, rule='leaf'):
        self.rule = rule
        self.rho = Fr(rho)
        self.s = Fr(s)
        self.rf = float(self.rho)
        self.sf = float(self.s)
        self.theta = self.rho / (1 + self.rho)
        self.maxpts = maxpts
        self.maxnodes = maxnodes
        self.case2 = case2
        self.count = 0
        self.leaves = 0
        self.fail = None
        self.maxn = 0
        self.verbose = verbose

    # ---- float helpers
    def tangent(self, l0):
        s = self.sf
        l0 = max(l0, 1e-12)
        return ((1 - s) * l0 ** s, s * l0 ** (s - 1))

    def gridcuts(self):
        return [self.tangent(g) for g in GRID]

    def solve(self, st, elastic=False):
        n = st.n
        act = sorted(st.active)
        m = len(act)
        N = n + m + (1 if elastic else 0)
        nc = len(st.cons)
        nt = sum(len(st.cuts[nd]) for nd in act)
        A = np.zeros((nc + nt, N))
        b = np.zeros(nc + nt)
        for q, coef in enumerate(st.cons):
            for i, c in coef.items():
                A[q, i] = float(c)
            if elastic:
                A[q, N - 1] = -1
        row = nc
        tinfo = []
        for pi, nd in enumerate(act):
            l, r = st.nodes[nd][0], st.nodes[nd][1]
            for (Aq, Bq) in st.cuts[nd]:
                A[row, n + pi] = 1
                A[row, r] -= Bq
                A[row, l] += Bq
                b[row] = Aq
                tinfo.append((pi, Bq))
                row += 1
        c = np.zeros(N)
        c[n:n + m] = -1
        bounds = [(0, 0), (1, 1)] + [(0, 1)] * (n - 2) + [(0, 1)] * m
        if elastic:
            # maximize sum t - M e subject to cons <= e: weak duality still bounds the cost on the true polytope
            c[N - 1] = float(elastic)
            bounds.append((0, None))
        res = linprog(c, A_ub=A, b_ub=b, bounds=bounds, method='highs')
        if res.status == 2:
            return None, None, None
        if res.status != 0:
            return 'err', None, None
        y = -res.ineqlin.marginals
        return float(res.x[n:n + m].sum()) if elastic else -res.fun, res.x, (act, y[:nc], y[nc:], tinfo)

    # ---- exact leaf check
    def certify(self, st, dual):
        act, yc, yt, tinfo = dual
        m = len(act)
        beta = [0.0] * m
        mu = [0.0] * m
        for (pi, Bq), w in zip(tinfo, yt):
            if w > 0:
                beta[pi] += w * Bq
                mu[pi] += w
        lines = []
        for pi in range(m):
            if mu[pi] <= 0:
                return None
            bq = Fr(beta[pi] / mu[pi]).limit_denominator(10 ** 12)
            if bq <= 0:
                return None
            # the multipliers of a piece sum to >=1 (to >1 only if t_i sits at 0); a valid line scaled by >=1 stays valid
            sc = max(Fr(mu[pi]).limit_denominator(10 ** 9), Fr(1))
            lines.append((sc * astar_upper(bq, self.s), sc * bq))
        y = {}
        for j, w in enumerate(yc):
            if w > 1e-13:
                y[j] = Fr(float(w)).limit_denominator(10 ** 12)
        bound = leaf_bound(st.n, st.nodes, st.cons, act, lines, y)
        if bound <= 1:
            return ["L", act, [[str(a), str(bq)] for a, bq in lines], {str(j): str(w) for j, w in y.items()}]
        return None

    def split(self, st, nd):
        l, r = st.nodes[nd][0], st.nodes[nd][1]
        th = self.theta
        u = st.n
        v = st.n + 1
        st.n += 2
        st.cons += split_constraints(l, r, u, v, th)
        pos = st.order.index(l)
        assert st.order[pos + 1] == r
        st.order[pos + 1:pos + 1] = [u, v]
        a = len(st.nodes)
        st.nodes.append([l, u, None, None])
        st.nodes.append([v, r, None, None])
        st.nodes[nd][2] = a
        st.nodes[nd][3] = a + 1
        st.active.discard(nd)
        st.active.add(a)
        st.active.add(a + 1)
        st.cuts[a] = self.gridcuts()
        st.cuts[a + 1] = self.gridcuts()

    def run(self, st):
        """returns certificate node or None"""
        self.count += 1
        self.maxn = max(self.maxn, st.n)
        if self.fail is not None:
            return None
        if self.count > self.maxnodes:
            self.fail = ('budget',)
            return None
        rho = self.rf
        s = self.sf
        prefix = []   # chain of S operations performed in-place

        def wrap(node):
            if node is None:
                return None
            for nd in reversed(prefix):
                node = ["S", nd, node]
            return node
        kel = 0
        while True:
            val, x, dual = self.solve(st)
            if val == 'err':
                self.fail = ('lp error',)
                return None
            infeas = False
            if val is None:
                # infeasible according to the float LP: elastic re-solve (certificate from weak duality)
                infeas = True
                for M in (1e4, 1e6, 1e8):
                    val, x, dual = self.solve(st, elastic=M)
                    if val is None or val == 'err':
                        self.fail = ('lp error',)
                        return None
                    cert = self.certify(st, dual)
                    if cert is not None:
                        self.leaves += 1
                        return wrap(cert)
            if val <= 1 - 1e-7 and not infeas:
                cert = self.certify(st, dual)
                if cert is not None:
                    self.leaves += 1
                    return wrap(cert)
            xo = np.array([x[i] for i in st.order])
            no = len(xo)
            best = None
            for bq in range(1, no - 1):
                g1 = xo[bq] - xo[:bq]
                g2 = xo[bq + 1:] - xo[bq]
                G1, G2 = np.meshgrid(g1, g2, indexing='ij')
                V = np.minimum(G1, G2) - rho * np.maximum(G1, G2)
                idx = np.unravel_index(np.argmax(V), V.shape)
                if V[idx] > 1e-7 and (best is None or V[idx] > best[0]):
                    best = (V[idx], idx[0], bq, bq + 1 + idx[1])
            if best is not None:
                _, a, bq, cq = best
                i, j, k = st.order[a], st.order[bq], st.order[cq]
                sA = st.copy()
                sA.cons.append(triple_constraint(i, j, k, self.rho, 'A'))
                sB = st
                sB.cons.append(triple_constraint(i, j, k, self.rho, 'B'))
                cA = self.run(sA)
                if cA is None:
                    return None
                cB = self.run(sB)
                if cB is None:
                    return None
                return wrap(["T", i, j, k, cA, cB])

            def ln(nd):
                return max(x[st.nodes[nd][1]] - x[st.nodes[nd][0]], 0.0)
            true = sum(ln(nd) ** s for nd in st.active)
            if val - true > 1e-7 and kel < (200 if true <= 1 - 1e-6 else 12):
                imp = 0
                for nd in st.active:
                    cur = min(a + b * ln(nd) for a, b in st.cuts[nd])
                    tg = self.tangent(ln(nd))
                    new = tg[0] + tg[1] * ln(nd)
                    if cur - new > 1e-10:
                        st.cuts[nd].append(tg)
                        imp = 1
                if imp:
                    kel += 1
                    continue
            kel = 0
            bestc = {}

            def dp(nd):
                l, r, c1, c2 = st.nodes[nd]
                own = ln(nd) ** s
                if c1 is None:
                    bestc[nd] = (own, [nd])
                    return bestc[nd]
                a = dp(c1)
                b = dp(c2)
                if nd == 0 or a[0] + b[0] < own - 1e-12:
                    bestc[nd] = (a[0] + b[0], a[1] + b[1])
                else:
                    bestc[nd] = (own, [nd])
                return bestc[nd]
            tot, cut = dp(0)
            cutset = set(cut)
            if cutset != st.active and tot < true - 1e-9:
                def below(nd, S):
                    if nd in S:
                        return [nd]
                    l, r, c1, c2 = st.nodes[nd]
                    if c1 is None:
                        return []
                    return below(c1, S) + below(c2, S)
                P = None
                F = None
                for nd in cut:
                    if nd not in st.active:
                        F = below(nd, st.active)
                        if F and abs(sum(ln(f) ** s for f in F) - ln(nd) ** s) > 1e-9:
                            P = nd
                            break
                if P is None:
                    for nd in st.active:
                        if nd not in cutset:
                            F = below(nd, cutset)
                            if F and abs(sum(ln(f) ** s for f in F) - ln(nd) ** s) > 1e-9:
                                P = nd
                                break
                if P is not None:
                    lens = np.array([max(ln(f), 1e-9) for f in F])
                    tots = (lens ** s).sum()
                    grad = (lens ** (s - 1)) * (tots ** (1 / s - 1))
                    coef = {}
                    for f, gq in zip(F, grad):
                        gq = Fr(float(gq)).limit_denominator(10 ** 6)
                        l, r = st.nodes[f][0], st.nodes[f][1]
                        coef[r] = coef.get(r, 0) + gq
                        coef[l] = coef.get(l, 0) - gq
                    lP, rP = st.nodes[P][0], st.nodes[P][1]
                    coef[rP] = coef.get(rP, 0) - 1
                    coef[lP] = coef.get(lP, 0) + 1
                    coef = {k: v for k, v in coef.items() if v != 0}
                    cA = dict(coef)                       # grad.l - l_P <= 0 : finer cut
                    cB = {k: -v for k, v in coef.items()}  # >= 0 : coarser cut
                    sA = st.copy()
                    sA.cons.append(cA)
                    for q in below(P, sA.active):
                        sA.active.discard(q)
                    sA.active.discard(P)
                    for f in F:
                        sA.active.add(f)
                        if f not in sA.cuts:
                            sA.cuts[f] = self.gridcuts()
                    sB = st
                    sB.cons.append(cB)
                    for q in below(P, sB.active):
                        sB.active.discard(q)
                    sB.active.add(P)
                    if P not in sB.cuts:
                        sB.cuts[P] = self.gridcuts()
                    rA = self.run(sA)
                    if rA is None:
                        return None
                    rB = self.run(sB)
                    if rB is None:
                        return None
                    return wrap(["H", {str(k): str(v) for k, v in coef.items()}, rA, rB])
            if st.n + 2 > self.maxpts:
                self.fail = ('maxpts', float(tot), [float(v) for v in xo],
                             [(float(x[st.nodes[nd][0]]), float(x[st.nodes[nd][1]])) for nd in sorted(cut, key=lambda q: x[st.nodes[q][0]])])
                return None
            # split below the largest piece of the best cut: replace that piece by its leaf frontier,
            # then split the largest leaf of the frontier
            lv = [q for q in cut if st.nodes[q][2] is None]
            rule = self.rule if self.rule != 'mix' else ('leaf' if (st.n // 2) % 2 else 'top')
            top = max(lv, key=ln) if (lv and rule == 'leaf') else max(cut, key=ln)

            def frontier(q):
                if st.nodes[q][2] is None:
                    return [q]
                return frontier(st.nodes[q][2]) + frontier(st.nodes[q][3])
            fr = frontier(top)
            st.active = (set(cut) - {top}) | set(fr)
            for q in st.active:
                if q not in st.cuts:
                    st.cuts[q] = self.gridcuts()
            nd = max(fr, key=ln)
            self.split(st, nd)
            prefix.append(nd)

    def prove(self):
        st = State()
        st.n = 2
        st.order = [0, 1]
        st.nodes = [[0, 1, None, None]]
        st.active = {0}
        st.cons = []
        st.cuts = {}
        self.split(st, 0)
        if self.case2:
            st.cons.append(root_constraint(self.rho))
        node = self.run(st)
        if node is None:
            return None
        if self.case2:
            node = ["R", node]
        return {"k": 3, "rho": str(self.rho), "s": str(self.s), "mode": "case2" if self.case2 else "full",
                "tree": ["S", 0, node]}


# ---- shared exact definitions (duplicated on purpose in verify3.py)
def split_constraints(l, r, u, v, th):
    # l<=u ; u-l <= th(r-l) ; r-v <= th(r-l) ; v<=r     (all as coef.p <= 0)
    return [{l: Fr(1), u: Fr(-1)},
            {u: Fr(1), l: -1 + th, r: -th},
            {v: Fr(-1), r: 1 - th, l: th},
            {v: Fr(1), r: Fr(-1)}]


def triple_constraint(i, j, k, rho, side):
    if side == 'A':   # (pj-pi) <= rho (pk-pj)
        return {j: 1 + rho, i: Fr(-1), k: -rho}
    return {k: Fr(1), j: -(1 + rho), i: rho}   # (pk-pj) <= rho (pj-pi)


def root_constraint(rho):
    # points: 0 (=0), 1 (=1), 2 = u, 3 = v.   G = v-u <= rho*u
    return {3: Fr(1), 2: -(1 + rho)}


def leaf_bound(n, nodes, cons, act, lines, y):
    c = [Fr(0)] * n
    alpha = Fr(0)
    for nd, (a, bq) in zip(act, lines):
        l, r = nodes[nd][0], nodes[nd][1]
        c[r] += bq
        c[l] -= bq
        alpha += a
    res = list(c)
    for j, w in y.items():
        for i, cf in cons[j].items():
            res[i] -= w * Fr(cf)
    bound = alpha + res[1] + sum((r for r in res[2:] if r > 0), Fr(0))
    return bound


def s2(rho):
    return math.log(2) / math.log((1 + 2 * rho) / rho)


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument('--eps', help='tolerance as fraction p/q (constraints use rho(eps))')
    ap.add_argument('--s', help='exponent as decimal/fraction; default s2(eps_s)+margin')
    ap.add_argument('--eps-s', help='in case2 mode: exponent is s2 at this (larger) eps, rounded down')
    ap.add_argument('--margin', default='0')
    ap.add_argument('--case2', action='store_true')
    ap.add_argument('--maxpts', type=int, default=24)
    ap.add_argument('--maxnodes', type=int, default=200000)
    ap.add_argument('--out')
    ap.add_argument('--rule', default='leaf', choices=['leaf', 'top', 'mix'])
    a = ap.parse_args()
    eps = Fr(a.eps)
    rho = (1 - 2 * eps) / (1 + 2 * eps)
    if a.s:
        s = Fr(a.s)
    else:
        e2 = Fr(a.eps_s) if a.eps_s else eps
        r2 = (1 - 2 * e2) / (1 + 2 * e2)
        sv = s2(float(r2))
        if a.eps_s:
            s = Fr(math.floor(sv * 10 ** 9 - 1), 10 ** 9)   # rounded DOWN (harder statement)
        else:
            s = Fr(math.ceil(sv * 10 ** 9 + 1), 10 ** 9) + Fr(a.margin)
    P = Prover(rho, s, a.maxpts, a.maxnodes, a.case2, rule=a.rule)
    cert = P.prove()
    print(f"eps={a.eps} rho={float(rho):.6f} s={float(s):.9f} s2(eps)={s2(float(rho)):.9f} "
          f"{'PROVED' if cert else 'FAILED'} nodes={P.count} leaves={P.leaves} maxpts={P.maxn}", flush=True)
    if cert is None:
        print('  fail:', str(P.fail)[:600])
        sys.exit(1)
    if a.out:
        cert['eps'] = a.eps
        with open(a.out, 'w') as f:
            json.dump(cert, f)
