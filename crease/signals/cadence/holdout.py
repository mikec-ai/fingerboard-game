"""Secondary temporal check. See HOLDOUT.md for the comparison design."""

from collections import deque
import csv
from pathlib import Path
import sys
from zipfile import ZipFile
import numpy as np
from dataset import HASH
from exploratory import ONE, HALF, marginal, mix
from evaluate import kt1


def prior_year(path):
    import hashlib

    with path.open("rb") as f:
        assert hashlib.file_digest(f, "sha256").hexdigest() == HASH
    buf = deque(maxlen=96 * 96)
    with ZipFile(path) as archive, archive.open("LD2011_2014.txt") as rows:
        for line in rows:
            buf.append(line)
            if line.startswith(b'"2014-01-01 00:00:00"'):
                break
    assert buf[-1].startswith(b'"2014-01-01 00:00:00"')
    assert buf[0].startswith(b'"2013-09-27 00:15:00"')
    values = np.stack(
        [np.fromstring(r.split(b";", 1)[1].replace(b",", b"."), sep=";") for r in buf]
    )
    assert values.shape == (9216, 370) and np.isfinite(values).all()
    bit = values[3072:] > np.median(values[:3072], axis=0)
    return bit.T.astype(np.uint8).reshape(-1, 256)


def extra(x):
    # Fair starts in every model, then use the eight-bit prefix as history.
    edges = 2 * x[:, 7:-1] + x[:, 8:]
    ref = 8 + marginal(edges, 4)
    value = -ref - 1
    for lag in range(2, 129):
        start = max(8, lag)
        first = 8 + marginal(edges[:, : start - 8], 4)
        late = edges[:, start - 8 :] + 4 * x[:, start - lag : 256 - lag]
        cost = first + marginal(late, 8)
        value = np.logaddexp2(value, -cost - np.log2(254))
    # Number a context by its most recent bit in the least significant
    # position. Its two children differ only in their highest bit.
    key = np.zeros_like(edges, dtype=np.int32)
    for j in range(9):
        key = 2 * key + x[:, j : j + 248]
    ix = key + 512 * np.arange(len(x))[:, None]
    counts = np.bincount(ix.ravel(), minlength=512 * len(x)).reshape(len(x), 256, 2)
    fixed = []
    for d in range(8, -1, -1):
        bits = ONE[counts.sum(-1)] - HALF[counts].sum(-1)
        fixed.append(-bits.sum(1))
        if d == 8:
            tree = -bits
        else:
            children = tree.reshape(len(x), 2, 2**d).sum(1)
            tree = np.logaddexp2(-bits, children) - 1
        if d > 0:
            counts = counts.reshape(len(x), 2, 2 ** (d - 1), 2).sum(1)
    order = 8 + np.log2(9) - np.logaddexp2.reduce(fixed, axis=0)
    assert np.allclose(-fixed[-2] + 8, ref)
    return np.stack([ref, -value, order, 8 - tree[:, 0]], axis=1) / 256


def main(path, out):
    x = prior_year(path)
    cost = np.concatenate(
        [np.column_stack([kt1(y), mix(y), extra(y)]) for y in np.array_split(x, 12)]
    )
    assert np.isfinite(cost).all()
    group = cost.reshape(370, 24, 6).mean(1)
    idx = np.random.default_rng(20131231).integers(370, size=(2000, 370))
    with (out / "holdout.csv").open("w") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["model", "fair_start", "cost", "excess_vs_mixture", "lo95", "hi95"])
        for i, model in enumerate(
            ["KT1", "lag-context", "KT1", "lag-context", "orders0-8", "tree8"]
        ):
            delta = group[:, i] - group[:, 1 if i < 2 else 3]
            lo, hi = np.quantile(delta[idx].mean(1), [0.025, 0.975])
            row = [
                model,
                1 if i < 2 else 8,
                *[f"{z:.9f}" for z in (group[:, i].mean(), delta.mean(), lo, hi)],
            ]
            w.writerow(row)
            print(*row, flush=True)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions required")
    main(*map(Path, sys.argv[1:]))
