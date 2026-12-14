"""Small exact tests independent of the optimized split recurrence."""
from collections import defaultdict, deque
from functools import cache
from heapq import heappop, heappush
from itertools import product
from math import comb, inf
from random import Random
import unittest

from weighted import profile, solve, robust
from weighted_bench import (benchmark, binomial_plan, cases, check_gradient, dot,
                            problem, replay, tape_plan)


def plain(w, b, h):
    """Independent cubic dynamic program. No Monge bounds or prefix sums."""
    @cache
    def cost(i, j, left):
        if j == i+1:
            return 0
        if left == 0:
            return inf
        return min(cost(i, k, left) + sum(w[i:k]) +
                   cost(k, j, left-1) + sum(h[k:j]) for k in range(i+1, j))
    return cost(0, len(w), b) + w[-1]


def unrestricted(w, b, h=None):
    """Dijkstra on arbitrary copies, drops, restores and advances.

    Time zero must be saved to keep it available. Restoring a state leaves
    the copy until a separate drop. Each live state pays rent at reversal.
    """
    n = len(w)
    if h is None:
        h = [0]*n
    queue = [(0, 0, 0, n-1)]
    visited = set()
    while queue:
        charge, t, mask, need = heappop(queue)
        if (t, mask, need) in visited:
            continue
        visited.add((t, mask, need))
        # Only accept a terminal after its pullback leaves the queue.
        # A free eviction can still reduce rent on the final pullback.
        if need < 0:
            return charge+w[-1]
        if t == need:
            heappush(queue, (charge+h[t]*mask.bit_count(), t, mask, need-1))
        if t < need:
            heappush(queue, (charge+w[t], t+1, mask, need))
        if mask.bit_count() < b:
            heappush(queue, (charge, t, mask | (1 << t), need))
        for i in range(n):
            if mask & (1 << i):
                heappush(queue, (charge, t, mask ^ (1 << i), need))
                heappush(queue, (charge, i, mask, need))
    raise AssertionError("no solution")


def frontier(n, b):
    """Multiobjective closure over arbitrary histories, without scalar prices.

    Retain every undominated profile reaching a state. The first n entries
    count advances (excluding the common terminal step). The last n record
    occupancies separately at every pullback. Future moves depend on the
    state alone, so componentwise dominance is safe.
    """
    def le(a, b):
        return all(x <= y for x, y in zip(a, b))

    start = (0, 0, n-1)
    zero = (0,)*(2*n)
    queue = deque([(start, zero)])
    labels = defaultdict(list)
    labels[start].append(zero)
    goals = []
    while queue:
        key, v = queue.popleft()
        if v not in labels[key]:
            continue
        t, mask, need = key

        def edge(state, i=0, pay=0):
            w = v[:i]+(v[i]+pay,)+v[i+1:] if pay else v
            front = goals if state[-1] < 0 else labels[state]
            if any(le(x, w) for x in front):
                return
            front[:] = [x for x in front if not le(w, x)]
            front.append(w)
            if state[-1] >= 0:
                queue.append((state, w))

        if t == need:
            edge((t, mask, need-1), n+t, mask.bit_count())
        if t < need:
            edge((t+1, mask, need), t, 1)
        if mask.bit_count() < b:
            edge((t, mask | (1 << t), need))
        for i in range(n):
            if mask & (1 << i):
                edge((t, mask ^ (1 << i), need))
                edge((i, mask, need))
    return set(goals)


@cache
def all_trees(n, budget):
    """Per-leaf left and right counts over every fitting binary tree."""
    if n == 1:
        return (((0, 0),),)
    if not budget:
        return ()
    return tuple(tuple((l+1, r) for l, r in x) + tuple((l, r+1) for l, r in y)
                 for k in range(1, n)
                 for x in all_trees(k, budget)
                 for y in all_trees(n-k, budget-1))


