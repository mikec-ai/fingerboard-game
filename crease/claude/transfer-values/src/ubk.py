#!/usr/bin/env python3
"""Certified upper bounds for d(k,eps), general k>=3: endpoint-LP prover, largest-gap tree.

A set E 'avoids' if no k points b_0<=...<=b_{k-1} of E form an OPEN (k,eps)-AP, i.e.
(criterion, Lemma C in NOTES.md) for every such tuple there are index pairs A=(i,j), B=(i',j'):
        d_A * (span_B - 2eps)  >=  d_B * (span_A + 2eps),      d_(i,j)=b_j-b_i, span=j-i.
Closed-window avoiders are a subset.

Tree: a piece [l,r] (l,r in E) is split at its largest gap (u,v) (leftmost if tied):
   l<=u<=v<=r,  v-u >= eta*(r-l) with eta=2eps/(k-1)  (Lemma G),  and every later gap inside a
   child is <= v-u.
A successful run proves: every compact avoider with hull [0,1] has a cut of this tree, root
excluded, with sum len^s <= 1; hence d(k,eps) <= s (Lemma U).  Leaves are verified exactly;
the JSON certificate is re-checked by verifyk.py.
"""
import sys, json, math, argparse, itertools
from fractions import Fraction as Fr
from decimal import Decimal, getcontext, ROUND_CEILING
import numpy as np
from scipy.optimize import linprog

getcontext().prec = 60
sys.setrecursionlimit(1000000)


def astar_upper(beta, s):
    b = Decimal(beta.numerator) / Decimal(beta.denominator)
    sd = Decimal(s.numerator) / Decimal(s.denominator)
    val = (1 - sd) * ((sd / b).ln() * (sd / (1 - sd))).exp()
    q = (val * Decimal(10) ** 30).to_integral_value(rounding=ROUND_CEILING) + 1
    return Fr(int(q), 10 ** 30)


def all_options(k, eps):
    """list of (A,B,coef) ; coef over tuple positions 0..k-1 for  d_B(span_A+2e) - d_A(span_B-2e) <= 0"""
    pairs = [(i, j) for i in range(k) for j in range(i + 1, k)]
    out = []
    for A in pairs:
        for B in pairs:
            if A == B:
                continue
            sa = (A[1] - A[0]) + 2 * eps
            sb = (B[1] - B[0]) - 2 * eps
            coef = [Fr(0)] * k
            coef[B[1]] += sa
            coef[B[0]] -= sa
            coef[A[1]] -= sb
            coef[A[0]] += sb
            out.append((A, B, coef))
    return out


def gapvec(opt, k):
    # region {X.g >= 0}, g = gaps >= 0 ;  X_t = -(coef accumulated)
    A, B, coef = opt
    X = []
    for t in range(1, k):
        # gap t lies between positions t-1 and t; d_(i,j) contains gap t iff i<t<=j
        acc = Fr(0)
        for (P, sign) in ((A, 1), (B, -1)):
            pass
        X.append(None)
    return None


def option_gap_vectors(k, eps):
    pairs = [(i, j) for i in range(k) for j in range(i + 1, k)]
    out = {}
    for A in pairs:
        for B in pairs:
            if A == B:
                continue
            sa = (A[1] - A[0]) + 2 * eps
            sb = (B[1] - B[0]) - 2 * eps
            X = [(sb if A[0] < t <= A[1] else 0) - (sa if B[0] < t <= B[1] else 0) for t in range(1, k)]
            out[(A, B)] = X
    return out


def dominated(X, Y):
    """{g>=0: X.g>=0} subset of {g>=0: Y.g>=0}  iff  exists lam>=0 with Y - lam X >= 0."""
    lo, hi = Fr(0), None
    for x, y in zip(X, Y):
        if x > 0:
            b = Fr(y) / x
            hi = b if hi is None else min(hi, b)
        elif x < 0:
            lo = max(lo, Fr(y) / x)
        else:
            if y < 0:
                return False
    return hi is None or lo <= hi


