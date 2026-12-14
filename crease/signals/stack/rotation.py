"""Partition a sampled binary signal into constant runs along one stride.

Both the asymptotic tiling and finite planner consume the same partition.
The stride can be supplied without knowledge of rotation angles.
"""

from functools import cache
from math import isqrt
from plan import compile_word
from reuse import uniform


def runs(word, q):
    for start in range(0, min(q, len(word))):
        a = start
        length = 1
        for i in range(start + q, len(word), q):
            if word[i] == word[a]:
                length += 1
            else:
                yield a, q, length, word[a]
                a, length = i, 1
        yield a, q, length, word[a]


def find_stride(word):
    """Minimize the number of runs through ceil(sqrt(n)), breaking ties by q."""
    # A run starts in the first q bits or where a bit differs from q earlier.
    n = len(word)
    if not n:
        return 1
    t = int(word.replace("M", "0").replace("V", "1"), 2)
    mask = (1 << n) - 1

    def count(q):
        return q + (((t >> q) ^ t) & (mask >> q)).bit_count()

    return min(range(1, 2 + isqrt(n - 1)), key=count)


def compile_runs(word, q, hinge, stack, *, tile=False):
    if type(q) is not int or q < 1 or set(word) - set("MV"):
        raise ValueError("expected a positive stride and an M/V word")

    @cache
    def emit(m, face):
        if tile:
            return uniform(m, stack, face, hinge=hinge)
        return compile_word(face * m, hinge, stack)

    return [
        [(a + 1 + (x - 1) * step, side, sense) for x, side, sense in phase]
        for a, step, m, face in runs(word, q)
        for phase in emit(m, face)
    ]


if __name__ == "__main__":
    from random import Random
    from runpy import run_path
    from pathlib import Path
    from capfold import compile_word as general
    import csv
    import sys

    if not __debug__:
        raise SystemExit("enable assertions")
    inspect = run_path(str(Path(__file__).with_name("plan-check.py")))["inspect"]

    def check_stride(word):
        q = find_stride(word)
        expected = min(
            (len(list(runs(word, k))), k) for k in range(1, 2 + isqrt(len(word) - 1))
        )
        assert expected == (len(list(runs(word, q))), q)

    rng = Random(12014)
    for n in range(1, 151):
        check_stride("".join(rng.choices("MV", k=n)))
    n = 100000
    samples = [
        (
            "sqrt2",
            "".join(
                "MV"[(isqrt(2 * (i + 1) ** 2) - isqrt(2 * i * i)) - 1] for i in range(n)
            ),
        ),
        (
            "two_axes",
            "".join(
                "MV"[int((isqrt(8 * i * i) % 2 == 0) and (isqrt(12 * i * i) % 2 == 0))]
                for i in range(n)
            ),
        ),
        ("iid_control", "".join(rng.choices("MV", k=n))),
    ]
    out = csv.writer(sys.stdout, lineterminator="\n")
    out.writerow(
        "family,n,stride,runs,method,turns,phases,writes,hinge,height".split(",")
    )
    for name, word in samples:
        q = find_stride(word)
        count = len(list(runs(word, q)))
        p = general(word, 32, policy="segments")
        out.writerow([name, n, 1, "", "segments", *inspect(word, 32, 256, p)])
        for tile in [True, False]:
            p = compile_runs(word, q, 32, 256, tile=tile)
            out.writerow(
                [
                    name,
                    n,
                    q,
                    count,
                    "tile" if tile else "plan",
                    *inspect(word, 32, 256, p),
                ]
            )
