"""Held-out lossless benchmark. Originals are read locally and never uploaded."""

import csv
import hashlib
from io import BytesIO
from pathlib import Path
from runpy import run_path
import subprocess
import sys
from zipfile import ZipFile

import numpy as np
import codec
from hard import Deck, easy

ROOT = Path(__file__).parent
SUMS = {
    "cantrbry.zip": "c44b686dfc137e74aba4db0540e5d6568cb09e270ba8f8411d2f9df24f39a1a6",
    "100.dat": "b2ea3c250e56e48f4b7b90697832b8ecd1afa1e0bb31f2dcfea4ed6e1075a639",
    "101.dat": "698d1ea6f472d23ca50317c72c96cda2698badd8578220ed0380cdf241e39006",
    "102.dat": "2b56039f9ece83b53511e0fc24e95f23b90712c8017fe4d915e040e78713c38e",
    "HAR.zip": "c00b803081a5c797cd5e4b83700a9810b38d53d9d84e01917e090e1fdbc81031",
}


def source(dir, name):
    p = dir / name
    assert hashlib.sha256(p.read_bytes()).hexdigest() == SUMS[name], name
    return p


def pack(s):
    return np.packbits(np.frombuffer(s.encode(), np.uint8) == ord("V")).tobytes()


def samples(dir):
    if dir:
        with ZipFile(source(dir, "cantrbry.zip")) as z:
            for f in sorted(z.namelist()):
                yield "Canterbury", f, z.read(f)
        for i in range(100, 103):
            p = source(dir, f"{i}.dat")
            yield "MIT-BIH", p.name, p.read_bytes()
        with (
            ZipFile(source(dir, "HAR.zip")) as outer,
            ZipFile(BytesIO(outer.read("UCI HAR Dataset.zip"))) as z,
        ):
            test = "UCI HAR Dataset/test/"
            yield (
                "HAR",
                "text",
                b"".join(z.read(test + "X_test.txt").splitlines(keepends=True)[:256]),
            )
            channels = []
            for item in ("body_acc", "body_gyro", "total_acc"):
                for axis in "xyz":
                    with z.open(
                        test + "Inertial Signals/" + item + "_" + axis + "_test.txt"
                    ) as f:
                        channels.append(np.loadtxt(f, max_rows=512, dtype="<f4"))
            yield (
                "HAR",
                "9 channels",
                np.stack(channels, axis=-1).astype("<f4").tobytes(),
            )
    yield "control", "noise", hashlib.shake_256(b"crease-blind-20261214").digest(131072)
    yield (
        "control",
        "de Bruijn",
        pack(run_path(str(ROOT / "hard-cross.py"))["word"](1048576)),
    )
    s = easy(786432)
    yield "control", "CRT", pack(s)
    deck = Deck(s, 9)
    i = int.from_bytes(
        hashlib.shake_256(b"twin").digest((deck.size.bit_length() - 1) // 8), "big"
    )
    u = deck.word(i)
    assert deck.rank(u) == i
    yield "control", "CRT twin", pack(u)
    rows = 8192
    nbits = 29 * 8
    seq = np.frombuffer(
        hashlib.shake_256(b"cycles").digest(2 * rows * (1 + nbits)), dtype="<u2"
    ).reshape(rows, -1)
    frames = np.arange(rows, dtype=np.uint32)[:, None]
    columns = np.arange(nbits)
    counts = frames * (2 * columns + 1) + columns**2
    bits = (counts >> np.where(columns % 2, 10, 4)) & 1
    bits ^= seq[:, :1] & 1
    bits ^= seq[:, 1:] < 128
    yield "control", "cycles", np.packbits(bits.astype("uint8")).tobytes()


def compress(data, *args):
    return subprocess.run(args, input=data, stdout=subprocess.PIPE, check=True).stdout


def main(dir):
    log = csv.writer(sys.stdout, lineterminator="\n")
    log.writerow(
        [
            "suite",
            "file",
            "bytes",
            "gzip9",
            "xz6",
            "xz9e",
            "zstd19",
            "raw",
            "basic",
            "unsigned",
            "full",
            "matched",
            "filter",
            "sha256",
        ]
    )
    for suite, name, data in samples(dir):
        outputs = codec.trials(data)
        blob = outputs["full"]
        outputs["matched"] = codec.matched(data, blob)
        for archive in outputs.values():
            assert codec.decode(archive) == data
        other = []
        for cmd in [
            ("gzip", "-9n"),
            ("xz", "-6", "-T1"),
            ("xz", "-9e", "-T1"),
            ("zstd", "-q", "-19", "-T1"),
        ]:
            b = compress(data, *cmd)
            assert compress(b, cmd[0], "-dc") == data
            other.append(len(b))
        log.writerow(
            [
                suite,
                name,
                len(data),
                *other,
                *[
                    len(outputs[k])
                    for k in ["raw", "basic", "unsigned", "full", "matched"]
                ],
                codec.describe(blob),
                hashlib.sha256(data).hexdigest(),
            ]
        )
        sys.stdout.flush()


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Assertions required")
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else None)
