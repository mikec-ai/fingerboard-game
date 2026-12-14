"""Frozen secondary test. See DOUBLES.md for the intervention and estimand."""

from pathlib import Path
import argparse
import csv
import hashlib
import json
import sys
import numpy as np
import torch

import models
from make_pairs import BITS, rand, twin, validate
from predict import score

PERIODS = (20, 28, 36, 44, 52, 60)
ORIGINAL = (16, 24, 32, 40, 48, 56, 64)
REPLACEMENT = (16, 24, 32, 72, 48, 88, 64)
FREEZE = "507c7fd2c02f5942b77cf68cbec278f2e91beeb0cd92101e6e3f2d095f87dfe4"


def corpus(out, train):
    records = []
    for p in PERIODS:
        family = f"doubles-v1-{p}"
        for i in range(128):
            x = np.resize(
                rand(family, i, "template").integers(2, size=p, dtype=np.uint8), BITS
            )
            x ^= rand(family, i, "noise").integers(32, size=BITS, dtype=np.uint8) == 0
            y = twin(x, rand(family, i, "walk"))
            validate(x, y)
            records.extend([x, y])
    data = np.stack(records)
    packed = np.packbits(data, axis=1)
    assert train.isdisjoint(map(bytes, packed.reshape(-1, 32)))
    assert len(set(map(bytes, packed))) == len(records)
    (out / "doubles.bin").write_bytes(packed.tobytes())
    return data


def results(out, losses):
    # Dimensions: regime, seed, period, independent draw, member.
    assert losses.shape == (2, 2, 6, 128, 2) and np.isfinite(losses).all()
    with (out / "doubles.csv").open("w") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(
            [
                "period",
                "seed",
                "old_source",
                "new_source",
                "change",
                "old_twin",
                "new_twin",
                "old_gap",
                "new_gap",
            ]
        )
        for i, p in enumerate(PERIODS):
            for k, seed in enumerate([*models.SEEDS, "mean"]):
                v = losses[:, :, i, :, :].mean(2)
                b = v[:, k] if k < 2 else v.mean(1)
                (a, c), (d, e) = b
                w.writerow(
                    [p, seed, *(f"{x:.9f}" for x in [a, d, d - a, c, e, c - a, e - d])]
                )
    rng = np.random.default_rng(202612141)
    idx = rng.integers(128, size=(6, 2000, 128))
    delta = losses[1, ..., 0] - losses[0, ..., 0]
    changes = delta.mean(axis=0)
    estimates = changes[np.arange(6)[:, None, None], idx].mean(2)

    def interaction(x):
        return x[:2].mean(0) - x[2:4].mean(0)

    report = {
        "interaction": float(interaction(changes.mean(1))),
        "by_seed": [float(interaction(z.mean(1))) for z in delta],
        "bootstrap95": np.quantile(interaction(estimates), [0.025, 0.975]).tolist(),
        "control_change": float(changes[4:].mean()),
    }
    print(report)
    (out / "interaction.json").write_text(json.dumps(report, indent=2) + "\n")


def run(args):
    assert (
        hashlib.sha256(Path(__file__).with_name("DOUBLES.md").read_bytes()).hexdigest()
        == FREEZE
    )
    torch.set_num_threads(4)
    out = args.folder
    out.mkdir(exist_ok=True, parents=True)
    if args.summarize:
        return results(out, np.load(out / "doubles.npy", allow_pickle=False))
    paths = [args.weights, args.alternate]
    if not args.reuse:
        models.LAGS = REPLACEMENT
        for seed in models.SEEDS:
            models.fit("rotary", seed, models.STEPS, args.alternate, args.device)
    train = set()
    for path, lags in zip(paths, [ORIGINAL, REPLACEMENT]):
        models.LAGS = lags
        for seed in models.SEEDS:
            digest = hashlib.sha256()
            for batch in models.training(seed):
                digest.update(batch.tobytes())
                train.update(map(bytes, np.packbits(batch, axis=1)))
            log = json.loads((path / f"rotary-{seed}.json").read_text())
            assert log["stream_sha256"] == digest.hexdigest()
    models.LAGS = ORIGINAL
    data = corpus(out, train)
    losses = []
    for path in paths:
        for seed in models.SEEDS:
            net = models.load(path, "rotary", seed)
            ref = score(net, "cpu", data[:8], 0)
            cost = score(net, args.device, data, 0)
            assert np.max(abs(ref - cost[:8])) < 1e-4
            losses.append(cost)
    block = np.stack(losses).reshape(2, 2, 6, 128, 2)
    np.save(out / "doubles.npy", block)
    results(out, block)


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Assertions are required")
    parser = argparse.ArgumentParser()
    parser.add_argument("folder", type=Path)
    parser.add_argument("weights", type=Path)
    parser.add_argument("alternate", type=Path)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--reuse", action="store_true")
    parser.add_argument("--summarize", action="store_true")
    run(parser.parse_args())
