"""Differentiate the parameter error after unequal logistic regression updates.

Reuse the Study 015 folding and binomial controllers unchanged. Each update
computes a complete mini-batch. Pullbacks use the input and the data, without
saving internal activations. NumPy and network access are unnecessary.
"""
import argparse
from array import array
import cmath
from functools import lru_cache
import json
from math import exp
from pathlib import Path
from random import Random
from statistics import median
import sys
from time import perf_counter_ns

from weighted import profile, solve

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "transfer"))
try:
    from adjoint import slots_plan, binomial_plan, tape_plan
finally:
    sys.path.pop(0)


def cases(n=128):
    return {
        "steady": [8]*n,
        "early": [4096]+[8]*(n-1),
        "late": [8]*(n-1)+[4096],
        "periodic": [512 if t % 23 == 0 else 8 for t in range(n)],
    }


def problem(weights, d=8):
    """Synthetic binary data from a fixed logistic teacher."""
    teacher = [(-1)**j/(1+j/4) for j in range(d)]
    start = array("d", ((j-(d-1)/2)/20 for j in range(d)))
    batches = []
    for t, size in enumerate(weights):
        rng = Random(24593+t)
        data = []
        for _ in range(size):
            features = tuple(2*rng.random()-1 for _ in range(d))
            p = 1/(1+exp(-dot(teacher, features)))
            data.append((features, int(rng.random() < p)))
        batches.append(data)
    return start, teacher, batches


def dot(x, y):
    return sum(a*b for a, b in zip(x, y))


def forward(state, batch):
    grad = [0.0]*len(state)
    for row, label in batch:
        p = 1/(1+exp(-dot(state, row)))
        err = p-label
        for j, z in enumerate(row):
            grad[j] += err*z
    return array("d", (x - 0.12*g/len(batch) for x, g in zip(state, grad)))


def pullback(state, batch, adj):
    # The Hessian of each log-loss term is p(1-p) times row^T row.
    prod = [0.0]*len(state)
    for row, _ in batch:
        p = 1/(1+exp(-dot(state, row)))
        scale = p*(1-p)*dot(adj, row)
        for j, z in enumerate(row):
            prod[j] += scale*z
    return array("d", (a - 0.12*v/len(batch) for a, v in zip(adj, prod)))


def replay(start, teacher, batches, plan):
    """Reverse indices in place after occasional forward recomputations."""
    n = len(batches)
    need = n-1
    state, t = start, 0
    saves = []
    peak = steps = work = reverse_work = 0
    for op, at in plan:
        if op == "save" and t < at <= need:
            saves.append((t, state))
            peak = max(peak, len(saves))
            for i in range(t, at):
                state = forward(state, batches[i])
                steps += 1
                work += len(batches[i])
            t = at
            continue
        if op != "reverse" or at != t or t != need or need < 0:
            raise ValueError("stale input")
        if need == n-1:
            out = forward(state, batches[t])
            steps += 1
            work += len(batches[t])
            adj = array("d", (x-y for x, y in zip(out, teacher)))
            loss = 0.5*dot(adj, adj)
            del out
        adj = pullback(state, batches[t], adj)
        reverse_work += len(batches[t])
        need -= 1
        t, state = saves.pop() if saves else (-1, None)
    if need != -1 or saves or state is not None:
        raise ValueError("incomplete pullbacks")
    return {"loss": loss, "gradient": list(adj), "peak": peak,
            "savedBytes": peak*len(start)*start.itemsize,
            "steps": steps, "forwardExamples": work, "reverseExamples": reverse_work}


def independent(start, teacher, batches):
    """Direct logistic iteration with algebraically different residuals.

    No calls to the per-step AD kernels, replay, or checkpoint controllers.
    """
    x = list(start)
    for batch in batches:
        y = x.copy()
        for a, label in batch:
            z = sum(x[j]*a[j] for j in range(len(x)))
            sign = 2*label-1
            scale = 0.12*sign/(len(batch)*(1+cmath.exp(sign*z)))
            for j in range(len(x)):
                y[j] += scale*a[j]
        x = y
    return sum((x[j]-teacher[j])**2 for j in range(len(x)))/2


def check_gradient(start, teacher, batches, result):
    err = abs(independent(start, teacher, batches) - result["loss"])
    if err > 1e-11:
        raise AssertionError("loss mismatch")
    h, delta = 1e-20, 1e-5
    gradient = result["gradient"]
    worst = 0
    for j, value in enumerate(gradient):
        x = list(start)
        x[j] += h*1j
        tangent = independent(x, teacher, batches).imag/h
        worst = max(worst, abs(tangent-value))
    direction = [(-1)**i/(i+1) for i in range(len(start))]
    def probe(e):
        return independent([v+e*z for v, z in zip(start, direction)], teacher, batches).real
    real_error = abs((probe(delta)-probe(-delta))/(2*delta)-dot(gradient, direction))
    if worst > 1e-11 or real_error > 1e-8:
        raise AssertionError("gradient mismatch")
    return {"complexStep": worst, "directional": real_error, "loss": err}


@lru_cache
def folding(n):
    return slots_plan(n)


def benchmark(weights, repeats):
    n = len(weights)
    data = problem(weights)
    slots = folding(n)
    capacity = max(profile(n, slots)[1])
    start = perf_counter_ns()
    best = solve(weights, capacity)
    plan_ms = (perf_counter_ns()-start)/1e6
    tight = solve(weights, 2)
    plans = {"tape": tape_plan(n), "slots": slots, "binomial": binomial_plan(n, capacity),
             "weighted": best.plan, "binomial2": binomial_plan(n, 2), "weighted2": tight.plan}
    results = {}
    timings = {key: [] for key in plans}
    names = list(plans)
    for i in range(repeats):
        k = i % len(names)
        for key in names[k:]+names[:k]:
            start = perf_counter_ns()
            r = replay(*data, plans[key])
            timings[key].append((perf_counter_ns()-start)/1e6)
            if r != results.setdefault(key, r):
                raise AssertionError("nondeterministic replay")
    reference = results["tape"]
    errors = check_gradient(*data, reference)
    methods = {}
    for key, r in results.items():
        limit = 2 if key.endswith("2") else n-1 if key == "tape" else capacity
        if r["peak"] > limit or r["gradient"] != reference["gradient"] or r["loss"] != reference["loss"]:
            raise AssertionError("capacity or derivative violation")
        visits, live = profile(n, plans[key])
        if (dot(visits, weights), sum(visits), max(live), sum(weights)) != (
                r["forwardExamples"], r["steps"], r["peak"], r["reverseExamples"]):
            raise AssertionError("price disagreement")
        times = timings[key]
        methods[key] = {k: v for k, v in r.items() if k not in ("gradient", "loss")}
        methods[key].update(minMs=min(times), medianMs=median(times), maxMs=max(times))
    if best.cost != results["weighted"]["forwardExamples"] or tight.cost != results["weighted2"]["forwardExamples"]:
        raise AssertionError("optimizer and numerical replay disagree")
    return {"capacity": capacity, "errors": errors, "loss": reference["loss"],
            "gradient": reference["gradient"], "planningMs": plan_ms, "cutsTried": best.candidates,
            "methods": methods}


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--repeats", type=int, default=5)
    args = p.parse_args()
    if args.repeats < 1:
        p.error("positive repeat count required")
    print(json.dumps({name: benchmark(w, args.repeats) for name, w in cases().items()},
                     indent=2, allow_nan=False))
