"""Differentiate a heated strip by reversing a prescribed checkpoint trace.

Only the offline plan depends on Node. The numerical replay uses double
arrays, the current primal, its workspace and an explicit stack of saves.
"""
import argparse
from array import array
import json
from math import comb, cos, exp, pi, sin
from pathlib import Path
import subprocess


def slots_plan(steps, *, round_trip=False):
    """Preserve the original 014 callback stream and validate its handoff."""
    adapter = Path(__file__).with_name("adjoint_slots.mjs")
    command = ["node", adapter, str(steps)]
    if round_trip:
        command.append("--binomial")
    commands = json.loads(subprocess.check_output(command))
    stack, plan, pending = [0], [], False
    for op, *args in commands:
        if op == "create" and not pending:
            src, dest, lo, hi = args
            if (src, dest, lo) != (len(stack), len(stack)+1, stack[-1]) or hi <= lo:
                raise ValueError("invalid checkpoint creation")
            plan.append(("save", hi))
            stack.append(hi)
        elif op == "halve" and not pending and args == [len(stack), stack[-1]+2]:
            plan.append(("reverse", stack[-1]))
            pending = True
        elif op == "drop" and pending and args == [len(stack)]:
            stack.pop()
            pending = False
        else:
            raise ValueError("invalid checkpoint handoff")
    if stack or pending:
        raise ValueError("unfinished checkpoint handoff")
    return plan


def tape_plan(steps):
    return ([("save", t) for t in range(1, steps)]
            + [("reverse", t) for t in reversed(range(steps))])


def restart_plan(steps):
    return ([op for t in reversed(range(1, steps)) for op in (("save", t), ("reverse", t))]
            + [("reverse", 0)])


def binomial_plan(steps, budget):
    """Split the chain at a binomial breakpoint. Saves include time zero."""
    if steps < 1 or budget < 1:
        raise ValueError("positive horizon and budget required")
    todo, plan = [(0, steps, budget)], []
    while todo:
        lo, n, b = todo.pop()
        if n == 1:
            plan.append(("reverse", lo))
            continue
        if b >= n-1:
            k = 1
        elif b == 1:
            k = n-1
        else:
            # At most binom(b+t,b) leaves fit if every edge is
            # recomputed at most t-1 times and the stack has depth b.
            t = 1
            while comb(b+t, b) < n:
                t += 1
            k = max(comb(b+t-2, b), n-comb(b+t-1, b-1))
        plan.append(("save", lo+k))
        todo.extend(((lo, k, b), (lo+k, n-k, b-1)))
    return plan


def plans(steps, budget=None):
    folding = slots_plan(steps)
    # Only a suspended lower state takes a checkpoint. The top slot is
    # the working primal, consumed by its reverse step without a save.
    depth = peak = 0
    for op, _ in folding:
        depth = depth+1 if op == "save" else max(0, depth-1)
        peak = max(peak, depth)
    return {"full": tape_plan(steps), "slots": folding,
            "binomial": binomial_plan(steps, max(1, peak) if budget is None else budget),
            "restart": restart_plan(steps)}


def strip(cells=24):
    pos = [(i+1)/(cells+1) for i in range(cells)]
    h = array("d", (0.55+0.3*sin(2*pi*x)+0.1*cos(6*pi*x) for x in pos))
    target = array("d", (0.05+0.26*exp(-100*(x-0.28)**2)
                         +0.19*exp(-80*(x-0.76)**2) for x in pos))
    return h, target


def forward(x, h):
    """Explicit diffusion, local cubic cooling and steady heater forcing."""
    n = len(x)
    y = array("d", [0.0])*n
    for i, u in enumerate(x):
        left = x[i-1] if i else 0.0
        right = x[i+1] if i+1 < n else 0.0
        y[i] = u + 0.16*(left-2*u+right) - 0.008*u**3 + 0.01*h[i]
    return y


def reverse(x, adj, grad):
    """Transpose of one step's Jacobian, plus the heater contribution."""
    n = len(x)
    prev = array("d", [0.0])*n
    for i, a in enumerate(adj):
        grad[i] += 0.01*a
        prev[i] += (0.68-0.024*x[i]**2)*a
        if i:
            prev[i-1] += 0.16*a
        if i+1 < n:
            prev[i+1] += 0.16*a
    return prev


def run(steps, h, target, plan, trace=False):
    """Execute saves and reverse steps without retaining a trajectory."""
    n = len(h)
    if steps < 1 or n == 0 or len(target) != n:
        raise ValueError("bad strip or horizon")
    x = array("d", [0.0])*n
    grad = array("d", [0.0])*n
    time = count = peak = 0
    wanted = steps-1
    saved, history = [], []
    for op, t in plan:
        if op == "save" and time < t <= wanted:
            saved.append((time, x))
            peak = max(peak, len(saved))
            for _ in range(t-time):
                x = forward(x, h)
            count += t-time
            time = t
            continue
        if op != "reverse" or time != t or t != wanted:
            raise ValueError("schedule lost the needed primal")
        if t == steps-1:
            end = forward(x, h)
            count += 1
            loss = sum((y-z)**2 for y, z in zip(end, target))/(2*n)
            adj = array("d", ((y-z)/n for y, z in zip(end, target)))
            del end
        if trace:
            history.append({"time": time, "checkpoints": [i for i, _ in saved],
                            "forward": count})
        adj = reverse(x, adj, grad)
        wanted -= 1
        time, x = saved.pop() if saved else (-1, None)
    if wanted != -1 or saved or x is not None:
        raise ValueError("unfinished schedule")
    result = {"peak": peak, "forward": count, "recomputed": count-steps,
              "savedBytes": peak*n*array("d").itemsize, "gradient": list(grad),
              "loss": loss}
    if trace:
        result["trace"] = history
    return result


def demo(steps, budget=None):
    """Additional full numerical output solely for the teaching viewer."""
    h, target = strip()
    methods = {name: run(steps, h, target, plan, trace=True)
               for name, plan in plans(steps, budget).items()}
    grad, loss = methods["full"]["gradient"], methods["full"]["loss"]
    for method in methods.values():
        if method.pop("gradient") != grad or method.pop("loss") != loss:
            raise ArithmeticError("inconsistent reverse pass")
    states = [[0.0]*len(h)]
    for _ in range(steps):
        states.append(list(forward(states[-1], h)))
    return {"steps": steps, "cells": len(h), "states": states,
            "target": list(target), "heaters": list(h), "gradient": grad,
            "loss": loss, "methods": methods}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--demo", type=int, default=32, metavar="STEPS")
    parser.add_argument("--budget", type=int, help="binomial checkpoint capacity")
    args = parser.parse_args()
    print(json.dumps(demo(args.demo, args.budget), allow_nan=False))