def reduced_options(k, eps):
    opts = all_options(k, eps)
    gv = option_gap_vectors(k, eps)
    keep = []
    for idx, (A, B, coef) in enumerate(opts):
        X = gv[(A, B)]
        dom = False
        for jdx, (A2, B2, _) in enumerate(opts):
            if jdx == idx:
                continue
            Y = gv[(A2, B2)]
            if dominated(X, Y):
                # strict domination, or equal regions with smaller index kept
                if not dominated(Y, X) or jdx < idx:
                    dom = True
                    break
        if not dom:
            keep.append((A, B, coef))
    return keep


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


def split_constraints(l, r, u, v, eta, pgap):
    cons = [{l: Fr(1), u: Fr(-1)},                 # l <= u
            {u: Fr(1), v: Fr(-1)},                 # u <= v
            {v: Fr(1), r: Fr(-1)},                 # v <= r
            {u: Fr(1), v: Fr(-1), r: eta, l: -eta}]  # eta(r-l) <= v-u
    if pgap is not None:
        pu, pv = pgap
        c = {}
        for i, w in ((v, 1), (u, -1), (pv, -1), (pu, 1)):   # (v-u) <= (pv-pu)
            c[i] = c.get(i, Fr(0)) + w
        cons.append({i: w for i, w in c.items() if w != 0})
    return cons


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
    return alpha + res[1] + sum((r for r in res[2:] if r > 0), Fr(0))


class Prover:
    def __init__(self, k, eps, s, maxpts=20, maxnodes=200000):
        self.k = k
        self.eps = Fr(eps)
        self.s = Fr(s)
        self.sf = float(self.s)
        self.eta = 2 * self.eps / (k - 1)
        self.opts = reduced_options(k, self.eps)
        self.optf = np.array([[float(c) for c in o[2]] for o in self.opts])  # (O,k)
        self.maxpts = maxpts
        self.maxnodes = maxnodes
        self.count = 0
        self.leaves = 0
        self.fail = None
        self.maxn = 0
        self.combcache = {}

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
            c[N - 1] = float(elastic)
            bounds.append((0, None))
        res = linprog(c, A_ub=A, b_ub=b, bounds=bounds, method='highs')
        if res.status == 2:
            return None, None, None
        if res.status != 0:
            return 'err', None, None
        y = -res.ineqlin.marginals
        return (float(res.x[n:n + m].sum()) if elastic else -res.fun), res.x, (act, y[:nc], y[nc:], tinfo)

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
            sc = max(Fr(mu[pi]).limit_denominator(10 ** 9), Fr(1))
            lines.append((sc * astar_upper(bq, self.s), sc * bq))
        y = {}
        for j, w in enumerate(yc):
            if w > 1e-13:
                y[j] = Fr(float(w)).limit_denominator(10 ** 12)
        if leaf_bound(st.n, st.nodes, st.cons, act, lines, y) <= 1:
            return ["L", act, [[str(a), str(bq)] for a, bq in lines], {str(j): str(w) for j, w in y.items()}]
        return None

    def split(self, st, nd):
        l, r, _, _, pgap = st.nodes[nd]
        u = st.n
        v = st.n + 1
        st.n += 2
        st.cons += split_constraints(l, r, u, v, self.eta, pgap)
        pos = st.order.index(l)
        assert st.order[pos + 1] == r
        st.order[pos + 1:pos + 1] = [u, v]
        a = len(st.nodes)
        st.nodes.append([l, u, None, None, (u, v)])
        st.nodes.append([v, r, None, None, (u, v)])
        st.nodes[nd][2] = a
        st.nodes[nd][3] = a + 1
        st.active.discard(nd)
        st.active.add(a)
        st.active.add(a + 1)
        st.cuts[a] = self.gridcuts()
        st.cuts[a + 1] = self.gridcuts()

    def worst_tuple(self, st, x):
        no = len(st.order)
        k = self.k
        if no < k:
            return None
        if no not in self.combcache:
            self.combcache[no] = np.array(list(itertools.combinations(range(no), k)))
        idx = self.combcache[no]
        xo = np.array([x[i] for i in st.order])
        X = xo[idx]                      # (T,k)
        V = X @ self.optf.T              # (T,O): option holds iff V<=0
        mn = V.min(axis=1)               # hit iff all options violated: mn>0
        t = int(np.argmax(mn))
        if mn[t] > 1e-7:
            return [st.order[i] for i in idx[t]]
        return None

    def run(self, st):
        self.count += 1
        self.maxn = max(self.maxn, st.n)
        if self.fail is not None:
            return None
        if self.count > self.maxnodes:
            self.fail = ('budget',)
            return None
        s = self.sf
        prefix = []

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
            tup = self.worst_tuple(st, x)
            if tup is not None:
                kids = []
                for (A, B, coef) in self.opts:
                    sc = st.copy()
                    c = {}
                    for pos, w in enumerate(coef):
                        if w != 0:
                            c[tup[pos]] = c.get(tup[pos], Fr(0)) + w
                    sc.cons.append(c)
                    r = self.run(sc)
                    if r is None:
                        return None
                    kids.append([list(A), list(B), r])
                return wrap(["K", tup, kids])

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
                l, r, c1, c2, _ = st.nodes[nd]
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
                    c1 = st.nodes[nd][2]
                    if c1 is None:
                        return []
                    return below(c1, S) + below(st.nodes[nd][3], S)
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
                    coef = {kk: v for kk, v in coef.items() if v != 0}
                    sA = st.copy()
                    sA.cons.append(dict(coef))
                    for q in below(P, sA.active):
                        sA.active.discard(q)
                    sA.active.discard(P)
                    for f in F:
                        sA.active.add(f)
                        if f not in sA.cuts:
                            sA.cuts[f] = self.gridcuts()
                    sB = st
                    sB.cons.append({kk: -v for kk, v in coef.items()})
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
                    return wrap(["H", {str(kk): str(v) for kk, v in coef.items()}, rA, rB])
            if st.n + 2 > self.maxpts:
                self.fail = ('maxpts', float(tot), [round(float(x[i]), 6) for i in st.order],
                             [(round(float(x[st.nodes[nd][0]]), 6), round(float(x[st.nodes[nd][1]]), 6)) for nd in sorted(cut, key=lambda q: x[st.nodes[q][0]])])
                return None
            # split below the largest piece of the best cut: replace that piece by its leaf frontier,
            # then split the largest leaf of the frontier
            top = max(cut, key=ln)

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
        st.nodes = [[0, 1, None, None, None]]
        st.active = {0}
        st.cons = []
        st.cuts = {}
        self.split(st, 0)
        node = self.run(st)
        if node is None:
            return None
        return {"k": self.k, "eps": str(self.eps), "s": str(self.s), "mode": "full", "tree": ["S", 0, node]}


