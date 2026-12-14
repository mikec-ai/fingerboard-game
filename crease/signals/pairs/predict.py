"""All scores use data only. Features are evaluated before joining the answer key."""

import argparse
from pathlib import Path
import sys
import time

import numpy as np
import torch
from torch.nn import functional as F

from models import ARCHS, SEEDS, LAGS, load

BITS = 8192
LENGTH = 256


def entropy(xs):
    # Empirical best fixed transitions across all complete contexts in one file.
    # Charge the first eight bits per frame at the fair rate.
    m, f, t = xs.shape
    codes = np.zeros((m, f, t - 8), np.int32)
    for k in range(9):
        codes = codes * 2 + xs[:, :, k : k + t - 8]
    codes += 512 * np.arange(m, dtype=np.int32)[:, None, None]
    counts = np.bincount(codes.ravel(), minlength=m * 512).reshape(m, 256, 2)
    total = counts.sum(-1)

    def term(a):
        return a * np.log2(np.maximum(1, a))

    return term(total).sum(1) - term(counts).sum((1, 2)) + 8 * f


def mixture(xs):
    # Log probability of a causal product mixture. FFT counts equal/mismatching
    # pairs at every lag in parallel. Fresh, uniform prior for each frame.
    m, f, t = xs.shape
    signal = 2.0 * xs - 1.0
    freq = np.fft.rfft(signal, n=2 * t, axis=-1)
    corr = np.rint(np.fft.irfft(freq * freq.conj(), n=2 * t, axis=-1)[:, :, 1:129])
    lag = np.arange(1, 129)
    bad = ((t - lag) - corr) / 2
    lp = -lag + (t - lag - bad) * np.log2(15 / 16) - 4 * bad
    logp = np.concatenate((np.full((m, f, 1), -t), lp), axis=-1)

    def marginal(x):
        return (np.log2(x.shape[-1]) - np.logaddexp2.reduce(x, axis=-1)).sum(1)

    return marginal(logp), marginal(logp[:, :, (0, *LAGS)])


def elementary(data):
    rows = []
    for start in range(0, len(data), 32):
        y = data[start : start + 32]
        frames = y.reshape(len(y), -1, LENGTH)
        shifted = y[:, 128:-128].reshape(len(y), -1, LENGTH)
        m, r = mixture(frames)
        a, b = mixture(shifted)
        rows.append(
            np.stack(
                [
                    entropy(y[:, None, :]),
                    entropy(frames),
                    entropy(shifted) + 256,
                    m,
                    r,
                    a + 256,
                    b + 256,
                ],
                1,
            )
        )
    table = np.concatenate(rows) / BITS
    assert np.array_equal(table[::2, 0], table[1::2, 0])
    return [
        "fit8",
        "frame8",
        "frame8_shift",
        "lag128",
        "lag7",
        "lag128_shift",
        "lag7_shift",
    ], table


@torch.no_grad()
def score(model, device, data, shift):
    model.to(device)
    costs = []
    for start in range(0, len(data), 8):
        x = data[start : start + 8, shift : BITS - shift]
        y = torch.from_numpy(x.copy()).reshape(-1, LENGTH).to(device)
        z = model(y)
        loss = F.binary_cross_entropy_with_logits(z, y.float(), reduction="none")
        # Accumulate on CPU using doubles. Both uncovered edges cost one bit per bit.
        costs.append(
            (
                loss.cpu().double().reshape(len(x), -1).sum(1).numpy() / np.log(2)
                + 2 * shift
            )
            / BITS
        )
    return np.concatenate(costs)


def main(args):
    torch.set_num_threads(args.threads)
    data = np.unpackbits(
        np.frombuffer((args.folder / "pairs.bin").read_bytes(), dtype=np.uint8)
    ).reshape(-1, BITS)
    assert data.shape == (3072, BITS)
    if not args.arch:
        names, values = elementary(data)
        np.savetxt(
            args.folder / "elementary.csv",
            values,
            header=",".join(names),
            fmt="%.12f",
            delimiter=",",
            comments="",
        )
        return
    for seed in SEEDS:
        t = time.perf_counter()
        model = load(args.weights, args.arch, seed)
        name = f"{args.arch}-{seed}"
        reference = score(model, "cpu", data[:8], 0)
        original = score(model, args.device, data, 0)
        dr = np.max(abs(reference - original[:8]))
        assert dr < 1e-4 and np.isfinite(original).all(), dr
        alt = score(model, args.device, data, 128)
        assert np.isfinite(alt).all()
        np.savetxt(
            args.folder / (name + ".csv"),
            np.stack([original, alt], 1),
            header=name + "," + name + "_shift",
            fmt="%.12f",
            delimiter=",",
            comments="",
        )
        print(
            name,
            args.device,
            "max check delta",
            dr,
            "seconds",
            round(time.perf_counter() - t, 2),
            flush=True,
        )


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Assertions are required")
    parser = argparse.ArgumentParser()
    parser.add_argument("folder", type=Path)
    parser.add_argument("--weights", type=Path)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--threads", type=int, default=4)
    parser.add_argument("--arch", choices=ARCHS)
    main(parser.parse_args())
