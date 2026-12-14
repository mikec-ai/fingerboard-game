"""Build fresh synthetic tests and paired native / permuted daily demand views."""

from collections import deque
from datetime import datetime, timedelta
import hashlib
from pathlib import Path
from zipfile import ZipFile
import numpy as np
from train import rng, LAGS, SEEDS, batches, verify_plan

URL = (
    "https://archive.ics.uci.edu/static/public/321/electricityloaddiagrams20112014.zip"
)
HASH = "f6c4d0e0df12ecdb9ea008dd6eef3518adb52c559d04a9bac2e1b81dcfc8d4e1"
PERIODS = (20, 28, 36, 44, 52, 60)


def frame_corpus(path):
    verify_plan()
    results = {}
    for p in (*PERIODS, 0):
        letters = rng(f"test/{p}/letters").integers(
            2, size=(128, p or 8192), dtype=np.uint8
        )
        y = letters[:, np.arange(8192) % (p or 8192)]
        if p:
            y ^= rng(f"test/{p}/flips").integers(32, size=y.shape, dtype=np.uint8) == 0
        results[f"synthetic-{p}"] = y.reshape(128, 32, 256)
    with path.open("rb") as f:
        assert hashlib.file_digest(f, "sha256").hexdigest() == HASH
    with ZipFile(path) as archive, archive.open("LD2011_2014.txt") as f:
        header = next(f)
        assert header.count(b";") == 370
        tail = deque(f, maxlen=96 * 96)
    raw = np.empty((96 * 96, 370), np.float64)
    t0 = datetime.strptime(tail[0][1:20].decode(), "%Y-%m-%d %H:%M:%S")
    assert t0.hour == 0 and t0.minute == 15
    for i, line in enumerate(tail):
        stamp, x = line.split(b";", 1)
        assert stamp.decode() == (t0 + timedelta(minutes=15 * i)).strftime(
            '"%Y-%m-%d %H:%M:%S"'
        )
        raw[i] = np.fromstring(x.decode().replace(",", "."), dtype=np.float64, sep=";")
    assert np.isfinite(raw).all() and len(tail) == len(raw)
    print(
        "Meter range",
        t0,
        stamp,
        "first 3072 readings used for threshold only",
        flush=True,
    )
    q = np.median(raw[: 32 * 96], axis=0)
    y = (raw[32 * 96 :] > q).astype(np.uint8).reshape(64, 96, 370)
    g = rng("permute")
    perm = np.stack([day[g.permutation(96)] for day in y])
    assert np.array_equal(perm.sum(1), y.sum(1))
    for name, v in [("meter", y), ("permuted", perm)]:
        for p in (*PERIODS, 96):
            cols = (2 * np.arange(p) + 1) * 96 // (2 * p)
            assert len(set(cols)) == p and (
                p != 96 or np.array_equal(cols, np.arange(96))
            )
            results[f"{name}-{p}"] = (
                v[:, cols, :].transpose(2, 0, 1).reshape(370, -1, 256).copy()
            )
    return results


def stream_checks():
    train = set()
    streams = {}
    for seed in SEEDS:
        for r in LAGS:
            h = hashlib.sha256()
            for x in batches(seed, r):
                h.update(x.tobytes())
                train.update(map(bytes, np.packbits(x, axis=1)))
            streams[f"{r}-{seed}"] = h.hexdigest()
    print("Distinct training frames across 8 curricula", len(train), flush=True)
    return train, streams


def prepare(source, out):
    groups = frame_corpus(source)
    train, streams = stream_checks()
    import json

    counts = {}
    for name, x in groups.items():
        packed = np.packbits(x.reshape(-1, 256), axis=1)
        overlap = sum(row in train for row in map(bytes, packed))
        counts[name] = dict(
            shape=x.shape,
            hash=hashlib.sha256(packed.tobytes()).hexdigest(),
            training_matches=overlap,
            constant=int((x.min((1, 2)) == x.max((1, 2))).sum()),
        )
    out.mkdir(parents=True, exist_ok=True)
    (out / "checks.json").write_text(
        json.dumps(dict(groups=counts, streams=streams), indent=2) + "\n"
    )
    print(
        "Total matches to training",
        sum(v["training_matches"] for v in counts.values()),
        flush=True,
    )
    np.savez_compressed(out / "frames.npz", **groups)


if __name__ == "__main__":
    import sys

    if not __debug__:
        raise SystemExit("Assertions required")
    prepare(*map(Path, sys.argv[1:]))
