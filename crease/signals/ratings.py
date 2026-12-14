"""Research-only gradient transfer check. See RATINGS.md for data and environment."""

import os
from hashlib import sha256
import ctypes
import json
from math import comb
from pathlib import Path
import platform
from statistics import median
import sys
from time import perf_counter_ns
from zipfile import ZipFile

# Configure thread limits before loading NumPy.
for key in (
    "OMP_NUM_THREADS",
    "VECLIB_MAXIMUM_THREADS",
    "MKL_NUM_THREADS",
    "OPENBLAS_NUM_THREADS",
):
    os.environ[key] = "1"

import numpy as np  # noqa: E402

SLOTS = 8
REPEATS = 9
RATE = 0.12
WIDTH = 256
HIDDEN = 128
rng = np.random.default_rng(20261214)
omega = rng.normal(0, 0.5, size=(20, WIDTH))
phase = rng.uniform(0, 2 * np.pi, WIDTH)
mode = "linear"


def features(x):
    return np.cos(x @ omega + phase) * np.sqrt(2 / WIDTH)


def matrix(x):
    return features(x) if mode == "stream" else x


def pinned(root):
    for name, digest in [
        (
            "weighted.py",
            "c48ced49e5d8ce38e15ae908f02feb504ab4e0a10becce43b09360274de92446",
        ),
        (
            "adjoint.py",
            "f139234ada702f1e6f548f6acee0bf8fbe77c40177d6696d1a2470673b1347f0",
        ),
    ]:
        assert sha256((root / name).read_bytes()).hexdigest() == digest
    sys.path.insert(0, str(root.resolve()))
    import weighted
    from adjoint import binomial_plan

    return weighted, binomial_plan


def load(path):
    assert (
        sha256(path.read_bytes()).hexdigest()
        == "50d2a982c66986937beb9ffb3aa76efe955bf3d5c6b761f4e3a7cd717c6a3229"
    )
    with ZipFile(path) as z:
        movies = {}
        for row in z.read("ml-100k/u.item").splitlines():
            item, *rest = row.split(b"|")
            movies[int(item)] = list(map(int, rest[-19:])) + [1]

        def batches(name):
            data = [[] for _ in range(943)]
            for row in z.read("ml-100k/ua." + name).splitlines():
                u, m, r, _ = map(int, row.split())
                data[u - 1].append((movies[m], r >= 4))
            return [
                (np.array(x, float), np.array(y, float))
                for x, y in map(lambda t: zip(*t), data)
            ]

        train, test = batches("base"), batches("test")
    assert len(movies) == 1682 and all(len(x) >= 10 for x, y in train)
    assert all(len(x) == 10 for x, y in test) and sum(len(x) for x, y in train) == 90570
    return train, test


def native_solver(path):
    routine = ctypes.CDLL(str(path.resolve())).make_plan
    Int = ctypes.c_int
    routine.argtypes = [Int, Int, ctypes.POINTER(Int), ctypes.POINTER(Int)]
    routine.restype = Int

    def make(weights, budget=SLOTS):
        n = len(weights)
        path = (Int * (2 * n - 1))()
        cost = routine(n, budget, (Int * n)(*weights), path)
        if cost < 0:
            raise ValueError("unsupported dimensions or plan allocation failure")
        return cost, [("save", v) if v > 0 else ("reverse", -v - 1) for v in path]

    return make


def validate_cut_tables(weighted, native):
    gen = np.random.default_rng(801)
    for n in [*range(1, 17), 33, 47, 127, 128]:
        for k in (1, 2, 3, 5, 8):
            for v in ([0] * n, [7] * n, gen.integers(0, 10001, size=n).tolist()):
                exact = weighted.solve(v, k)
                assert native(v, k) == (exact.cost, exact.plan)


def greedy(weights):
    """At each binomial depth, end the prefix at its priciest feasible step."""
    jobs = [(0, len(weights), SLOTS)]
    plan = []
    while jobs:
        i, n, b = jobs.pop()
        if n == 1:
            plan.append(("reverse", i))
            continue
        t = 1
        while comb(b + t, b) < n:
            t += 1
        lo = max(1, n - comb(b + t - 1, b - 1))
        hi = min(n - 1, comb(b + t - 1, b))
        k = max(range(lo, hi + 1), key=lambda r: weights[i + r - 1])
        plan.append(("save", i + k))
        jobs.extend(((i, k, b), (i + k, n - k, b - 1)))
    return plan


