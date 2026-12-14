"""Frozen paired analysis on per-client and per-file scores, using NumPy only."""

import csv
from pathlib import Path
import sys
import numpy as np

SEEDS = (107, 229, 353, 467)
TREATMENT = (20, 28, 36, 44)
DIRECTION = np.array([1, -1, -1, 1])
EXPERIMENTS = ("synthetic", "meter", "permuted")
PERIODS = (20, 28, 36, 44, 52, 60)
METHODS = [f"{r}-{seed}" for r in "AB" for seed in SEEDS] + ["kt", "lag"]


def load(folder):
    expected = [
        (g, p, i)
        for g in EXPERIMENTS
        for p in (*PERIODS, 0 if g == "synthetic" else 96)
        for i in range(1, (128 if g == "synthetic" else 370) + 1)
    ]
    rows = []
    for label in METHODS:
        with (folder / (label + ".csv")).open() as f:
            reader = csv.reader(f)
            assert next(reader) == ["group", "period", "unit", "cost"]
            sample = list(reader)
        assert [(g, int(p), int(i)) for g, p, i, v in sample] == expected
        rows.append([float(r[3]) for r in sample])
    mat = np.array(rows)
    assert np.all(np.isfinite(mat)) and mat.min() > 0
    return {
        g: mat[:, [i for i, row in enumerate(expected) if row[0] == g]].reshape(
            len(METHODS), 7, -1
        )
        for g in EXPERIMENTS
    }


def stats(group, x, idx):
    a = x[:4]
    b = x[4:8]
    diff = b - a
    # The index matrix is common across all evaluation periods for meters.
    # Synthetic files are independent across periods, sampled separately.
    boots = np.stack([v[i].mean(1) for v, i in zip(diff.mean(0), idx)])
    d = (diff[:, :4, :] * DIRECTION[None, :, None]).mean((1, 2)) * 2
    boot = (boots[:4] * DIRECTION[:, None]).mean(0) * 2
    a_exp = np.array([0, 4, 4, 0])
    true = x[a_exp[:, None] + np.arange(4), np.arange(4)[:, None]].mean(1)
    false = x[(4 - a_exp)[:, None] + np.arange(4), np.arange(4)[:, None]].mean(1)
    assert np.isclose(d.mean(), 2 * (false.mean() - true.mean()))
    advantages = (x[-2:, :4] - true).mean((1, 2))
    out = []
    for i, p in enumerate((*PERIODS, 0 if group == "synthetic" else 96)):
        row = [group, p, x.shape[-1]]
        vals = [
            a[:, i].mean(),
            b[:, i].mean(),
            diff[:, i].mean(),
            *np.quantile(boots[i], [0.025, 0.975]),
            x[-2, i].mean(),
            x[-1, i].mean(),
            *x[:8, i].mean(1),
        ]
        out.append(row + [f"{v:.9f}" for v in vals])
    return out, d, boot, (true.mean(), false.mean(), *advantages)


def analyze(folder, out):
    x = load(folder)
    rng = np.random.default_rng(1412202601)
    cli = np.tile(rng.integers(370, size=(1, 2000, 370)), (7, 1, 1))
    syn = rng.integers(128, size=(7, 2000, 128))
    out.mkdir(parents=True, exist_ok=True)
    results = {}
    with (out / "levels.csv").open("w") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(
            [
                "group",
                "period",
                "units",
                "A",
                "B",
                "BminusA",
                "lo95",
                "hi95",
                "kt",
                "lag128",
                *METHODS[:8],
            ]
        )
        for g in EXPERIMENTS:
            rows, d, boot, comp = stats(g, x[g], syn if g == "synthetic" else cli)
            w.writerows(rows)
            results[g] = d, boot, comp
    results["meter-minus-permuted"] = tuple(
        a - b for a, b in zip(results["meter"][:2], results["permuted"][:2])
    ) + ((),)
    with (out / "contrast.csv").open("w") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(
            [
                "group",
                "interaction",
                "low95",
                "high95",
                "meanAdvantage",
                *[str(s) for s in SEEDS],
                "exposed",
                "unexposed",
                "ktMinusExposed",
                "lagMinusExposed",
            ]
        )
        for g, (d, boot, comp) in results.items():
            vals = [
                d.mean(),
                *np.quantile(boot, [0.025, 0.975]),
                d.mean() / 2,
                *d,
                *comp,
            ]
            row = [g] + [f"{v:.9f}" for v in vals] + ([""] * 4 if not comp else [])
            print(*row)
            w.writerow(row)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions required")
    analyze(*map(Path, sys.argv[1:]))