class WeightedTest(unittest.TestCase):
    def test_cubic_oracle(self):
        def challenge(w, b, h):
            sol = solve(w, b, h)
            self.assertEqual(plain(w, b, h), sol.cost)
            v, a = profile(len(w), sol.plan)
            self.assertEqual(dot(w, v)+dot(h, a), sol.cost)
            self.assertLessEqual(max(a), b)
            self.assertLessEqual(sol.candidates, 2*b*len(w)**2)
        for n in range(1, 6):
            for a in product((0, 1), repeat=2*n):
                for budget in range(1, 5):
                    challenge(a[:n], budget, a[n:])
        rng = Random(0xF016)
        for n in (7, 9, 12, 17, 25):
            for _ in range(12):
                challenge([rng.randrange(10**19) for _ in range(n)], rng.randint(1, 6),
                          [rng.randrange(10**19) for _ in range(n)])

    def test_nonstack_search(self):
        for n in range(1, 8):
            for w in product((1, 9), repeat=n-1):
                for b in range(1, 4):
                    full = (*w, 3)
                    self.assertEqual(unrestricted(full, b), solve(full, b).cost, (full, b))

    def test_nonstack_rents(self):
        # Both zero work and zero rent exercise ties in the normal form.
        # The final forward charge is fixed. The save at input zero can
        # be released before its own pullback, regardless of the price.
        for n in range(1, 7):
            for w in product((0, 9), repeat=n-1):
                for h in product((0, 5), repeat=n-1):
                    for b in range(1, 4):
                        work, rent = (*w, 1), (5, *h)
                        self.assertEqual(unrestricted(work, b, rent),
                                         solve(work, b, rent).cost, (work, rent, b))
        # With one save a late drop during the last pullback costs 70.
        work, rent = [6,17,94,62,31,72,41], [70,10,67,36,94,16,87]
        self.assertEqual(unrestricted(work, 1, rent), 1168)
        self.assertEqual(solve(work, 1, rent).cost, 1168)

    def test_exact_frontier(self):
        for n in range(1, 8):
            for b in range(1, 4):
                trees = all_trees(n, b)
                profiles = {sum(zip(*tree), ()) for tree in trees}
                self.assertEqual(len(profiles), len(trees))
                self.assertEqual(frontier(n, b), profiles, (n, b))

    def test_minimax(self):
        for n in range(1, 11):
            for b in range(2, 6):
                for both in (False, True):
                    r, plan = robust(n, b, rents=both)
                    bmax = min(b, r) if both else b
                    self.assertLessEqual(n, comb(bmax+r, bmax))
                    visits, live = profile(n, plan)
                    self.assertLessEqual(max(live), b)
                    self.assertEqual(max(max(visits), max(live) if both else 1), r)
                    # Price each individual crossing, allowing zero costs
                    # elsewhere, and exhaust all feasible tree shapes.
                    def peak(tree):
                        return max(max(l, rc if both else 0, 1) for l, rc in tree)
                    self.assertEqual(min(map(peak, all_trees(n, b))), r)
                    if not both:
                        self.assertEqual(max(profile(n, binomial_plan(n, b))[0]), r)
                    for i in range(n):
                        w = [int(j == i) for j in range(n)]
                        self.assertEqual(solve(w, b).cost, 1)
                        self.assertEqual(solve([0]*n, b, w).cost, int(i > 0))
        self.assertEqual(robust(20, 1)[0], 1)

    def test_logistic_transfer(self):
        for name, weights in cases().items():
            score = benchmark(weights, 1)
            self.assertEqual(score["capacity"], 8)
            for suffix in ["", "2"]:
                by = score["methods"]
                optimum = by["weighted"+suffix]["forwardExamples"]
                blind = by["binomial"+suffix]["forwardExamples"]
                if name in ("steady", "late"):
                    self.assertEqual(optimum, blind)
                else:
                    self.assertLess(optimum, blind)
        for weights in [[1], [5, 2, 3], [1, 20, 1, 5, 1]]:
            data = problem(weights, 3)
            check_gradient(*data, replay(*data, tape_plan(len(weights))))

    def test_unequal_size_counterexample(self):
        # If checkpoint 0 alone fills memory, the neighboring cut no
        # longer bounds the root. This rules out a tempting extension.
        sizes = [2, 1, 1, 1]

        def sized(i, j, b):
            if i+1 == j:
                return 0, None
            if b < sizes[i]:
                return inf, None
            return min((k-i+sized(i, k, b)[0]+sized(k, j, b-sizes[i])[0], k)
                       for k in range(i+1, j))

        self.assertEqual(sized(0, 4, 2), (6, 3))
        self.assertEqual(sized(1, 4, 2), (2, 2))

    def test_invalid_inputs(self):
        for w, b, h in [([], 1, []), ([-1], 2, None), ([1], 1, [2, 1]),
                        ([1, 2], 0, None), ([1], 1, [0.2])]:
            with self.assertRaises(ValueError):
                solve(w, b, h)
        for plan in [[("reverse", 1)], [("save", 1)], tape_plan(4)[:-1]]:
            with self.assertRaises(ValueError):
                profile(4, plan)
            with self.assertRaises(ValueError):
                replay(*problem([8]*4), plan)


if __name__ == "__main__":
    unittest.main()
