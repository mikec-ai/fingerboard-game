"""Train tiny bit predictors without reading any evaluation examples."""

import argparse
import hashlib
import json
import math
from pathlib import Path
import platform
import time

import numpy as np
import torch
from torch import nn
from torch.nn import functional as F

SEEDS = (41, 73)
LAGS = (16, 24, 32, 40, 48, 56, 64)
ARCHS = ("rotary", "gru")
BATCH, WIDTH, LENGTH, STEPS = 32, 64, 256, 1600


def training(seed):
    """Data and initialization use separate domains. Each row gets a new template."""
    key = hashlib.shake_256(f"crease/train/{seed}".encode()).digest(16)
    rng = np.random.default_rng(int.from_bytes(key, "big"))
    pos = np.arange(LENGTH)
    for _ in range(STEPS):
        period = rng.choice((*LAGS, LENGTH), size=(BATCH, 1))
        templates = rng.integers(2, size=(BATCH, LENGTH), dtype=np.uint8)
        noise = rng.integers(32, size=(BATCH, LENGTH), dtype=np.uint8) == 0
        yield np.take_along_axis(templates, pos % period, axis=1) ^ noise


def training_frames(seed):
    for batch in training(seed):
        yield from map(bytes, np.packbits(batch, axis=1))


class Block(nn.Module):
    """Pre-norm rotary attention. Hidden dimensions grouped as 16-wide heads."""

    def __init__(self, width=WIDTH):
        super().__init__()
        if width % 16:
            raise ValueError("Each head needs 16 features")
        self.inorm = nn.LayerNorm(width)
        self.qkv = nn.Linear(width, 3 * width, bias=False)
        self.out = nn.Linear(width, width, bias=False)
        self.ff = nn.Sequential(
            nn.LayerNorm(width),
            nn.Linear(width, 2 * width),
            nn.GELU(),
            nn.Linear(2 * width, width),
        )
        angles = torch.arange(LENGTH)[:, None] * 10000 ** (-torch.arange(8).float() / 8)
        self.register_buffer("cos", angles.cos(), persistent=False)
        self.register_buffer("sin", angles.sin(), persistent=False)

    def rot(self, x):
        a, b = x.chunk(2, dim=-1)
        c, s = self.cos[: x.shape[2]], self.sin[: x.shape[2]]
        return torch.cat((a * c - b * s, a * s + b * c), dim=-1)

    def forward(self, x):
        n, t, width = x.shape
        q, k, v = (
            self.qkv(self.inorm(x))
            .reshape(n, t, 3, width // 16, 16)
            .permute(2, 0, 3, 1, 4)
            .unbind(0)
        )
        h = F.scaled_dot_product_attention(self.rot(q), self.rot(k), v, is_causal=True)
        x = x + self.out(h.transpose(1, 2).reshape(n, t, width))
        return x + self.ff(x)


class Predictor(nn.Module):
    def __init__(self, arch, width=WIDTH, layers=2):
        super().__init__()
        self.emb = nn.Embedding(3, width)
        self.arch = arch
        self.core = (
            nn.Sequential(*(Block(width) for _ in range(layers)))
            if arch == "rotary"
            else nn.GRU(width, width, num_layers=layers, batch_first=True)
        )
        self.head = nn.Sequential(nn.LayerNorm(width), nn.Linear(width, 1))

    def forward(self, y):
        # The input at time t is the previous bit, or BOS=2 at the beginning.
        x = F.pad(y[:, :-1].long(), (1, 0), value=2)
        h = self.core(self.emb(x))
        if self.arch == "gru":
            h = h[0]
        return self.head(h).squeeze(-1)


@torch.no_grad()
def causal(model, device):
    x = torch.tensor(
        np.random.default_rng(11).integers(2, size=(2, LENGTH)),
        dtype=torch.long,
        device=device,
    )
    z = model(x)
    for j in (0, 1, 47, 128, 255):
        alt = x.clone()
        alt[:, j:] = 1 - alt[:, j:]
        assert torch.equal(z[:, : j + 1], model(alt)[:, : j + 1]), j


def load(path, arch, seed):
    model = Predictor(arch)
    model.load_state_dict(
        torch.load(path / f"{arch}-{seed}.pt", map_location="cpu", weights_only=True)
    )
    model.eval()
    causal(model, "cpu")
    return model


def fit(arch, seed, steps, path, device):
    torch.manual_seed(seed)
    model = Predictor(arch).to(device)
    opt = torch.optim.AdamW(
        model.parameters(), lr=0.003, betas=(0.9, 0.98), weight_decay=0.01
    )

    def sync():
        if device == "mps":
            torch.mps.synchronize()

    t = time.perf_counter()
    seen = hashlib.sha256()
    losses = []
    log = []
    for i, frame in enumerate(training(seed), 1):
        seen.update(frame.tobytes())
        lr = 0.003 * (
            i / 80
            if i <= 80
            else 0.1 + 0.45 * (1 + math.cos(math.pi * (i - 80) / (STEPS - 80)))
        )
        for p in opt.param_groups:
            p["lr"] = lr
        y = torch.from_numpy(frame).to(device)
        opt.zero_grad(set_to_none=True)
        loss = F.binary_cross_entropy_with_logits(model(y), y.float())
        loss.backward()
        nn.utils.clip_grad_norm_(model.parameters(), 1.0, foreach=False)
        opt.step()
        losses.append(loss.detach())
        if i % 100 == 0 or i == steps:
            value = float(torch.stack(losses).mean()) / math.log(2)
            sync()
            seconds = time.perf_counter() - t
            print(arch, device, seed, i, round(value, 5), round(seconds, 2), flush=True)
            assert math.isfinite(value)
            log.append([i, value])
            losses.clear()
        if i == steps:
            break
    if steps != STEPS:
        return
    path.mkdir(parents=True, exist_ok=True)
    with torch.no_grad():
        pred = model(y).cpu()
    torch.save(model.cpu().state_dict(), path / f"{arch}-{seed}.pt")
    reloaded = load(path, arch, seed)
    error = float((pred - reloaded(y.cpu()).detach()).abs().max())
    assert error < 0.003, error
    report = dict(
        arch=arch,
        seed=seed,
        steps=steps,
        examples=steps * BATCH,
        bits=steps * BATCH * LENGTH,
        parameters=sum(p.numel() for p in model.parameters()),
        seconds=seconds,
        device=device,
        torch=str(torch.__version__),
        numpy=np.__version__,
        python=platform.python_version(),
        stream_sha256=seen.hexdigest(),
        reload_max_logit_error=error,
        training_log=log,
    )
    (path / f"{arch}-{seed}.json").write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("path", type=Path)
    parser.add_argument("--arch", choices=ARCHS, nargs="+", default=ARCHS)
    parser.add_argument("--seeds", nargs="+", type=int, default=SEEDS)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--steps", type=int, default=STEPS)
    parser.add_argument("--threads", type=int, default=5)
    args = parser.parse_args()
    torch.set_num_threads(args.threads)
    for arch in args.arch:
        for seed in args.seeds:
            fit(arch, seed, args.steps, args.path, args.device)
