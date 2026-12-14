"""Independent gradient and storage checks for the reverse traversal."""
from collections import deque
from functools import cache
from math import comb, inf
import unittest

from adjoint import binomial_plan, demo, plans, run, slots_plan, strip
from adjoint_bench import complex_gradient, flux_loss


@cache
def split_cost(n, b):
    """Try every legal first split. Excludes final evaluation x_(n−1)→x_n."""
    if n == 1:
        return 0
    if b == 0:
        return inf
    return min(k+split_cost(n-k, b-1)+split_cost(k, b) for k in range(1, n))


def exhaustive(n, capacity):
    """0–1 shortest path with arbitrary restores and eviction, no stack rule."""
    queue = deque([((0, frozenset(), n-1), 0)])
    visited = set()
    while queue:
        state, cost = queue.popleft()
        if state in visited:
            continue
        visited.add(state)
        now, saved, wanted = state
        if now == wanted:
            if wanted == 0:
                return cost+1  # final evaluation is common to every traversal
            queue.appendleft(((now, saved, wanted-1), cost))
        if now < wanted:
            queue.append(((now+1, saved, wanted), cost+1))
        if len(saved) < capacity:
            queue.appendleft(((now, saved | {now}, wanted), cost))
        for t in saved:
            queue.appendleft(((t, saved, wanted), cost))
            queue.appendleft(((now, saved-{t}, wanted), cost))
    raise AssertionError("no feasible restore order")


class AdjointTests(unittest.TestCase):
    def test_control_gradients(self):
        for n, cells in [(1, 1), (2, 7), (15, 3), (32, 24), (79, 31), (243, 10)]:
            h, goal = strip(cells)
            expected = complex_gradient(n, h, goal)
            previous = None
            for plan in plans(n).values():
                result = run(n, h, goal, plan)
                grad = result["gradient"]
                self.assertEqual(len(grad), cells)
                self.assertAlmostEqual(result["loss"], flux_loss(n, h, goal), delta=1e-13)
                self.assertLess(max(abs(x-y) for x, y in zip(grad, expected)), 1e-12)
                if previous is not None:
                    self.assertEqual(previous, grad)
                previous = grad

    def test_directional_finite_difference(self):
        view = demo(32)
        h, target = view["heaters"], view["target"]
        direction = [(-1)**i/(1+i) for i in range(len(h))]
        def shifted(t):
            return flux_loss(32, [a+t*v for a, v in zip(h, direction)], target)
        eps = 1e-5
        difference = (shifted(eps)-shifted(-eps))/(2*eps)
        adjoint = sum(a*b for a, b in zip(view["gradient"], direction))
        self.assertAlmostEqual(difference, adjoint, delta=1e-11)

    def test_unrestricted_tiny_search(self):
        for n in range(1, 9):
            for b in range(1, 5):
                self.assertEqual(exhaustive(n, b), 1+split_cost(n, b))

    def test_binomial_cost_and_capacity(self):
        h, goal = strip(1)
        for n in range(1, 97):
            for b in range(1, 12):
                plan = binomial_plan(n, b)
                result = run(n, h, goal, plan)
                self.assertLessEqual(result["peak"], b)
                self.assertEqual(result["forward"], 1+split_cost(n, b))
                t = 1
                while comb(b+t, b) < n:
                    t += 1
                self.assertEqual(result["forward"], 1+t*n-comb(b+t, t-1))

    def test_trace_convention(self):
        view = demo(32)
        self.assertEqual(len(view["states"]), 33)
        expected = {"full": (31, 32), "slots": (5, 81), "restart": (1, 497),
                    "binomial": (5, 69)}
        for name, result in view["methods"].items():
            self.assertEqual((result["peak"], result["forward"]), expected[name])
            self.assertEqual(result["savedBytes"], 24*8*result["peak"])
            self.assertEqual(result["recomputed"], result["forward"]-32)
            self.assertEqual([row["time"] for row in result["trace"]], list(range(31, -1, -1)))
            for row in result["trace"]:
                self.assertTrue(all(0 <= t < row["time"] for t in row["checkpoints"]))
        self.assertEqual(demo(32, 2)["methods"]["binomial"]["forward"], 141)

    def test_javascript_round_trip(self):
        h, target = strip(3)
        for n in [1, 2, 3, 5, 8, 10, 31, 32, 33, 49, 243, 512, 1024, 3125]:
            original = run(n, h, target, slots_plan(n))
            routed = slots_plan(n, round_trip=True)
            self.assertEqual(routed, binomial_plan(n, max(1, original["peak"])))
            replay = run(n, h, target, routed)
            self.assertLessEqual(replay["peak"], original["peak"])
            self.assertLessEqual(replay["forward"], original["forward"])
            self.assertEqual(replay["gradient"], original["gradient"])

    def test_balanced_transfer_bound(self):
        h, target = strip(1)
        for b in range(2, 6):
            n = b**5
            result = run(n, h, target, slots_plan(n))
            self.assertEqual(result["peak"], 5*(b-1))
            self.assertEqual(result["forward"], 1+5*(b-1)*b**4)
        for b in (27, 100, 1000):
            self.assertLess(comb(5*b-1, 4), b**5)
            self.assertGreaterEqual(comb(5*b, 5), b**5)
            self.assertGreater(comb(5*b, 4)-5*b**4, 0)

    def test_tape_corruption(self):
        h, target = strip()
        good = plans(4)["slots"]
        bad = [good[:-1], good[1:], good + [("reverse", 0)],
               [("save", 4)]+good, [("reverse", 4)]+good]
        for plan in bad:
            with self.assertRaises(ValueError):
                run(4, h, target, plan)
        for n, b in [(0, 2), (4, 0)]:
            with self.assertRaises(ValueError):
                binomial_plan(n, b)


if __name__ == "__main__":
    unittest.main()
