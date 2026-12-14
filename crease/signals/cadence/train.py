"""Train two matched curricula without loading evaluation data."""

import argparse
from pathlib import Path
import sys
import hashlib
import json
import math
import time
import numpy as np
import torch
from torch import nn

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "pairs"))
from models import Predictor, causal

PLAN = "6d19af81e86628b1425d5eca8eb531f9c32cba7418fe847436fc7095928a1c15"
SEEDS = (107, 229, 353, 467)
LAGS = {"A": (16, 32, 64, 40, 55, 71, 88), "B": (16, 32, 64, 39, 56, 72, 87)}
STEPS, BATCH, LENGTH = 1400, 32, 256


def rng(label):
    return np.random.default_rng(
        int.from_bytes(
            hashlib.shake_256(("crease/cadence/v1/" + label).encode()).digest(16), "big"
        )
    )


def batches(seed, regime):
    g = rng(f"train/{seed}")
    periods = np.array([*LAGS[regime], LENGTH])
    pos = np.arange(LENGTH)
    for _ in range(STEPS):
        slots = g.integers(8, size=(BATCH, 1))
        base = g.integers(2, size=(BATCH, LENGTH), dtype=np.uint8)
        noise = g.integers(32, size=base.shape, dtype=np.uint8) == 0
        yield np.take_along_axis(base, pos % periods[slots], axis=1) ^ noise


def network():
    return Predictor("rotary", width=96, layers=4)


def read(path):
    net = network()
    net.load_state_dict(torch.load(path, map_location="cpu", weights_only=True))
    net.eval()
    causal(net, "cpu")
    return net


def verify_plan():
    assert (
        hashlib.sha256(Path(__file__).with_name("PLAN.md").read_bytes()).hexdigest()
        == PLAN
    )
    a, b = map(np.asarray, LAGS.values())
    for f in [lambda x: x, lambda x: x * x, lambda x: x % 2]:
        assert f(a).sum() == f(b).sum()
    assert np.all(abs(a - b) <= 1)


def train(path, seed, regime, device):
    stem = path / f"{regime}-{seed}"
    torch.manual_seed(seed)
    net = network()
    init = hashlib.sha256(
        b"".join(t.detach().numpy().tobytes() for t in net.parameters())
    ).hexdigest()
    net.to(device)
    optim = torch.optim.AdamW(
        net.parameters(), lr=0.0025, betas=(0.9, 0.98), weight_decay=0.01
    )
    digest = hashlib.sha256()
    history = []
    group = []
    start = time.perf_counter()
    for i, y in enumerate(batches(seed, regime), 1):
        digest.update(y.tobytes())
        x = torch.from_numpy(y).to(device)
        lr = 0.0025 * (
            i / 80
            if i <= 80
            else 0.55 + 0.45 * math.cos(math.pi * (i - 80) / (STEPS - 80))
        )
        for p in optim.param_groups:
            p["lr"] = lr
        optim.zero_grad(set_to_none=True)
        loss = nn.functional.binary_cross_entropy_with_logits(net(x), x.float())
        loss.backward()
        nn.utils.clip_grad_norm_(net.parameters(), 1.0, foreach=False)
        optim.step()
        group.append(loss.detach())
        if i % 100 == 0:
            v = float(torch.stack(group).mean()) / math.log(2)
            assert math.isfinite(v)
            group = []
            history.append([i, v])
            print(
                stem.name,
                i,
                round(v, 4),
                round(time.perf_counter() - start, 2),
                flush=True,
            )
    with torch.no_grad():
        ref = net.eval()(x).cpu()
        torch.save(net.cpu().state_dict(), stem.with_suffix(".pt"))
        delta = float((read(stem.with_suffix(".pt"))(x.cpu()) - ref).abs().max())
        assert delta < 0.005, delta
    log = dict(
        seed=seed,
        regime=regime,
        periods=LAGS[regime],
        steps=STEPS,
        bits=STEPS * BATCH * LENGTH,
        parameters=sum(p.numel() for p in net.parameters()),
        device=device,
        torch=str(torch.__version__),
        numpy=str(np.__version__),
        plan=PLAN,
        initial=init,
        stream=digest.hexdigest(),
        cpu_delta=delta,
        loss=history,
    )
    stem.with_suffix(".json").write_text(json.dumps(log, indent=2) + "\n")


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Assertions required")
    p = argparse.ArgumentParser()
    p.add_argument("path", type=Path)
    p.add_argument("--device", choices=["cpu", "mps", "cuda"], default="cpu")
    p.add_argument("--resume", action="store_true")
    args = p.parse_args()
    verify_plan()
    torch.set_num_threads(4)
    args.path.mkdir(exist_ok=True, parents=True)
    for seed in SEEDS:
        for regime in LAGS:
            if args.resume and (args.path / f"{regime}-{seed}.json").exists():
                continue
            train(args.path, seed, regime, args.device)
