"""Audit latent template overlap without loading test files, scores or model weights.

Run in the pairs environment. Optionally pass the directory of training JSON logs
to check the regenerated training stream hashes against both model families.
"""

from hashlib import shake_256, sha256
import json
from pathlib import Path
import sys

import numpy as np

LAGS = [16, 24, 32, 40, 48, 56, 64]


def generator(key):
    raw = shake_256(key.encode()).digest(16)
    return np.random.default_rng(int.from_bytes(raw, "big"))


def simple(word):
    # Smallest generating block, allowing lengths with a nonminimal period.
    return word[: (word + word).find(word, 1)]


def necklace(word):
    return min(word[i:] + word[:i] for i in range(len(word)))


def training(seed, logs=None):
    gen = generator(f"crease/train/{seed}")
    digest = sha256()
    observed = set()
    for _ in range(1600):
        lengths = gen.choice([*LAGS, 256], size=(32, 1))
        raw = gen.integers(2, size=(32, 256), dtype=np.uint8)
        flip = gen.integers(32, size=(32, 256), dtype=np.uint8) == 0
        frame = np.empty_like(raw)
        for j, (row, length) in enumerate(zip(raw, lengths[:, 0])):
            if length != 256:
                observed.add(simple(row[:length].tobytes()))
            frame[j] = np.resize(row[:length], 256) ^ flip[j]
        digest.update(frame.tobytes())
    if logs is not None:
        print("training", seed, digest.hexdigest())
        for arch in ("gru", "rotary"):
            path = Path(logs) / f"{arch}-{seed}.json"
            assert json.loads(path.read_text())["stream_sha256"] == digest.hexdigest()
    return observed


def test_block(family, i, lags):
    gen = generator(f"crease/pairs/1/{family}/{i}/template")
    if family == "xor":
        a, b = gen.choice(lags, size=2, replace=False)
        u, v = (gen.integers(2, size=p, dtype=np.uint8) for p in (a, b))
        return simple((np.tile(u, b) ^ np.tile(v, a)).tobytes())
    p = gen.choice(lags)
    return simple(gen.integers(2, size=p, dtype=np.uint8).tobytes())


def flags(logs=None):
    """Return {(family, index): (aligned, up_to_rotation)}. Null has no template."""
    blocks = training(41, logs) | training(73, logs)
    orbits = {necklace(w) for w in blocks}
    out = {("null", i): (False, False) for i in range(256)}
    for family, lags in [
        ("seen", LAGS),
        ("switch", LAGS),
        ("interpolation", range(20, 61, 8)),
        ("extrapolation", range(72, 121, 8)),
        ("xor", [17, 19, 23, 29, 31, 37]),
    ]:
        for i in range(256):
            w = test_block(family, i, lags)
            rotated = len(w) <= 64 and necklace(w) in orbits
            out[family, i] = (w in blocks, rotated)
    return out


def main():
    values = flags(sys.argv[1] if len(sys.argv) > 1 else None)
    print("family, aligned repeats, repeats allowing rotations")
    for family in ["seen", "switch", "interpolation", "extrapolation", "xor"]:
        hits = [values[family, i] for i in range(256)]
        print(family, sum(a for a, b in hits), sum(b for a, b in hits))


if __name__ == "__main__":
    main()
