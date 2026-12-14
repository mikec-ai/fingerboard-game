"""Independent measurements on the frozen corpus. Usage as in reproduce.sh."""

import csv
from math import log2, fsum
from pathlib import Path
from runpy import run_path
import sys

import numpy as np

from analyze import assemble
from models import training_frames


def direct(frame, lags):
    # Time-domain posterior updates in ordinary probability space.
    total = 0
    for row in frame:
        p = 2.0**-256
        for d in lags:
            z = np.count_nonzero(row[d:] != row[:-d])
            p += (2.0**-d) * ((1 / 16) ** int(z)) * ((15 / 16) ** (256 - d - int(z)))
        total += log2(1 + len(lags)) - log2(p)
    return total


def check(folder, weights):
    rows, costs = assemble(folder, weights)
    data = np.frombuffer((folder / "pairs.bin").read_bytes(), np.uint8).reshape(
        3072, 1024
    )
    assert len(set(map(bytes, data))) == 3072
    train = set(training_frames(41)) | set(training_frames(73))
    assert len(train) == 102400
    for start in (0, 16):
        frames = data[:, start : 1024 - start].reshape(-1, 32)
        assert train.isdisjoint(map(bytes, frames))
    print("Verified 102,400 distinct training frames vs 193,536 test positions.")
    x = np.unpackbits(data, axis=1)
    assert np.all(x[::2, :8] == x[1::2, :8]) and np.all(x[::2, -8:] == x[1::2, -8:])
    for i in range(0, len(x), 2):
        assert rows[i // 2]["distance"] == str(np.sum(x[i] != x[i + 1]))

        # Group adjacent bytes of the bit stream into 9-bit words by
        # dot product. Equal final suffixes then give all lower orders.
        def hist(y):
            v = np.lib.stride_tricks.sliding_window_view(y, 9) @ (1 << np.arange(9))
            return np.bincount(v, minlength=512)

        h = hist(x[i])
        assert np.array_equal(h, hist(x[i + 1]))

        def t(counts):
            return fsum(j * log2(j) for j in counts if j)

        logloss = 8 + t(h[:256] + h[256:]) - t(h)
        assert abs(logloss / 8192 - costs["fit8"][i]) < 1e-11
    for i in range(0, len(x), 127):
        for shift, suffix in [(0, ""), (128, "_shift")]:
            a = x[i, shift : 8192 - shift].reshape(-1, 256)
            for name, lags in [("lag128", range(1, 129)), ("lag7", range(16, 65, 8))]:
                result = (direct(a, lags) + 2 * shift) / 8192
                assert abs(result - costs[name + suffix][i]) < 1e-11
    print("Full histogram, fixed order and 100 time-domain mixture checks passed.")
    flags = run_path(str(Path(__file__).resolve().parents[1] / "referee-templates.py"))[
        "flags"
    ](weights)
    with (folder / "sensitivity.csv").open("w") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow("family,subset,model,n,source,twin,gap".split(","))
        for family in (
            "seen",
            "interpolation",
            "extrapolation",
            "switch",
            "xor",
            "null",
        ):
            indices = [i for i, r in enumerate(rows) if r["family"] == family]
            overlap = np.array([flags[family, int(rows[i]["index"])] for i in indices])
            print(family, "aligned / up to rotation", overlap.sum(0))
            groups = {"no_rotation_match": np.array(indices)[~overlap[:, 1]]}
            if family in ("seen", "interpolation", "extrapolation", "switch"):
                for p in sorted({int(rows[i]["period"]) for i in indices}):
                    groups[f"period_{p}"] = [
                        i for i in indices if int(rows[i]["period"]) == p
                    ]
            for label, ids in groups.items():
                a = np.array([2 * i + int(rows[i]["source_side"]) for i in ids])
                for name in ("rotary", "gru", "lag128", "lag7", "frame8", "apc1"):
                    s = costs[name][a].mean()
                    b = costs[name][a ^ 1].mean()
                    w.writerow(
                        [
                            family,
                            label,
                            name,
                            len(ids),
                            f"{s:.9f}",
                            f"{b:.9f}",
                            f"{b - s:.9f}",
                        ]
                    )


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required")
    check(*map(Path, sys.argv[1:]))
