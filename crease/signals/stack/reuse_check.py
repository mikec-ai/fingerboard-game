"""Strict checks for reuse.py. No full strips allocated at large spans."""

from pathlib import Path
from random import Random
from runpy import run_path

from reuse import compile_tree, depth, example, extent, targets

ROOT = Path(__file__).resolve().parent.parent
inv = run_path(str(ROOT / "inverse.py"))
profile = run_path(str(ROOT / "load-check.py"))["profile"]
verify = run_path(str(ROOT / "all-audit.py"))


def check(tree, face):
    d = depth(tree)
    s = extent(tree)
    c = 3 * s + 1
    phase = compile_tree(c, tree, face)
    hits = {}
    for fresh in inv["invert"](phase):
        assert fresh and hits.keys().isdisjoint(fresh)
        hits.update(fresh)
    assert min(hits) == c - s and max(hits) == c + s
    assert {x: y for x, y in hits.items() if x % 3 == 2} == targets(c, tree, face)
    assert len(phase) == 3 * 2**d - 1
    assert len(hits) == (10 * 4**d - 1) // 3
    h, r, w = profile(phase, 2 ** (d + 1))
    assert (h, r, w) == (2 ** (d + 1), 6 * 2**d - 2, len(hits))
    assert inv["height"](hits) == r
    if s <= 10000:
        flat = "".join(hits.get(i, "?") for i in range(1, c + s + 1))
        assert verify["_literal"](c + s, phase)[:3] == (flat, len(phase), len(hits))
    return len(phase), len(hits), len(targets(c, tree)), h, r, s


def trial(rng, d):
    if d == 0:
        return 3 * rng.randrange(-7, 8) + 1
    a, b = trial(rng, d - 1), trial(rng, d - 1)
    small = 3 * ((8 * extent(a) + 2) // 3 + rng.randrange(6))
    big = 3 * ((max(8 * extent(b), 4 * small) + 2) // 3 + rng.randrange(6))
    return (small, a), (big, b)


def mutations():
    tree = example(1)
    phase = compile_tree(1, tree)
    # The first child's expense must be subtracted from the large jump.
    v = phase[2][0]
    wrong = phase[:3] + [(h + v - 1, s, f) for h, s, f in phase[3:]]
    sites = {x: y for fresh in inv["invert"](wrong) for x, y in fresh.items()}
    assert not set(targets(1, tree)).issubset(sites)
    # Allowing a child to consume as much as its opening meets an old tip.
    try:
        list(inv["invert"]([(0, "R", "M"), (-12, "R", "M"), (-24, "R", "V")]))
    except ValueError as e:
        assert "prior tip" in str(e)
    else:
        raise AssertionError("missing strict rejection")
    # All openings legal, but a displaced radius contaminates another column.
    unaligned = ((12, 1), (49, 1))
    bad = {
        x: y
        for fresh in inv["invert"](compile_tree(1, unaligned))
        for x, y in fresh.items()
    }
    assert {x: y for x, y in bad.items() if x % 3 == 2} != targets(1, unaligned)
    # A wrong face leaves height unchanged.
    alt = phase[:-1] + [(phase[-1][0], "R", "M")]
    assert profile(alt, 4) == profile(phase, 4)
    flipped = {x: y for fresh in inv["invert"](alt) for x, y in fresh.items()}
    assert any(flipped[i] != b for i, b in targets(1, tree).items())


def tiled():
    from reuse import tile, tile_center, uniform

    rng = Random(193)
    for d in range(6):
        tree = tile(d)
        assert extent(tree) <= 64**d
        for _ in range(12):
            x = rng.randrange(-2 * 64**d, 2 * 64**d) * 3 + 2
            c = tile_center(x, d)
            sites = targets(c, tree)
            assert x in sites and all(tile_center(z, d) == c for z in sites)
    print("face length stack cap phases turns writes hinge stack")
    for face, n, r, h in [
        ("M", 0, 2, 1),
        ("V", 127, 9, 8),
        ("M", 128, 10, 4),
        ("V", 129, 10, 4),
        ("M", 1024, 10, 4),
        ("V", 16383, 22, 8),
        ("V", 16384, 22, 8),
        ("M", 100000, 256, 32),
        ("V", 100000, 10, 4),
    ]:
        program = uniform(n, r, face, hinge=h)
        ink, turns, writes, hinge, stack = inv["audit"](n, program, h)
        assert ink == face * n and stack <= r
        assert verify["_apply"](n, program) == (ink, turns, writes)
        assert max((profile(p, h)[1] for p in program), default=0) == stack
        print(face, n, r, h, len(program), turns, writes, hinge, stack)
    # Reversing passes preserves every geometric bound but spoils final signs.
    reversed_ink = inv["audit"](n, reversed(program), h)
    assert reversed_ink[0] != ink and reversed_ink[1:] == (turns, writes, hinge, stack)

    from reuse import periodic

    for n, pattern in [(100000, "MV"), (65537, "VMVMVMV")]:
        program = periodic(n, pattern, 256, hinge=32)
        word = (pattern * n)[:n]
        ink, turns, writes, hinge, stack = inv["audit"](n, program, 32)
        assert ink == word and stack <= 256
        assert verify["_apply"](n, program) == (word, turns, writes)
        print(pattern, n, 256, 32, len(program), turns, writes, hinge, stack)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("enable assertions")
    rng = Random(831)
    print("depth turns writes selected hinge stack radius")
    for i in range(7):
        print(i, *check(example(i), "M"))
    for i in range(128):
        check(trial(rng, i % 5), "MV"[(i // 5) % 2])
    mutations()
    print("128 asymmetric trees and four negative controls passed")
    tiled()
