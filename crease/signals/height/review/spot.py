"""Direct review fixtures. Only the standard library, no solver dependencies."""

import csv
import json
import lzma
from collections import Counter
from pathlib import Path
from zipfile import ZipFile


def check_phase(phase, n):
    """Recompute unit edges plus the two exterior rays for a right-turn phase."""
    x = list(range(n + 2))
    ink = {}
    hinge = peak = 0
    for h, side, sense in phase:
        assert side == "R" and sense in ("M", "V")
        # Both infinite extensions must avoid this hinge.
        assert (h - x[0]) * (x[1] - x[0]) > 0
        assert (h - x[-1]) * (x[-2] - x[-1]) > 0
        hits = [i for i in range(1, n + 1) if x[i] == h]
        assert hits
        hinge = max(hinge, len(hits))
        for i in hits:
            assert x[i - 1] != x[i + 1] and i not in ink
            if x[i - 1] < x[i + 1]:
                ink[i] = sense
            else:
                ink[i] = "V" if sense == "M" else "M"
        x = [h - abs(v - h) for v in x]
        assert x[1] > x[0] and x[-2] > x[-1]
        assert all(abs(a - b) == 1 for a, b in zip(x, x[1:]))
        edges = Counter(min(a, b) for a, b in zip(x, x[1:]))
        # Each exterior ray adds one layer on each unit below its endpoint.
        peak = max(peak, 2, max(c + (u < x[0]) + (u < x[-1]) for u, c in edges.items()))
    return {i: v for i, v in ink.items() if i % 3 == 0}, (len(ink), hinge, peak)


def asymmetric():
    # Two genuinely different children. Demand offsets are in lane coordinates.
    points = {
        623 + side * g + offset
        for g, p, q in ((130, 2, 9), (610, 3, 13))
        for side in (-1, 1)
        for offset in (-q, -p, p, q)
    }
    assert len(points) == 16
    target = {3 + 6 * i: "M" for i in points}
    # Literal operations frozen from paired.select(points,2) then emit(group,3,"M").
    axes = [3740, 2960, 2948, 2947, 2906, 2905, 80, 62, 61, 2, 1]
    phase = [(a, "R", v) for a, v in zip(axes, "MMMVMVMMVMV")]
    hits, stats = check_phase(phase, max(target))
    assert hits == target and stats == (53, 8, 22)
    changed, other = check_phase(phase[:-1] + [(1, "R", "M")], max(target))
    wrong = sum(changed[i] != v for i, v in target.items())
    assert other == stats and wrong == 4
    try:
        check_phase(phase[:-1] + [(2, "R", "V")], max(target))
    except AssertionError:
        pass
    else:
        raise AssertionError("tip contact accepted")
    print(
        "Asymmetric tree. Turns, selected, writes, hinge, peak, changed signs",
        len(phase),
        len(target),
        *stats,
        wrong,
    )


def matrix():
    # One published timeout with a single dual vector. No branch tree is needed.
    root = Path(__file__).resolve().parents[1] / "atoms"
    f = "17x18_006"
    with (root / "results.csv").open() as stream:
        row = next(r for r in csv.DictReader(stream) if r["instance"] == f + ".lp")
    assert row["published_status"] == "timeout"
    data = [
        [int(x) // (3**j) % 3 - 1 for j in range(18)]
        for x in row["ternary_rows"].split()
    ]
    assert len(data) == 17
    with ZipFile(root / "evidence.zip") as archive:
        proof = json.loads(lzma.decompress(archive.read(f + ".json.xz")))
    # Directly check all cells of the ten proposed rectangles.
    blocks = proof["activations"]
    assert len(blocks) == 10
    for i, line in enumerate(data):
        for j, x in enumerate(line):
            if x != -1:
                assert x == int(
                    any(((r >> i) & 1) and ((c >> j) & 1) for r, c in blocks)
                )
    [weights] = proof["tree"]
    points = proof["points"]
    assert len(weights) == len(points)
    assert all(data[i][j] == 1 for i, j in points)
    assert all(type(x) is int and x >= 0 for x in weights)
    # Enumerate every nonempty row subset. Nonnegative weights imply that the
    # heaviest rectangle on those rows takes every legal column.
    bad = [sum((x == 0) << j for j, x in enumerate(line)) for line in data]
    maximum = 0
    for rows in range(1, 1 << 17):
        forbidden = 0
        for i, b in enumerate(bad):
            if (rows >> i) & 1:
                forbidden |= b
        if forbidden == (1 << 18) - 1:
            continue
        mass = sum(
            w
            for w, (i, j) in zip(weights, points)
            if (rows >> i) & 1 and not (forbidden >> j) & 1
        )
        maximum = max(mass, maximum)
    assert 9 * maximum < sum(weights) <= 10 * maximum
    print(
        "One timeout. Weight, maximum per rectangle, activations",
        sum(weights),
        maximum,
        len(blocks),
    )


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions must be enabled")
    asymmetric()
    matrix()
