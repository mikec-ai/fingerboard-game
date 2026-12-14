"""A blinded, paired bit corpus. Every eight-bit history has the same exits."""

from pathlib import Path
import csv
from hashlib import sha256, shake_256
import sys

import numpy as np
from models import LAGS, SEEDS, training_frames

FAMILIES = ("seen", "interpolation", "extrapolation", "switch", "xor", "null")
BITS = 8192
PAIRS = 256


def rand(family, i, purpose):
    key = f"crease/pairs/1/{family}/{i}/{purpose}".encode()
    return np.random.default_rng(int.from_bytes(shake_256(key).digest(16), "big"))


def source(family, i):
    g = rand(family, i, "template")

    def tile(p):
        return np.resize(g.integers(0, 2, int(p), dtype=np.uint8), BITS)

    if family == "null":
        return tile(BITS), "fair"
    if family == "xor":
        a, b = g.choice([17, 19, 23, 29, 31, 37], size=2, replace=False)
        result = tile(a) ^ tile(b)
        param = f"{a}+{b}"
    else:
        lags = {
            "seen": LAGS,
            "switch": LAGS,
            "interpolation": range(20, 61, 8),
            "extrapolation": range(72, 121, 8),
        }
        p = int(g.choice(lags[family]))
        result = tile(p)
        param = str(p)
        if family == "switch":
            result ^= np.repeat(g.integers(2, size=1 + BITS // p, dtype=np.uint8), p)[
                :BITS
            ]
    result ^= rand(family, i, "noise").integers(32, size=BITS, dtype=np.uint8) == 0
    return result, param


def twin(x, g, steps=96):
    # Each state represents an entire eight-bit window. Rearrange excursions
    # between successive visits to one vertex, retaining the last endpoint.
    states = np.packbits(np.lib.stride_tricks.sliding_window_view(x, 8), axis=1).ravel()
    high = np.flatnonzero(np.bincount(states, minlength=256) >= 3)
    assert len(high)
    for vertex in g.choice(high, size=steps):
        at = np.flatnonzero(states == vertex)
        segments = [states[a + 1 : b + 1] for a, b in zip(at, at[1:])]
        states[at[0] + 1 : at[-1] + 1] = np.concatenate(
            [segments[j] for j in g.permutation(len(segments))]
        )
    assert np.array_equal(states[1:] >> 1, states[:-1] & 127)
    return np.r_[x[:8], states[1:] & 1]


def validate(x, y):
    assert len(x) == len(y) == BITS and set(np.unique(np.r_[x, y])) <= {0, 1}
    assert np.array_equal(x[:8], y[:8]) and np.array_equal(x[-8:], y[-8:])
    # Independent recurrence from bits, no vertex representation.
    sx = np.zeros(BITS, np.int32)
    sy = sx.copy()
    for k in range(1, 10):
        n = BITS - k + 1
        sx[:n] = 2 * sx[:n] + x[k - 1 :]
        sy[:n] = 2 * sy[:n] + y[k - 1 :]
        assert np.array_equal(np.bincount(sx[:n]), np.bincount(sy[:n]))


def main(out):
    frames = set()
    for seed in SEEDS:
        frames.update(training_frames(seed))
    rows = []
    files = set()
    encoded = []
    exact = overlap = 0
    for family in FAMILIES:
        for i in range(PAIRS):
            x, p = source(family, i)
            y = twin(x, rand(family, i, "walk"))
            validate(x, y)
            bit = int(rand(family, i, "side").integers(2))
            pair = [np.packbits(t).tobytes() for t in (x, y)]
            exact += int(pair[0] == pair[1])
            for b in pair:
                overlap += sum(
                    b[j : j + 32] in frames for j in range(0, len(b) - 31, 16)
                )
            ab = pair[bit:] + pair[:bit]
            assert files.isdisjoint(pair)
            files.update(pair)
            encoded.append(b"".join(ab))
            rows.append(
                [
                    family,
                    i,
                    p,
                    bit,
                    int((x != y).sum()),
                    *[sha256(b).hexdigest() for b in ab],
                ]
            )
        print(family, len(rows), "verified", flush=True)
    order = rand("all", 0, "order").permutation(len(rows))
    out.mkdir(parents=True, exist_ok=True)
    blob = b"".join(encoded[i] for i in order)
    (out / "pairs.bin").write_bytes(blob)
    with (out / "key.csv").open("w") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(
            [
                "pair",
                "family",
                "index",
                "period",
                "source_side",
                "distance",
                "sha256A",
                "sha256B",
            ]
        )
        w.writerows([[j, *rows[i]] for j, i in enumerate(order)])
    print(
        "Identical pairs:",
        exact,
        "training frame matches:",
        overlap,
        "unique test files:",
        len(files),
        "training frames:",
        len(frames),
        "archive",
        sha256(blob).hexdigest(),
    )
    assert overlap == 0


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required")
    main(Path(sys.argv[1]))
