"""Post hoc comparison after inspecting the first seed pairs. Keep separate from PLAN.

At frame start give half the probability to KT1 and share the rest equally
between lags 2..128. A lag-d component codes its first d bits with KT1, then
uses four new KT rows indexed by the last bit and the bit d places back.
All counts restart at frame boundaries. No period metadata. The mixture
costs at most one extra bit per frame over KT1. Losses exclude model cost.
"""

import csv
import math
from pathlib import Path
import sys
import numpy as np
from evaluate import kt1, load_corpus

HALF = np.array(
    [(math.lgamma(i + 0.5) - math.lgamma(0.5)) / math.log(2) for i in range(257)]
)
ONE = np.array([math.lgamma(i + 1) / math.log(2) for i in range(257)])


def marginal(code, n):
    rows = len(code)
    ix = np.arange(rows, dtype=np.int32)[:, None] * n + code
    counts = np.bincount(ix.ravel(), minlength=n * rows).reshape(rows, n // 2, 2)
    return ONE[counts.sum(-1)].sum(1) - HALF[counts].sum((1, 2))


def model(x, lag):
    past = 2 * x[:, :-1] + x[:, 1:]
    prefix = 1 + marginal(past[:, : lag - 1], 4)
    return prefix + marginal(past[:, lag - 1 :] + 4 * x[:, :-lag], 8)


def slow(row, d):
    table = np.zeros((6, 2))
    cost = 1
    for t in range(1, len(row)):
        key = row[t - 1] + (0 if t < d else 2 + 2 * row[t - d])
        cost += math.log2((table[key].sum() + 1) / (table[key, row[t]] + 0.5))
        table[key, row[t]] += 1
    return cost


def mix(x):
    prior = kt1(x) * 256
    p = -prior - 1
    for d in range(2, 129):
        v = model(x, d)
        p = np.logaddexp2(p, -v - math.log2(254))
    assert np.all(-p <= prior + 1 + 1e-10)
    return -p / 256


def main(folder):
    groups, _ = load_corpus(folder)
    table = []
    for name, x in groups.items():
        raw = x.reshape(-1, 256)
        for d in (2, 20, 88, 128):
            assert abs(model(raw[:1], d)[0] - slow(raw[0], d)) < 1e-8
        scores = np.concatenate(
            [mix(raw[i : i + 1024]) for i in range(0, len(raw), 1024)]
        )
        simple = kt1(raw)
        delta = (simple - scores).reshape(len(x), -1).mean(1)
        row = [
            *name.split("-"),
            *(
                f"{a:.9f}"
                for a in (
                    simple.mean(),
                    scores.mean(),
                    delta.mean(),
                    np.mean(delta > 0),
                )
            ),
        ]
        table.append(row)
        print(*row, flush=True)
    with (folder / "exploratory.csv").open("w") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["group", "period", "kt", "mixture", "advantage", "win"])
        w.writerows(table)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions required")
    main(Path(sys.argv[1]))
