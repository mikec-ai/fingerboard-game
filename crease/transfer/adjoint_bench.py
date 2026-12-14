"""Reproduce paired numerical costs. Run with Python 3 from any directory."""
import argparse
import json
import platform
from statistics import median
from time import perf_counter_ns

from adjoint import plans, run, strip


def flux_loss(steps, h, target):
    """Independent conservative-flux form, supporting complex perturbations."""
    x = [0.0]*len(h)
    for _ in range(steps):
        padded = [0.0, *x, 0.0]
        flux = [0.16*(b-a) for a, b in zip(padded, padded[1:])]
        x = [temp + (flux[i+1]-flux[i]) + (h[i]-0.8*temp*temp*temp)/100
             for i, temp in enumerate(x)]
    # No conjugation. The analytic extension must be holomorphic.
    return sum((a-b)*(a-b) for a, b in zip(x, target))/(2*len(h))


def complex_gradient(steps, h, target):
    delta = 1e-20
    grad = []
    for i in range(len(h)):
        perturbed = list(h)
        perturbed[i] += delta*1j
        grad.append(flux_loss(steps, perturbed, target).imag/delta)
    return grad


def benchmark(steps, repeats):
    h, target = strip()
    plan = plans(steps)
    expected_loss = flux_loss(steps, h, target)
    expected_grad = complex_gradient(steps, h, target)
    times = {name: [] for name in plan}
    names = list(plan)
    results = {}
    for i in range(repeats):
        # Rotate within each round. Exclude planning and derivative checks.
        k = i % len(names)
        for name in names[k:]+names[:k]:
            start = perf_counter_ns()
            result = run(steps, h, target, plan[name])
            times[name].append((perf_counter_ns()-start)/1e6)
            if name in results and results[name] != result:
                raise ArithmeticError("inconsistent replay")
            results[name] = result
    baseline = results["full"]
    delta = max(abs(a-b) for a, b in zip(expected_grad, baseline["gradient"]))
    if delta > 1e-11 or abs(expected_loss-baseline["loss"]) > 1e-12:
        raise ArithmeticError("independent flux check failed")
    for name, result in results.items():
        if result["gradient"] != baseline["gradient"] or result["loss"] != baseline["loss"]:
            raise ArithmeticError("inconsistent gradients")
        ms = times[name]
        result.update(medianMs=median(ms), minMs=min(ms), maxMs=max(ms))
    return {"steps": steps, "cells": len(h), "maxGradientError": delta,
            "loss": baseline["loss"], "methods": {
                name: {k: v for k, v in result.items() if k not in ("loss", "gradient")}
                for name, result in results.items()}}


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--steps", nargs="+", type=int, default=[32, 243, 512, 1024])
    p.add_argument("--repeats", type=int, default=5)
    args = p.parse_args()
    if args.repeats < 1 or min(args.steps) < 1:
        p.error("steps and repeats must be positive")
    print(json.dumps({"python": platform.python_version(), "repeats": args.repeats,
                      "cases": [benchmark(n, args.repeats) for n in args.steps]},
                     allow_nan=False, indent=2))
