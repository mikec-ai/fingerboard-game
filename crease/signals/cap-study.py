"""Frozen input family for the simultaneous-crease cap study."""

import csv
from hashlib import sha256
import json
from pathlib import Path
import sys
from capfold import compile_word
from runpy import run_path

ROOT = Path(__file__).parent


def inputs():
    source = run_path(str(ROOT / "all-census.py"))
    for label, word in source["inputs"]():
        if len(word) == 65536:
            yield label, word
        if len(word) > 65536:
            break
    for seed in range(4):
        yield f"SHAKE{seed}", source["pseudo"](262144, seed)


CAPS = (4, 8, 16, 32)
MODES = ("base", "fast", "segments", "proof")
MANIFEST = "c043e09bc7dd7ead8f687651a398b3c6da40529d2b3fec48eb6cf1ee5e5a6a3e"


def main():
    apply = run_path(str(ROOT / "all-audit.py"))["_apply"]
    corpus = list(inputs())

    def digest(w):
        return sha256(w.encode()).hexdigest()

    assert (
        digest("".join(f"{name} {len(word)} {digest(word)}\n" for name, word in corpus))
        == MANIFEST
    )
    log = csv.writer(sys.stdout, lineterminator="\n")
    log.writerow(
        [
            "family",
            "n",
            "cap",
            *[m + t for m in MODES for t in ("", "Phases", "Writes")],
            "best",
            "selected",
            "inputSHA256",
            "programSHA256",
        ]
    )
    for name, word in corpus:
        for cap in CAPS:
            row = [name, len(word), cap]
            best = len(word) + 1
            for mode in MODES:
                program = compile_word(word, cap, policy=mode)
                ink, turns, writes = apply(len(word), program)
                assert ink == word and turns == sum(map(len, program))
                row.extend((turns, len(program), writes))
                if turns < best:
                    best, selected = turns, mode
                    code_hash = digest(json.dumps(program, separators=(",", ":")))
                del program
            log.writerow([*row, best, selected, digest(word), code_hash])
            sys.stdout.flush()


if __name__ == "__main__":
    main()
