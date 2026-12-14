"""Join outcomes only after scoring. Paired sample unit = one independently drawn file pair."""

import csv
from hashlib import sha256
import json
from pathlib import Path
import sys

import numpy as np

FAMILIES = ("seen", "interpolation", "extrapolation", "switch", "xor", "null")
SEEDS = (41, 73)
HASH = "696a46829f89295708abb2d0a25e743dc9589b2a9c84f7a922433939e2d77b47"
FREEZE = "d1931d1b20b28d83881495876ae3274144f741f05e93cec286ee6b369b789185"
KEY = "a40df0e05ee5ec88a95146de21616b88bbb774425455cd962a39133ed0bd6f5a"


def assemble(folder, weights):
    assert (
        sha256(Path(__file__).with_name("PROTOCOL.md").read_bytes()).hexdigest()
        == FREEZE
    )
    data = (folder / "pairs.bin").read_bytes()
    assert sha256(data).hexdigest() == HASH
    assert sha256((folder / "key.csv").read_bytes()).hexdigest() == KEY
    with (folder / "key.csv").open() as f:
        key = list(csv.DictReader(f))
    assert len(key) == 1536
    assert {(r["family"], int(r["index"])) for r in key} == {
        (family, i) for family in FAMILIES for i in range(256)
    }
    for i, r in enumerate(key):
        assert int(r["pair"]) == i and r["source_side"] in ("0", "1")
        for j, side in enumerate("AB"):
            offset = (2 * i + j) * 1024
            assert (
                sha256(data[offset : offset + 1024]).hexdigest() == r["sha256" + side]
            )
    costs = {}

    def read(name):
        with (folder / (name + ".csv")).open() as f:
            cols = f.readline().strip().split(",")
            table = np.loadtxt(f, delimiter=",")
        assert table.shape == (3072, len(cols)) and np.isfinite(table).all()
        for col, x in zip(cols, table.T):
            if col == "file":
                assert np.array_equal(x, np.arange(3072))
            else:
                assert col not in costs and (x > 0).all()
                costs[col] = x / 1024 if name == "archives" else x

    read("archives")
    read("elementary")
    assert np.array_equal(costs["fit8"][0::2], costs["fit8"][1::2])
    streams = {}
    for arch in ("rotary", "gru"):
        for seed in SEEDS:
            name = f"{arch}-{seed}"
            report = json.loads((weights / (name + ".json")).read_text())
            assert (
                report["seed"],
                report["arch"],
                report["steps"],
                report["bits"],
            ) == (seed, arch, 1600, 13107200)
            assert (
                streams.setdefault(seed, report["stream_sha256"])
                == report["stream_sha256"]
            )
            read(name)
        for suffix in ("", "_shift"):
            costs[arch + suffix] = np.mean(
                [costs[f"{arch}-{s}" + suffix] for s in SEEDS], axis=0
            )
    assert len(set(streams.values())) == 2
    return key, costs


def main(folder, weights):
    key, costs = assemble(folder, weights)
    with (folder / "summary.csv").open("w") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow("family,method,n,source,twin,gap,lo95,hi95,win,tie".split(","))
        for j, family in enumerate(FAMILIES):
            ids = np.array([i for i, r in enumerate(key) if r["family"] == family])
            side = np.array([int(key[i]["source_side"]) for i in ids])
            src, twin = 2 * ids + side, 2 * ids + (1 - side)
            idx = np.random.default_rng(14122026 + j).integers(256, size=(2000, 256))
            for name, x in costs.items():
                d = x[twin] - x[src]
                low, high = np.quantile(d[idx].mean(axis=1), [0.025, 0.975])
                tie = np.mean(d == 0)
                stats = (
                    x[src].mean(),
                    x[twin].mean(),
                    d.mean(),
                    low,
                    high,
                    np.mean(d > 0) + 0.5 * tie,
                    tie,
                )
                w.writerow([family, name, len(ids), *(f"{v:.9f}" for v in stats)])


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required")
    main(*map(Path, sys.argv[1:]))