def network(w, batch, tangent=None):
    """Mean logistic loss and gradient or its Hessian times tangent."""
    x, y = batch
    a = w.reshape(21, HIDDEN)
    hidden = np.tanh(x @ a[:-1])
    slope = 1 - hidden * hidden
    logits = hidden @ a[-1]
    p = 1 / (1 + np.exp(-logits))
    residual = (p - y) / len(y)
    out = np.empty_like(a)
    if tangent is None:
        back = (residual[:, None] * a[-1]) * slope
        out[-1] = hidden.T @ residual
        out[:-1] = x.T @ back
    else:
        v = tangent.reshape(21, HIDDEN)
        dh = (x @ v[:-1]) * slope
        dz = dh @ a[-1] + hidden @ v[-1]
        dr = (p * (1 - p) * dz) / len(y)
        out[-1] = dh.T @ residual + hidden.T @ dr
        dback = (
            dr[:, None] * a[-1] + residual[:, None] * v[-1]
        ) * slope - 2 * hidden * dh * (residual[:, None] * a[-1])
        out[:-1] = x.T @ dback
    return logits, out.ravel()


def network_value(start, train, test):
    """Separate forward path for the finite-difference check."""
    w = start.reshape(21, HIDDEN)
    for x, y in train:
        h = np.tanh(x @ w[:-1])
        z = h @ w[-1]
        delta = y - 1 / (1 + np.exp(-z))
        dw = np.vstack((x.T @ ((1 - h**2) * w[-1] * delta[:, None]), delta @ h))
        w = w + (RATE / len(y)) * dw
    x, y = test
    z = np.tanh(x @ w[:-1]) @ w[-1]
    return np.mean(np.log1p(np.exp(z)) - y * z)


def update(w, batch):
    if mode == "learned":
        return w - RATE * network(w, batch)[1]
    x, y = batch
    x = matrix(x)
    p = 1 / (1 + np.exp(-(x @ w)))
    return w - (RATE / len(y)) * (x.T @ (p - y))


def pull(w, batch, g):
    if mode == "learned":
        return g - RATE * network(w, batch, g)[1]
    x, y = batch
    x = matrix(x)
    p = 1 / (1 + np.exp(-(x @ w)))
    return g - (RATE / len(y)) * (x.T @ (p * (1 - p) * (x @ g)))


def terminal(w, validation):
    if mode == "learned":
        z, grad = network(w, validation)
        return np.mean(np.logaddexp(0, z) - validation[1] * z), grad
    x, y = validation
    x = matrix(x)
    z = x @ w
    return np.mean(np.logaddexp(0, z) - y * z), x.T @ (1 / (1 + np.exp(-z)) - y) / len(
        y
    )


def tape(w, train, test):
    history = []
    for batch in train:
        history.append(w)
        w = update(w, batch)
    value, g = terminal(w, test)
    for state, batch in zip(reversed(history), reversed(train)):
        g = pull(state, batch, g)
    return value, g


def gradient(w, train, test, commands):
    stack = []
    idx = 0
    needed = len(train) - 1
    work = steps = peak = 0
    for op, arg in commands:
        if op == "save":
            assert idx < arg <= needed
            stack.append((idx, w))
            peak = max(peak, len(stack))
            while idx < arg:
                w = update(w, train[idx])
                work += len(train[idx][1])
                steps += 1
                idx += 1
        else:
            assert op == "reverse" and arg == idx == needed
            if idx == len(train) - 1:
                value, g = terminal(update(w, train[idx]), test)
                work += len(train[idx][1])
                steps += 1
            g = pull(w, train[idx], g)
            needed -= 1
            idx, w = stack.pop() if stack else (-1, None)
    assert needed == -1 and idx == -1 and not stack and peak <= SLOTS
    return value, g, work, steps, peak


def millis(f):
    start = perf_counter_ns()
    out = f()
    return (perf_counter_ns() - start) / 1e6, out