def conj_s(k, eps):
    """Moran exponent of the balanced two-piece IFS of Theorem K (NOTES.md):
    pieces (ceil((k-1)/2)-2eps)/(k-2eps) and (floor((k-1)/2)-2eps)/(k-2eps)."""
    x = ((k - 1 + 1) // 2 - 2 * eps) / (k - 2 * eps)
    c = ((k - 1) // 2 - 2 * eps) / (k - 2 * eps)
    lo, hi = 0.0, 1.0
    for _ in range(200):
        mid = (lo + hi) / 2
        if x ** mid + c ** mid > 1:
            lo = mid
        else:
            hi = mid
    return hi


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument('--k', type=int, required=True)
    ap.add_argument('--eps', required=True)
    ap.add_argument('--s')
    ap.add_argument('--margin', default='0.0001')
    ap.add_argument('--maxpts', type=int, default=16)
    ap.add_argument('--maxnodes', type=int, default=200000)
    ap.add_argument('--out')
    a = ap.parse_args()
    eps = Fr(a.eps)
    cs = conj_s(a.k, float(eps))
    s = Fr(a.s) if a.s else Fr(math.ceil(cs * 10 ** 9 + 1), 10 ** 9) + Fr(a.margin)
    P = Prover(a.k, eps, s, a.maxpts, a.maxnodes)
    cert = P.prove()
    print(f"k={a.k} eps={a.eps} s={float(s):.9f} conj={cs:.9f} options={len(P.opts)} "
          f"{'PROVED' if cert else 'FAILED'} nodes={P.count} leaves={P.leaves} maxpts={P.maxn}", flush=True)
    if cert is None:
        print('  fail:', str(P.fail)[:900])
        sys.exit(1)
    if a.out:
        with open(a.out, 'w') as f:
            json.dump(cert, f)
