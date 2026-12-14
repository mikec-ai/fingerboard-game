"""Small strict controls for the deleted-phase bound. Python 3.11+, assertions on."""

from itertools import product
from pathlib import Path
from runpy import run_path

ROOT = Path(__file__).resolve().parents[2]
audit = run_path(str(ROOT / "inverse.py"))["audit"]


def literal(n, phase):
    # A flat strip beyond each of the two endpoints is represented by a ray.
    x = list(range(n + 2))
    signs = {}
    height = 1
    for i, (h, side, face) in enumerate(phase):
        if (x[1] - x[0]) * (h - x[0]) <= 0 or (x[-2] - x[-1]) * (h - x[-1]) <= 0:
            return None
        hits = [j for j in range(1, n + 1) if x[j] == h]
        if not hits or any(x[j - 1] == x[j + 1] for j in hits):
            return None
        for j in hits:
            assert j not in signs
            signs[j] = face if x[j - 1] < x[j + 1] else "MV"[face == "M"]
        direction = 1 if side == "L" else -1
        x = [h + direction * abs(v - h) for v in x]
        height = max(
            height,
            max(
                sum(min(u, v) == y for u, v in zip(x, x[1:]))
                + (direction * (2 * y + 1 - 2 * x[0]) > 0)
                + (direction * (2 * y + 1 - 2 * x[-1]) > 0)
                for y in range(min(x) - 1, max(x) + 1)
            ),
        )
        assert 2 * len(hits) <= height
        if i:
            assert 2 * sum(signs[j] == "M" for j in hits) == len(hits)
        else:
            assert len(hits) == 1
    return signs, height


def singles(assignments):
    return [[(x, "R", value)] for x, value in assignments.items()]


def run():
    n = 6
    cases = accepted = 0
    staged = 0
    for length in range(1, 4):
        for phase in product(product(range(1, n + 1), "LR", "MV"), repeat=length):
            cases += 1
            trial = literal(n, phase)
            try:
                word, _, _, _, peak = audit(n, [phase], n)
            except ValueError:
                assert trial is None
                continue
            assert trial is not None
            ink, actual = trial
            assert peak == actual
            assert "".join(ink.get(i, "?") for i in range(1, n + 1)) == word
            accepted += 1
            # Two designated blocks. The second may overwrite the retained phase.
            for timing in (0, 1):
                lanes = [{1: "M", 3: "M", 5: "M"}, {2: "V", 4: "V", 6: "V"}]
                schedule = singles(lanes[0])
                if timing:
                    schedule += [phase]
                schedule += singles(lanes[1])
                if not timing:
                    schedule += [phase]
                target = audit(n, schedule, n)[0]
                decoded = dict(lanes[0])
                if not timing:
                    decoded.update(lanes[1])
                decoded.update(ink)
                if timing:
                    decoded.update(lanes[1])
                assert "".join(decoded[i] for i in range(1, n + 1)) == target
                staged += 1
    print("Strict phases attempted, accepted, staged checks", cases, accepted, staged)
    # Same first signs at every site and empty retained lists. A last sign differs.
    outputs = [
        audit(2, singles({1: "M", 2: "M"}) + singles({2: f}), 2)[0] for f in "MV"
    ]
    assert outputs == ["MM", "MV"]
    print("First-sign-only collision", *outputs)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    run()
