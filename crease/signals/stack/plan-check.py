"""Compare frozen strictfit with three cumulative changes, then replay every row."""

import csv
from hashlib import sha256
from itertools import product
import json
from pathlib import Path
from runpy import run_path
import sys

import plan
from inverse import audit
import strictfit

ROOT = Path(__file__).resolve().parents[1]
apply = run_path(str(ROOT / "all-audit.py"))["_apply"]
profile = run_path(str(ROOT / "load-check.py"))["profile"]


def inspect(word, cap, bound, phases):
    ink, turns, writes = apply(len(word), phases)
    assert word == ink and turns == sum(map(len, phases))
    hinge = height = total = 0
    for phase in phases:
        h, z, w = profile(phase, cap)
        hinge, height, total = max(hinge, h), max(height, z), total + w
    assert total == writes and hinge <= cap and height <= bound
    assert audit(len(word), phases, cap) == (word, turns, writes, hinge, height)
    return turns, len(phases), writes, hinge, height


def rejects(call, text):
    try:
        call()
    except ValueError as err:
        assert text in str(err), err
    else:
        raise AssertionError("expected rejection")


def controls():
    for g, shapes in plan.LAYOUTS.items():
        reached = []
        for a, radii in shapes:
            assert len(radii) == g
            steps = [radii[0]] + [y - x for x, y in zip(radii, radii[1:])]
            assert all(x < y for x, y in zip(steps, steps[1:]))
            for r in radii:
                reached.extend((a - r, a + r) if r else (a,))
        assert sorted(reached) == list(range(len(reached)))
        assert max(r[-1] for _, r in shapes) < len(reached) // 2
    for k in (1, 2, 3, 5, 6, 7, 14, 30):
        for w in (*range(3, 180), 347, 1562, 3125):
            runs = plan._choice(w, k)
            assert sorted(x for r in runs for x in r) == list(range(2, w))
            assert runs == sorted(runs)
            for r in runs:
                assert len(r) <= k and r[-1] <= 2 * r[0] - 2
                gaps = [1] + [y - x for x, y in zip(r, r[1:])]
                assert all(x < y for x, y in zip(gaps, gaps[1:]))
    for args, hint in [
        (("MVMV", 1, 1), "stack"),
        (("MMV", 4, 8), "word"),
        (("M", False, 4), "hinge"),
        (("M", 4, 3.5), "stack"),
    ]:
        rejects(lambda: plan.compile_word(*args), hint)
    cases = 0
    for n, motif, limits in product(
        (*range(65), 127, 128, 287, 288, 289, 511, 1023),
        ("M", "V", "MV", "VM"),
        ((1, 2), (4, 8), (5, 15), (8, 24), (13, 33), (16, 64), (32, 255), (65, 257)),
    ):
        word = (motif * n)[:n]
        p = plan.compile_word(word, *limits)
        cost = inspect(word, *limits, p)[0]
        assert cost <= n
        cases += 1
    # This length selects the three-group layout at the root.
    alternate = "VM" * 50000
    candidate = plan.compile_word(alternate, 32, 256)
    assert inspect(alternate, 32, 256, candidate) == (9248, 574, 225090, 32, 256)
    cases += 1
    # Lower the limit by one to exercise the actual layer check.
    word = "M" * 100000
    p = plan.compile_word(word, 32, 256)
    assert max(profile(phase, 32)[1] for phase in p) == 256
    overloaded = next(phase for phase in p if profile(phase, 32)[1] > 255)
    assert audit(len(word), [overloaded], 32)[-1] == 256
    rejects(lambda: profile(overloaded, 31), "hinge load")
    # At K=32, seven tails reach 256 layers at the first center alone.
    # The next two centers each add another 16 layers at that peak.
    a = 10000
    seed = plan.packet(a, [16000, 8000, 4000], [200], -1, "M")[:-1]
    top = seed[-1][0]
    bad = seed + [
        (top + r + t, "L", "M")
        for r in (200, 600, 1400)
        for t in (0, 1, 3, 6, 10, 15, 21, 28)
    ]
    assert profile(bad, 32)[1] == audit(45000, [bad], 32)[-1] == 288
    # A tied second jump lands on an old tip.
    tied = seed + [(top + r, "L", "M") for r in (200, 400)]
    rejects(lambda: profile(tied, 32), "old tip")
    rejects(lambda: audit(45000, [tied], 32), "prior tip")
    print(
        f"{cases} signed replays, 1440 partitions, height and tip controls passed",
        file=sys.stderr,
    )


def matrix():
    out = csv.writer(sys.stdout, lineterminator="\n")
    out.writerow(
        "family n cap stackCap policy turns phases writes hinge stack programSHA256".split()
    )
    word = "M" * 100000
    with (ROOT / "strictfit-stacks.csv").open() as f:
        for row in csv.DictReader(f):
            if not row["stackCap"]:
                continue
            k, r = int(row["cap"]), int(row["stackCap"])
            prev = len(word)
            for i, name in enumerate(("strictfit", "retire", "two", "three")):
                p = (
                    plan.compile_word(word, k, r, max_groups=i)
                    if i
                    else strictfit.compile_word(word, k, stack_cap=r)
                )
                stats = inspect(word, k, r, p)
                assert stats[0] <= prev
                prev = stats[0]
                digest = sha256(
                    json.dumps(p, separators=(",", ":")).encode()
                ).hexdigest()
                if i == 0:
                    assert digest == row["programSHA256"]
                    assert stats == tuple(
                        int(row[key])
                        for key in ("turns", "phases", "writes", "hinge", "stack")
                    )
                out.writerow(["uniform", len(word), k, r, name, *stats, digest])
                sys.stdout.flush()


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("enable assertions")
    controls()
    if sys.argv[1:] == ["--full"]:
        matrix()
    elif sys.argv[1:]:
        raise SystemExit("expected --full or no arguments")
