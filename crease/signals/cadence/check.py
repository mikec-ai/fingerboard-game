"""Rebuild reported summaries. With the extracted artifact, test live checkpoints."""

import csv
import hashlib
import json
import math
from pathlib import Path
import sys
import tempfile
import numpy as np
from results import analyze, SEEDS

HERE = Path(__file__).resolve().parent


def verify(folder, index):
    for entry in (HERE / index).read_text().splitlines():
        digest, path = entry.split()
        assert hashlib.sha256((folder / path).read_bytes()).hexdigest() == digest, path


def direct(row, start, d):
    # Slow sequential posterior probabilities, conditioning only on past bits.
    rows = {}
    v = start
    for i in range(start, len(row)):
        key = (row[i - 1], row[i - d] if d and i >= d else -1)
        hist = rows.setdefault(key, [0.5, 0.5])
        v += math.log2(sum(hist) / hist[row[i]])
        hist[row[i]] += 1
    return v


def controls():
    from train import verify_plan
    from holdout import extra
    from exploratory import mix
    from evaluate import kt1

    verify_plan()
    checks = json.loads((HERE / "reference/checks.json").read_text())
    assert sum(math.prod(e["shape"][:2]) for e in checks["groups"].values()) == 90832
    assert not any(e["training_matches"] for e in checks["groups"].values())
    for seed in SEEDS:
        logs = []
        for label in "AB":
            tag = f"{label}-{seed}"
            log = json.loads((HERE / f"reference/{tag}.json").read_text())
            assert log["stream"] == checks["streams"][tag] and log["steps"] == 1400
            assert log["parameters"] == 298177 and len(log["loss"]) == 14
            logs.append(log)
        assert logs[0]["initial"] == logs[1]["initial"]
    x = np.random.default_rng(17).integers(2, size=(8, 256), dtype=np.uint8)
    x[0] = 0
    x[1] = np.arange(256) % 2
    x[2] = np.resize(x[2, :47], 256)
    for start, kt, lag in [(1, kt1(x), mix(x)), (8, *extra(x)[:, :2].T)]:
        for row, v, w in zip(x, kt, lag):
            base = direct(row, start, None)
            score = (
                2 ** (-base) / 2
                + sum(2 ** (-direct(row, start, d)) for d in range(2, 129)) / 254
            )
            assert (
                abs(base / 256 - v) < 1e-10 and abs(-math.log2(score) / 256 - w) < 1e-10
            )
    with tempfile.TemporaryDirectory() as tmp:
        analyze(HERE / "reference", Path(tmp))
        for file in ("levels.csv", "contrast.csv"):
            assert (Path(tmp) / file).read_bytes() == (HERE / file).read_bytes()
    print(
        "Training metadata, direct causal baselines, main tables and intervals passed."
    )


def sample(source, archive):
    # Score whole independent units on CPU, without deduplication or reordering.
    from train import read
    import torch
    from dataset import frame_corpus

    torch.set_num_threads(4)
    verify(archive, "weights.sha256")
    x = frame_corpus(source)
    ids = [
        ("meter", 96, 247),
        ("permuted", 20, 172),
        ("synthetic", 36, 18),
        ("meter", 44, 80),
    ]
    highest = 0
    with torch.no_grad():
        for seed in SEEDS:
            for label in "AB":
                tag = f"{label}-{seed}"
                net = read(archive / "model" / f"{tag}.pt")
                with (HERE / "reference" / f"{tag}.csv").open() as f:
                    values = {
                        (r["group"], int(r["period"]), int(r["unit"])): float(r["cost"])
                        for r in csv.DictReader(f)
                    }
                for g, p, i in ids:
                    row = torch.from_numpy(x[f"{g}-{p}"][i - 1])
                    z = net(row).double().numpy()
                    v = np.logaddexp(
                        0, z * (1 - 2 * row.numpy().astype(float))
                    ).mean() / np.log(2)
                    highest = max(abs(values[g, p, i] - v), highest)
    print("32 complete CPU score comparisons, max error", highest)
    assert highest < 1e-5


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions required")
    verify(HERE, "reference.sha256")
    controls()
    if len(sys.argv) > 1:
        sample(*map(Path, sys.argv[1:]))
