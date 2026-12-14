"""Score at frame resets. Store one average per unit, seed and condition."""

import argparse
import csv
import hashlib
import json
import math
from pathlib import Path
import sys
import time
import numpy as np
import torch
import torch.nn.functional as F
from train import read, SEEDS, LAGS, PLAN, verify_plan
from predict import mixture


def kt1(x):
    # Independent Beta(1/2,1/2) transition rows and one fair start.
    ix = (2 * x[:, :-1] + x[:, 1:]).astype(np.int32) + 4 * np.arange(len(x))[:, None]
    counts = np.bincount(ix.ravel(), minlength=len(x) * 4).reshape(-1, 2, 2)
    half = np.array([math.lgamma(i + 0.5) - math.lgamma(0.5) for i in range(257)])
    one = np.array([math.lgamma(i + 1) for i in range(257)])
    code = one[counts.sum(2)].sum(1) - half[counts].sum((1, 2))
    return (code / math.log(2) + 1) / 256


@torch.inference_mode()
def predict(model, x, device):
    model.to(device)
    result = []
    for i in range(0, len(x), 192):
        rows = torch.from_numpy(x[i : i + 192]).to(device)
        logits = model(rows)
        cost = F.binary_cross_entropy_with_logits(
            logits, rows.float(), reduction="none"
        )
        result.append(cost.cpu().double().mean(1).numpy() / np.log(2))
    y = np.concatenate(result)
    assert np.isfinite(y).all()
    return y


def load_corpus(folder):
    manifest = json.loads((folder / "checks.json").read_text())
    with np.load(folder / "frames.npz", allow_pickle=False) as src:
        groups = {k: src[k] for k in src.files}
    for key, x in groups.items():
        d = manifest["groups"][key]
        assert list(x.shape) == d["shape"] and x.shape[-1] == 256
        assert (
            hashlib.sha256(np.packbits(x, axis=-1).tobytes()).hexdigest() == d["hash"]
        )
    return groups, manifest


def write(folder, name, groups, values):
    offset = 0
    with (folder / (name + ".csv")).open("w") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["group", "period", "unit", "cost"])
        for label, x in groups.items():
            n, t, _ = x.shape
            scores = values[offset : offset + n * t].reshape(n, t).mean(1)
            offset += n * t
            for i, v in enumerate(scores):
                w.writerow([*label.split("-"), i + 1, f"{v:.10f}"])
    assert offset == len(values)


def run(args):
    verify_plan()
    torch.set_num_threads(4)
    groups, manifest = load_corpus(args.folder)
    full = np.concatenate([x.reshape(-1, 256) for x in groups.values()])
    unique, idx = np.unique(np.packbits(full, axis=1), axis=0, return_inverse=True)
    idx = idx.reshape(-1)
    raw = np.unpackbits(unique, axis=1)
    assert np.array_equal(raw[idx], full)
    print(len(raw), "distinct evaluation frames out of", len(full), flush=True)
    if not args.baselines_only:
        for seed in SEEDS:
            init = None
            for r in LAGS:
                name = f"{r}-{seed}"
                file = args.model / (name + ".json")
                limit = time.monotonic() + args.wait
                while not file.exists() and time.monotonic() < limit:
                    time.sleep(2)
                meta = json.loads(file.read_text())
                assert (
                    meta["plan"] == PLAN and meta["stream"] == manifest["streams"][name]
                )
                assert meta["parameters"] == 298177 and meta["periods"] == list(LAGS[r])
                assert init in (None, meta["initial"])
                init = meta["initial"]
                if args.resume and (args.folder / (name + ".csv")).exists():
                    continue
                start = time.perf_counter()
                net = read(args.model / (name + ".pt"))
                subset = np.linspace(0, len(raw) - 1, 64, dtype=int)
                cpu = predict(net, raw[subset], "cpu")
                vals = predict(net, raw, args.device)
                diff = np.max(np.abs(vals[subset] - cpu))
                assert diff < 0.0001
                write(args.folder, name, groups, vals[idx])
                print(
                    name,
                    "CPU check",
                    diff,
                    "seconds",
                    round(time.perf_counter() - start, 2),
                    flush=True,
                )
    if not args.models_only:
        write(args.folder, "kt", groups, kt1(raw)[idx])
        lag = (
            np.concatenate(
                [mixture(raw[i : i + 512, None, :])[0] for i in range(0, len(raw), 512)]
            )
            / 256
        )
        write(args.folder, "lag", groups, lag[idx])
        print("Baseline scores complete", flush=True)


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Assertions required")
    p = argparse.ArgumentParser()
    p.add_argument("folder", type=Path)
    p.add_argument("model", type=Path)
    p.add_argument("--device", default="cpu")
    p.add_argument("--wait", type=int, default=0)
    p.add_argument("--resume", action="store_true")
    g = p.add_mutually_exclusive_group()
    g.add_argument("--baselines-only", action="store_true")
    g.add_argument("--models-only", action="store_true")
    run(p.parse_args())
