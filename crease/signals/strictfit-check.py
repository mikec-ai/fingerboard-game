"""Reproduce strictfit.csv with --full. Quick controls run unconditionally."""

import argparse
import csv
from hashlib import sha256
import json
from pathlib import Path
from runpy import run_path
import sys

import capfold
import strictfit

ROOT = Path(__file__).resolve().parent
audit = run_path(str(ROOT / "all-audit.py"))
profile = run_path(str(ROOT / "load-check.py"))["profile"]


def inspect(word, cap, phases):
    ink, turns, writes = audit["_apply"](len(word), phases)
    assert ink == word and turns == sum(map(len, phases))
    peak = stack = counted = 0
    for phase in phases:
        load, height, hits = profile(phase, cap)
        peak, stack, counted = max(peak, load), max(stack, height), counted + hits
    assert counted == writes and peak <= cap
    return [turns, len(phases), writes, peak, stack]


def controls():
    cases = 0
    for n in range(129):
        for motif in ("M", "V", "MV", "VM"):
            word = (motif * n)[:n]
            for cap in (1, 2, 3, 4, 7, 8, 16, 32, 65, 256):
                phases = strictfit.compile_word(word, cap)
                turns, *_ = inspect(word, cap, phases)
                assert turns <= n and (cap > 3 or turns == n)
                cases += 1
    for word, cap in (("MMV", 4), ("X", 4), ([], 4), ("", 0), ("M", True)):
        try:
            strictfit.compile_word(word, cap)
        except ValueError:
            continue
        raise AssertionError((word, cap))
    for bound in (1, 2.0, True):
        try:
            strictfit.compile_word("M", 4, stack_cap=bound)
        except ValueError:
            continue
        raise AssertionError(bound)
    # A pair of cap transitions on the same small input.
    for k, a, b in ((7, 109, 117), (8, 94, 91), (15, 94, 91), (16, 83, 89)):
        word = "M" * 127
        assert inspect(word, k, capfold.compile_word(word, k))[0] == a
        assert inspect(word, k, strictfit.compile_word(word, k))[0] == b
    # Check both candidate schedules, including each dyadic stage boundary.
    widths = set(range(1025))
    for j in range(1, 10):
        r = 1 << j
        widths.update(r * (r + 2) // 2 + d for d in (0, 1, 2))
    for width in sorted(widths):
        for build in (strictfit._triangular, strictfit._latest):
            runs = build(width)
            assert sorted(i for row in runs for i in row) == list(range(2, width))
            assert [row[0] for row in runs] == sorted(row[0] for row in runs)
            for row in runs:
                assert row[-1] <= 2 * row[0] - 2
                gaps = [1] + [b - a for a, b in zip(row, row[1:])]
                assert all(a < b for a, b in zip(gaps, gaps[1:]))
    # The naive unshifted triangular sequence starts with a tied unit gap.
    bad = [(7, "L", "M"), (8, "L", "M"), (9, "L", "M")]
    for test in (lambda: profile(bad, 4), lambda: audit["_apply"](15, [bad])):
        try:
            test()
        except ValueError as exc:
            assert "old tip" in str(exc)
        else:
            raise AssertionError("accepted tied jumps")
    for limit in (1, 2, 3, 8, 31):
        runs = strictfit._partition(3125, limit)
        assert [row[0] for row in runs] == sorted(row[0] for row in runs)
        assert sorted(i for row in runs for i in row) == list(range(2, 3125))
        assert max(map(len, runs)) <= limit
    # At width 14, splitting [8, 10, 13] after the second entry moves
    # the 13 pair before the 12 and 9 pairs. Keeping them together fails.
    word = "M" * 112
    phases = strictfit.compile_word(word, 16, stack_cap=24)
    assert inspect(word, 16, phases)[-1] <= 24
    misplaced = phases[2:6] + phases[:2] + phases[6:]
    try:
        audit["replay"](word, misplaced)
    except ValueError as exc:
        assert "site 12 has V" in str(exc)
    else:
        raise AssertionError("accepted the unsorted split")
    word = ("MV" * 2048)[:-1]
    for bound in (2, 7, 15, 16, 31, 32, 63, 64, 95, 96, 97, 128, 255, 256, 512):
        phases = strictfit.compile_word(word, 32, stack_cap=bound)
        assert inspect(word, 32, phases)[-1] <= bound
    phases = strictfit.compile_word(word, 32)
    assert audit["challenge"](word, phases) == inspect(word, 32, phases)[0]
    assert audit["_literal"](len(word), phases[0])[:2] == audit["_apply"](
        len(word), [phases[0]]
    )[:2]
    print(cases, "signed replays,", len(widths), "partition widths, negative controls passed",
          file=sys.stderr)


def digest(phases):
    return sha256(json.dumps(phases, separators=(",", ":")).encode()).hexdigest()


def stacks():
    log = csv.writer(sys.stdout, lineterminator="\n")
    log.writerow("family n cap stackCap turns phases writes hinge stack programSHA256".split())
    word, cap = "M" * 100000, 32
    for bound in (32, 64, 96, 128, 256, 512, 1024, None):
        phases = strictfit.compile_word(word, cap, stack_cap=bound)
        row = inspect(word, cap, phases)
        assert bound is None or row[-1] <= bound
        log.writerow(["uniform", len(word), cap, bound, *row, digest(phases)])


def benchmark():
    log = csv.writer(sys.stdout, lineterminator="\n")
    log.writerow("family n cap baseline oldTurns oldPhases oldWrites oldHinge oldStack "
                 "turns phases writes hinge stack programSHA256".split())
    for n in (1000, 10000, 65536, 100000):
        for family, motif in (("uniform", "M"), ("alternate", "MV")):
            word = (motif * n)[:n]
            for cap in (4, 8, 16, 32):
                stats = {}
                old = capfold.compile_word(word, cap, stats=stats)
                before = inspect(word, cap, old)
                new = strictfit.compile_word(word, cap)
                after = inspect(word, cap, new)
                log.writerow([family, n, cap, stats["selected"], *before, *after, digest(new)])
                sys.stdout.flush()


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required")
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--full", action="store_true")
    mode.add_argument("--stacks", action="store_true")
    args = parser.parse_args()
    controls()
    if args.full:
        benchmark()
    elif args.stacks:
        stacks()