def benchmark(train, heldout, weighted, binomial):
    validation = tuple(np.concatenate(col) for col in zip(*heldout))
    weights = [len(y) for _, y in train]
    n = len(weights)
    w = np.zeros(20 if mode == "linear" else WIDTH)
    if mode == "learned":
        init = np.random.default_rng(624)
        w = np.concatenate(
            (
                init.normal(0, 20**-0.5, 20 * HIDDEN),
                init.normal(0, HIDDEN**-0.5, HIDDEN),
            )
        )
    target, g = tape(w, train, validation)
    # Forward-only central differences check the gradient without pullbacks.
    direction = np.sin(np.arange(1, len(w) + 1))
    direction /= np.linalg.norm(direction)

    def value(sign):
        state = w + sign * 1e-5 * direction
        if mode == "learned":
            return network_value(state, train, validation)
        for x, y in train:
            x = matrix(x)
            logits = x @ state
            state = state + RATE * np.mean(
                (y - 1 / (1 + np.exp(-logits)))[:, None] * x, axis=0
            )
        z = matrix(validation[0]) @ state
        return np.mean(np.log1p(np.exp(z)) - validation[1] * z)

    error = abs((value(1) - value(-1)) / 2e-5 - g @ direction)
    assert error < 1e-8
    methods = {
        "binomial": lambda: binomial(n, SLOTS),
        "weighted": lambda: native(weights)[1],
        "greedy": lambda: greedy(weights),
    }
    timings = [millis(lambda: weighted.solve(weights, SLOTS)) for _ in range(3)]
    original = timings[0][1]
    assert native(weights) == (original.cost, original.plan)
    names = list(methods)
    plans = {}
    out = {}
    for name, make in methods.items():
        trials = [millis(make) for _ in range(3)]
        plan = plans[name] = trials[0][1]
        result = gradient(w, train, validation, plan)
        v, grad, work, steps, peak = result
        assert v == target and np.array_equal(grad, g)
        visits, live = weighted.profile(n, plan)
        assert (
            sum(a * b for a, b in zip(visits, weights)),
            sum(visits),
            max(live),
        ) == (work, steps, peak)
        out[name] = dict(
            planningMs=median(t[0] for t in trials),
            visits=work,
            steps=steps,
            peak=peak,
            ms=[],
            totalMs=[],
        )
    assert out["weighted"]["visits"] == min(x["visits"] for x in out.values())
    full_ms = []
    for r in range(REPEATS):
        elapsed, ref = millis(lambda: tape(w, train, validation))
        assert ref[0] == target and np.array_equal(ref[1], g)
        full_ms.append(elapsed)
        j = r % len(names)
        for name in names[j:] + names[:j]:
            # Include generation and conversion in each end-to-end timing.
            begin = perf_counter_ns()
            commands = methods[name]()
            elapsed, result = millis(lambda: gradient(w, train, validation, commands))
            out[name]["totalMs"].append((perf_counter_ns() - begin) / 1e6)
            assert commands == plans[name]
            assert result[0] == target and np.array_equal(result[1], g)
            out[name]["ms"].append(elapsed)
    return dict(
        users=n,
        pythonPlanMs=median(z[0] for z in timings),
        fullMs=full_ms,
        train=sum(weights),
        heldout=len(validation[1]),
        loss=target,
        maxBatch=max(weights),
        directionalError=error,
        methods=out,
    )


if __name__ == "__main__":
    if len(sys.argv) != 5 or sys.argv[3] not in (
        "linear",
        "stream",
        "cached",
        "learned",
    ):
        sys.exit(
            "Usage: python3 -B ratings.py study/ ml-100k.zip linear|stream|cached|learned planner.so"
        )
    if not __debug__:
        sys.exit("This benchmark needs assertions. Run Python without -O.")
    mode = sys.argv[3]
    weighted, binomial = pinned(Path(sys.argv[1]))
    native = native_solver(Path(sys.argv[4]))
    validate_cut_tables(weighted, native)
    full, valid = load(Path(sys.argv[2]))
    result = {
        "mode": mode,
        "numpy": np.__version__,
        "python": platform.python_version(),
        "machine": platform.machine(),
        "runs": {},
    }
    for control in (False, True):
        blocks = []
        for i in range(0, len(full), 128):
            train = full[i : i + 128]
            if control:
                train = [(x[:10], y[:10]) for x, y in train]
            test = valid[i : i + 128]
            build = 0
            if mode == "cached":
                build, (train, test) = millis(
                    lambda: tuple(
                        [(features(x), y) for x, y in part] for part in (train, test)
                    )
                )
            blocks.append(benchmark(train, test, weighted, binomial))
            blocks[-1]["cacheBuildMs"] = build
        runs = result["runs"]["constant10" if control else "actual"] = {
            "blocks": blocks
        }
        runs["pythonPlanMs"] = sum(s["pythonPlanMs"] for s in blocks)
        runs["fullTapeMs"] = median(
            sum(xs) for xs in zip(*(s["fullMs"] for s in blocks))
        )
        runs["cacheBuildMs"] = sum(s["cacheBuildMs"] for s in blocks)
        for name in blocks[0]["methods"]:
            tables = [b["methods"][name] for b in blocks]
            paired = [sum(xs) for xs in zip(*(s["ms"] for s in tables))]
            complete = [sum(xs) for xs in zip(*(s["totalMs"] for s in tables))]
            planning = sum(s["planningMs"] for s in tables)
            runs[name] = dict(
                peak=max(s["peak"] for s in tables),
                visits=sum(s["visits"] for s in tables),
                steps=sum(s["steps"] for s in tables),
                planningMs=planning,
                replayMs=median(paired),
                oneUseMs=median(complete),
                pairedMs=paired,
                totalMs=complete,
            )
    print(json.dumps(result, indent=2, allow_nan=False))
