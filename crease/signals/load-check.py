"""Replay signed programs and measure layer loads without using planner geometry."""

import argparse
import csv
from hashlib import sha256
from itertools import accumulate, product
import json
from multiprocessing import get_context
from pathlib import Path
from runpy import run_path
import sys

ROOT = Path(__file__).resolve().parent
audit = run_path(str(ROOT / "all-audit.py"))


def profile(phase, cap):
    """Return (peak straight load, peak stack on open intervals, writes)."""
    if cap < 1 or not phase:
        raise ValueError("positive cap and nonempty phase required")
    if len(phase) == 1:
        return 1, 2, 1
    # An unfolded infinite strip is one layer everywhere. Record the jump
    # in that count across every tip, including coincident tips of net zero.
    left, jumps, peak, writes = 1, {}, 0, 0
    for h, side, _ in phase:
        if h in jumps:
            raise ValueError("contact with old tip")
        load = left + sum(d for x, d in jumps.items() if x < h)
        if not 1 <= load <= cap:
            raise ValueError(f"hinge load {load} outside [1,{cap}]")
        peak, writes = max(peak, load), writes + load
        moving_left = side == "L"
        folded = {h: 2 * load if moving_left else -2 * load}
        for x, d in jumps.items():
            if (x < h) == moving_left:
                x, d = 2 * h - x, -d
            folded[x] = folded.get(x, 0) + d
        # Both infinite ends now lie on the stationary side.
        left, jumps = (0 if moving_left else 2), folded
    # Each open interval is either retained or reflected with its full load.
    # Consequently the maximum cannot decrease until the next reset.
    heights = list(accumulate((jumps[x] for x in sorted(jumps)), initial=left))
    assert min(heights) >= 0 and heights[-1] == 2 - left
    return peak, max(heights), writes


def controls():
    from collections import Counter

    # Literal unit edges across a window containing every possible bend.
    total = 0
    for length in range(1, 5):
        for tail in product(product(range(-3, 4), "LR"), repeat=length - 1):
            for first in "LR":
                phase = [(0, first, "M"), *((h, s, "V") for h, s in tail)]
                xs = list(range(-32, 33))
                peak = writes = stack = 0
                for h, side, _ in phase:
                    sites = [j for j, x in enumerate(xs) if x == h]
                    if not sites or any(xs[j - 1] == xs[j + 1] for j in sites):
                        break
                    peak, writes = max(peak, len(sites)), writes + len(sites)
                    xs = [h + (1 if side == "L" else -1) * abs(x - h) for x in xs]
                    edges = Counter(min(x, y) for x, y in zip(xs, xs[1:]))
                    stack = max(stack, max(edges.values()))
                else:
                    assert profile(phase, peak) == (peak, stack, writes)
                    try:
                        profile(phase, peak - 1)
                    except ValueError:
                        total += 1
                        continue
                    raise AssertionError("missed excess hinge load")
                try:
                    profile(phase, 1 << length)
                except ValueError:
                    continue
                raise AssertionError("accepted a missing crossing or a tip")
    print(
        f"Literal geometry and tighter-cap controls on {total} valid phases",
        file=sys.stderr,
    )


def check(job):
    from capfold import compile_word

    label, word, cap, limit_stack = job
    stats = {}
    if limit_stack:
        # At most 1 + floor(log2(cap/2)) turns per phase. Each can
        # at most double the maximum stack, including on the outer rays.
        phases = compile_word(word, cap // 2, policy="segments", stats=stats)
    else:
        phases = compile_word(word, cap, stats=stats)
    ink, cost, nwrite = audit["_apply"](len(word), phases)
    if ink != word or cost != stats["turns"]:
        raise ValueError("replay or turn count mismatch")
    peak = stack = writes = 0
    for phase in phases:
        load, layers, w = profile(phase, cap)
        peak, stack, writes = max(peak, load), max(stack, layers), writes + w
    assert writes == nwrite
    if limit_stack:
        assert stack <= cap and peak <= cap // 2
    else:
        assert cost == min(stats["costs"].values())
    digest = sha256(json.dumps(phases, separators=(",", ":")).encode()).hexdigest()
    return [
        label,
        len(word),
        cap,
        stats["selected"],
        cost,
        len(phases),
        writes,
        peak,
        stack,
        digest,
    ]


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--workers", type=int, default=3)
    p.add_argument("--controls-only", action="store_true")
    p.add_argument("--stack", action="store_true", help="bound total overlap instead")
    args = p.parse_args()
    controls()
    if args.controls_only:
        return
    inputs = run_path(str(ROOT / "cap-study.py"))["inputs"]
    jobs = [(label, w, k, args.stack) for label, w in inputs() for k in (4, 8, 16, 32)]
    log = csv.writer(sys.stdout, lineterminator="\n")
    log.writerow(
        "family n cap selected best phases writes hinge stack programSHA256".split()
    )
    if not args.stack:
        with (ROOT / "cap-results.csv").open() as f:
            expected = list(csv.DictReader(f))
        assert len(expected) == len(jobs) == 44
    with get_context("spawn").Pool(args.workers) as pool:
        for i, row in enumerate(pool.imap(check, jobs)):
            if not args.stack:
                r = expected[i]
                cols = [
                    "family",
                    "n",
                    "cap",
                    "selected",
                    "best",
                    r["selected"] + "Phases",
                    r["selected"] + "Writes",
                    "programSHA256",
                ]
                assert list(map(str, row[:7] + row[-1:])) == [r[k] for k in cols]
            log.writerow(row)
            sys.stdout.flush()


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Assertions are required")
    main()
