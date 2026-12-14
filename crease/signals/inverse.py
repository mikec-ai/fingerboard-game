"""Independent strict verification by inverting each turn back to the flat strip.

For an infinite line each legal turn's hinge lies in the previous image. A point
inverting to an earlier pivot therefore certifies an actual old tip. A missing
branch on the empty side of a previous turn has no material preimages. A
reflected predecessor negates the derivative. Costs use the number of turns.
"""

from collections import Counter
import csv
from hashlib import sha256
from itertools import product
import json
from pathlib import Path
from runpy import run_path

ROOT = Path(__file__).resolve().parent


def invert(phase):
    prior = []
    for h, side, face in phase:
        if type(h) is not int or side not in ("L", "R") or face not in ("M", "V"):
            raise ValueError("invalid instruction")
        xs = [(h, 1)]
        for c, keep_right in reversed(prior):
            buf = []
            for x, s in xs:
                if x == c:
                    raise ValueError("prior tip")
                if (x > c) == keep_right:
                    buf.append((x, s))
                    buf.append((2 * c - x, -s))
            xs = buf
            if not xs:
                raise ValueError("empty hinge")
        yield {x: (face if s == 1 else ("M" if face == "V" else "V")) for x, s in xs}
        prior.append((h, side == "L"))


def height(vertices):
    # All previous bends persist because contact is forbidden. The material
    # path changes slope at precisely these vertices. Translate the first to
    # zero and orient so the two outer rays both extend to +infinity.
    hits = Counter()
    y = 0
    last = None
    direction = -1
    for x in sorted(vertices):
        if last is not None:
            y += direction * (x - last)
        direction = -direction
        hits[y] += 2 * direction
        last = x
    assert direction == 1
    z = peak = 0
    for y in sorted(hits):
        z += hits[y]
        peak = max(peak, z)
        assert z >= 0
    assert z == 2
    return peak


def audit(n, program, cap):
    ink = ["?"] * n
    stack = peak = writes = turns = 0
    for phase in program:
        if not phase:
            raise ValueError("empty phase")
        sites = set()
        for signed in invert(phase):
            if len(signed) > cap:
                raise ValueError("overload")
            peak = max(peak, len(signed))
            if not sites.isdisjoint(signed):
                raise ValueError("repeated site in phase")
            for x, face in signed.items():
                if not 1 <= x <= n:
                    raise ValueError("exterior")
                ink[x - 1] = face
            sites.update(signed)
            turns += 1
        stack = max(stack, height(sites))
        writes += len(sites)
    return "".join(ink), turns, writes, peak, stack


def tiny():
    literal = run_path(str(ROOT / "all-audit.py"))["_literal"]
    accepted = tried = 0
    for k in range(1, 5):
        for instructions in product(product(range(1, 8), "LR"), repeat=k):
            moves = [(h, s, "MV"[i % 2]) for i, (h, s) in enumerate(instructions)]
            tried += 1
            expected = literal(7, moves)
            try:
                result = audit(7, [moves], 7)
            except ValueError:
                assert expected is None
            else:
                assert expected == result[:3]
                accepted += 1
    print("Literal comparisons", tried, "accepted", accepted)


def planner(file, count):
    from strictfit import compile_word

    sizes = []
    with (ROOT / file).open() as f:
        for r in csv.DictReader(f):
            n, cap = int(r["n"]), int(r["cap"])
            word = "M" * n if r["family"] == "uniform" else ("MV" * ((n + 1) // 2))[:n]
            bound = int(r["stackCap"]) if r.get("stackCap") else None
            program = compile_word(word, cap, stack_cap=bound)
            digest = sha256(
                json.dumps(program, separators=(",", ":")).encode()
            ).hexdigest()
            assert digest == r["programSHA256"]
            observed = audit(n, program, cap)
            assert observed[0] == word and observed[1:] == tuple(
                int(r[key]) for key in ("turns", "writes", "hinge", "stack")
            )
            assert len(program) == int(r["phases"])
            assert bound is None or observed[-1] <= bound
            sizes.append((n, cap, r["family"], bound))
    assert len(set(sizes)) == len(sizes) == count
    print("Confirmed costs, stack, signs and hashes of all", len(sizes), "programs.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions required")
    tiny()
    planner("strictfit.csv", 32)
    planner("strictfit-stacks.csv", 8)
