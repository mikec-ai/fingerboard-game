"""Deterministic end-to-end corpus for the four component policies."""

import csv
from hashlib import sha256, shake_256
from math import isqrt
from pathlib import Path
from runpy import run_path
import sys
from allfold import compile_word

ROOT = Path(__file__).parent
replay = run_path(str(ROOT / "all-audit.py"))["replay"]
debruijn = run_path(str(ROOT / "hard-cross.py"))["word"]
crt = run_path(str(ROOT / "hard-review.py"))["word"]


def pseudo(n, seed):
    b = shake_256(f"Crease/letters/horizon/{seed}".encode()).digest(n)
    return "".join("MV"[x & 1] for x in b)


def inputs():
    for n in (65535, 65536, 65537):
        yield "uniform", "M" * n
        yield "alternate", ("MV" * n)[:n]
        yield "Thue-Morse", "".join("MV"[i.bit_count() % 2] for i in range(n))
        yield "de Bruijn", debruijn(n)
        yield "CRT", crt(n)
        yield (
            "rotation",
            "".join(
                "MV"[isqrt((i + 1) ** 2 // 2) - isqrt(i * i // 2)] for i in range(n)
            ),
        )
        yield "SHAKE0", pseudo(n, 0)
    for seed in range(4):
        yield f"SHAKE{seed}", pseudo(262144, seed)
    yield "SHAKE0", pseudo(1048576, 0)


def main():
    log = csv.writer(sys.stdout, lineterminator="\n")
    log.writerow(
        [
            "family",
            "n",
            "base",
            "fast",
            "cube",
            "proof",
            "best",
            "selected",
            "fastBatches",
            "proofBatches",
            "inputSHA256",
        ]
    )
    for family, w in inputs():
        stats = {}
        for mode in ("base", "fast", "cube", "proof"):
            stats[mode] = {}
            p = compile_word(w, policy=mode, stats=stats[mode])
            assert replay(w, p) == stats[mode]["turns"]
            del p
        values = {k: v["turns"] for k, v in stats.items()}
        best = min(values, key=values.get)
        log.writerow(
            [
                family,
                len(w),
                *values.values(),
                values[best],
                best,
                stats["fast"]["batches"],
                stats["proof"]["batches"],
                sha256(w.encode()).hexdigest(),
            ]
        )
        sys.stdout.flush()


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Enable assertions")
    main()
