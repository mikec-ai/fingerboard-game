"""Exact split schedules for time-varying forward work and checkpoint costs.

Inputs 0,...,n-1 are visited backwards. Save the current state i, advance
to k, reverse [k,j), restore i, reverse [i,k). Work w[t] charges one step
t -> t+1. Rent h[t] charges each suspended primal during pullback t.
Compute the terminal estimate once, even when n=1. All prices are integers.
"""
from array import array
from dataclasses import dataclass
from itertools import accumulate
from math import comb


@dataclass
class Schedule:
    cost: int
    plan: list
    candidates: int


def _prices(weights, rent, budget):
    w = tuple(weights)
    h = (0,)*len(w) if rent is None else tuple(rent)
    if not w or len(w) != len(h):
        raise ValueError("empty or mismatched chain")
    if any(type(a) is not int or a < 0 for a in w+h):
        raise ValueError("expected nonnegative integer prices")
    if type(budget) is not int or budget < 1:
        raise ValueError("expected positive integer checkpoint budget")
    return w, h


def solve(weights, budget, rent=None):
    """Optimal binary stack-split plan via monotone interval cuts.

    Uses two layers of cost, compact integer cut tables to reconstruct
    the witness. O(B n²) arithmetic and O(B n²) stored decisions.
    """
    w, h = _prices(weights, rent, budget)
    n = len(w)
    W = list(accumulate(w, initial=0))
    H = list(accumulate(h, initial=0))
    cuts = [None]
    checked = 0
    bmax = min(budget, max(1, n-1))
    for b in range(1, bmax+1):
        # Row i stores the value for [i,j) at j-i-1. A singleton costs
        # zero and imposes no left or right limit on the neighbouring cut.
        values = [[0]*(n-i) for i in range(n)]
        cut = [array("I", [i+1])*(n-i) for i in range(n)]
        cuts.append(cut)
        for i in range(n-2, -1, -1):
            for j in range(i+2, n+1):
                d = j-i-1
                if b == 1:
                    # With the unique save occupied, the upper child
                    # must be a singleton.
                    k = j-1
                    best = values[i][d-1] + W[k]-W[i] + h[k]
                    checked += 1
                else:
                    lo = cut[i][d-1]
                    hi = min(j-1, cut[i+1][d-1])
                    k, best = lo, None
                    for x in range(lo, hi+1):
                        score = values[i][x-i-1] + previous[x][j-x-1] + W[x]-H[x]
                        # Equal scores use the leftmost minimizer.
                        if best is None or score < best:
                            best = score
                            k = x
                    best += H[j]-W[i]
                    checked += hi-lo+1
                values[i][d] = best
                cut[i][d] = k
        previous = values

    plan = []
    tasks = [(0, n, bmax)]
    while tasks:
        i, j, b = tasks.pop()
        if j-i == 1:
            plan.append(("reverse", i))
        else:
            k = cuts[b][i][j-i-1]
            plan.append(("save", k))
            tasks.extend(((i, k, b), (k, j, b-1)))
    return Schedule(previous[0][-1] + w[-1], plan, checked)


def robust(n, budget, *, rents=False):
    """Minimax split tree against positive forward weights for budget ≥2.

    With rents=True, cover simultaneous uncertainty in the cost of each
    suspended record. The one-save tree is compulsory in either model.
    """
    if type(n) is not int or type(budget) is not int or n < 1 or budget < 1:
        raise ValueError("positive integer horizon and capacity required")

    def fits(r):
        b = min(r, budget) if rents else budget
        return comb(r+b, b) >= n

    lo, hi = 0, max(1, n-1)
    while lo+1 < hi:
        mid = (lo+hi)//2
        if fits(mid):
            hi = mid
        else:
            lo = mid
    bmax = min(hi, budget) if rents else budget
    tasks, plan = [(0, n, hi, bmax)], []
    while tasks:
        i, j, r, b = tasks.pop()
        if j-i == 1:
            plan.append(("reverse", i))
        else:
            # Both subtrees fit by Pascal's rule. Fill the left subtree
            # as fully as possible leaving at least one leaf to the right.
            k = min(i + comb(r+b-1, b), j-1)
            plan.append(("save", k))
            tasks.extend(((i, k, r-1, b), (k, j, r, b-1)))
    return (1 if budget == 1 else hi), plan


def profile(n, plan):
    """Audit input indices, count forward visits and saves at each leaf."""
    stack = []
    delta = [0]*(n+1)
    live = [0]*n
    now, need = 0, n-1
    for op, t in plan:
        if need < 0 or type(t) is not int:
            raise ValueError("unexpected command")
        if op == "save" and now < t <= need:
            delta[now] += 1
            delta[t] -= 1
            stack.append(now)
            now = t
        elif op == "reverse" and t == now == need:
            live[t] = len(stack)
            now = stack.pop() if stack else -1
            need -= 1
        else:
            raise ValueError("inconsistent checkpoint handoff")
    if need != -1 or stack or now != -1:
        raise ValueError("unfinished schedule")
    delta[n-1] += 1
    return list(accumulate(delta[:-1])), live
