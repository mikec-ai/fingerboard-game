"""Independent strict whole-side replay. Use python3 -B crease/signals/all-audit.py.

Integer material and world coordinates agree before each phase. Keep the
vertices of the material path only where it turns, plus guards at 0 and n+1.
Between consecutive vertices the slope is +1 or -1. Both outer slopes extend
to infinity. No information about the intended supports enters the verifier.
"""

from hashlib import shake_256
from itertools import accumulate, product
from random import Random

FLIP = {"M": "V", "V": "M"}
MIRROR = {"L": "R", "R": "L"}


def _apply(n, phases):
    ink = ["?"] * n
    turns = writes = 0
    for i, phase in enumerate(phases, 1):
        if not isinstance(phase, (list, tuple)) or not phase:
            raise ValueError(f"invalid phase {i}")
        path = [(0, 0), (n + 1, n + 1)]
        for j, turn in enumerate(phase, 1):
            if not isinstance(turn, (list, tuple)) or len(turn) != 3:
                raise ValueError(f"not a whole-side turn at {i}.{j}")
            h, side, face = turn
            if type(h) is not int or side not in ("L", "R") or face not in ("M", "V"):
                raise ValueError(f"invalid turn at {i}.{j}")
            # The guard itself is outside. If the direction toward the hinge
            # is outward, a bend occurs somewhere on the forbidden ray.
            left, right = path[0][1], path[-1][1]
            if (h - left) * (path[1][1] - left) <= 0 or (h - right) * (
                path[-2][1] - right
            ) <= 0:
                raise ValueError(f"exterior at {i}.{j}")
            before = writes
            moved = []
            a, x = path[0]
            for b, y in path[1:]:
                if x == h:
                    raise ValueError(f"old tip at {i}.{j}")
                moved.append((a, 2 * h - x if (x < h) == (side == "L") else x))
                if x < h < y or y < h < x:
                    # Before the turn, a decreasing run is face-down.
                    site = a + abs(h - x)
                    ink[site - 1] = face if x < y else FLIP[face]
                    moved.append((site, h))
                    writes += 1
                a, x = b, y
            if before == writes:
                raise ValueError(f"no crossing at {i}.{j}")
            moved.append((a, 2 * h - x if (x < h) == (side == "L") else x))
            path = moved
            turns += 1
    return "".join(ink), turns, writes


def replay(word, phases):
    """Check a full signed program and return its paid turns, or raise ValueError."""
    if not isinstance(word, str) or set(word) - {"M", "V"}:
        raise ValueError("target must be an M/V string")
    if not isinstance(phases, (list, tuple)):
        raise ValueError("expected a sequence of phases")
    ink, turns, _ = _apply(len(word), phases)
    if ink != word:
        k = next(j for j, (a, b) in enumerate(zip(ink, word), 1) if a != b)
        raise ValueError(f"site {k} has {ink[k - 1]}, expected {word[k - 1]}")
    return turns


def _literal(n, turns, trace=None):
    """Independent small control. Reflect all vertices, even exterior ones."""
    # Reflection preserves distance to the current hinge. A site's distance
    # to the next hinge can decrease by at most the intervening gap. Only
    # sites within the total hinge travel of the first axis can ever bend.
    # Keep one extra neighbor on each end, including on unbounded rays.
    hinges = [h for h, _, _ in turns]
    reach = sum(abs(x - y) for x, y in zip(hinges, hinges[1:]))
    origin = hinges[0] - reach - 1
    xs = list(range(origin, hinges[0] + reach + 2))
    signs = ["?"] * n
    count = 0
    for h, side, face in turns:
        found = [j for j, x in enumerate(xs) if x == h]
        if not found:
            return None
        if trace is not None:
            trace.append({j + origin: xs[j - 1] < h for j in found})
        for j in found:
            if j + origin not in range(1, n + 1) or xs[j - 1] == xs[j + 1]:
                return None
            signs[j + origin - 1] = face if xs[j - 1] < h else FLIP[face]
            count += 1
        if side == "L":
            xs = [h + abs(x - h) for x in xs]
        else:
            xs = [h - abs(x - h) for x in xs]
    return "".join(signs), len(turns), count


def census(n):
    totals = [0] * 4
    turns = list(product(range(n + 2), "LR", "MV"))
    for length in range(1, 4):
        for phase in product(turns, repeat=length):
            expected = _literal(n, phase)
            try:
                result = _apply(n, [phase])
            except ValueError:
                result = None
            assert result == expected, (phase, result, expected)
            totals[length if result else 0] += 1
    print(f"{n} marks, rejected / accepted at depths 1, 2, 3:", totals)
    return totals


def controls():
    assert census(6) == [33704, 24, 96, 0]
    assert census(7) == [47688, 28, 144, 128]

    def r(h):
        return h, "R", "M"

    bad = [
        ("M", [[]], "invalid phase"),
        ("M", [[(True, "L", "M")]], "invalid turn"),
        ("M", [[(1, "L", "M", 1)]], "whole-side"),
        ("M", [[(1, "X", "M")]], "invalid turn"),
        ("M", [[(1, "L", "X")]], "invalid turn"),
        ("M", [], "site"),
        ("V", [[r(1)]], "site"),
        ("M" * 16, [[r(8), r(6), r(4)]], "old tip"),
        ("M" * 24, [[r(9), r(6), r(3)]], "old tip"),  # setup gap equal to last offset
        ("M" * 24, [[r(9), r(8), r(7)]], "old tip"),  # consecutive unit gaps
        ("M" * 24, [[r(9), r(8), r(6), r(4)]], "old tip"),  # only last gap ties
        ("M" * 16, [[r(8), r(9)]], "no crossing"),
        ("M" * 16, [[r(16), r(1)]], "exterior"),
        ("M" * 16, [[(1, "L", "M"), r(16)]], "exterior"),
        ("M" * 16, [[r(1 << 80)]], "exterior"),
    ]
    for word, phases, why in bad:
        try:
            replay(word, phases)
        except ValueError as e:
            assert why in str(e), (word, phases, e)
        else:
            raise AssertionError((word, phases))
    assert replay("V", [[r(1)], [(1, "L", "V")]]) == 2
    assert replay("MMV", [[r(2), r(1)]]) == 2
    print(
        f"{len(bad)} negative controls rejected, reset and orientation controls passed"
    )


def _layout(base, modulus, halves, offsets):
    """Compare every turn's material positions and orientations to a proposed layout."""
    n = base + 2 * sum(halves) + max(offsets)
    assert base > max(offsets)
    setup = list(accumulate(halves, initial=base))[::-1]
    phase = [(h, "R", "M") for h in setup + [base - x for x in offsets]]
    shifts = [0]
    expected = []
    for j, h in enumerate(setup):
        expected.append({h + x: i % 2 == 0 for i, x in enumerate(shifts)})
        assert all((h + x) % modulus == base % modulus for x in shifts)
        if j < len(halves):
            shifts += [x + 2 * halves[-j - 1] for x in shifts]
            shifts.sort()
    for a in offsets:
        expected.append(
            {base + x + sign * a: sign == -1 for x in shifts for sign in (-1, 1)}
        )
    fresh = []
    result = _literal(n, phase, fresh)
    assert result is not None and fresh == expected, (base, modulus, halves, offsets)
    assert _apply(n, [phase]) == result
    return len(phase), result[2], n


def layouts():
    # Exercise deeper layouts long before every compiler policy needs them.
    rng = Random(3398127)
    for mode in ("double+2T", "double+T", "gaps+T"):
        totals = [0] * 4
        for _ in range(360):
            modulus = rng.choice([3, 9, 27])
            x = rng.randrange(modulus)
            y = rng.randrange(modulus)
            offsets = []
            prev = gap = 0
            for _ in range(rng.randint(1, 4 if mode != "gaps+T" else 8)):
                low = prev + (gap if mode == "gaps+T" else prev) + 1
                a = low + ((y - x - low) % modulus) + modulus * rng.randrange(2)
                offsets.append(a)
                gap, prev = a - prev, a
            halves = []
            for _ in range(rng.randint(0, 5)):
                low = sum(halves) + (2 if mode == "double+2T" else 1) * offsets[-1] + 1
                halves.append(low + ((-low) % modulus) + modulus * rng.randrange(2))
            base = offsets[-1] + 1 + (y - offsets[-1] - 1) % modulus
            k, w, n = _layout(base, modulus, halves, offsets)
            totals[0] += k
            totals[1] += w
            totals[2] += n
            totals[3] = max(totals[3], n)
        print(mode, "360 layouts, turns / hits / sites / max size:", totals)
    assert _layout(56, 1, [56, 112], [i * (i + 1) // 2 for i in range(1, 11)]) == (
        13,
        87,
        447,
    )


def signed_edges():
    # Enumerate all sign conventions for three shifts. Normalize by moving
    # the reference base to the first subset sum before emitting a layout.
    # Before reflection the last tail hits both exterior boundaries exactly.
    n = 255
    offsets = (1, 3, 6, 10, 15)
    for signs in product((-1, 1), repeat=3):
        steps = [a * b for a, b in zip(signs, (32, 64, 128))]
        start = 16 - sum(min(0, d) for d in steps)
        centers = [start]
        for d in steps:
            centers += [c + d for c in centers]
        base = min(centers)
        for face in "MV":
            phase = [
                (h, "R", face)
                for h in [base + 112, base + 48, base + 16, base]
                + [base - t for t in offsets]
            ]
            for mirrored in (False, True):
                if mirrored:
                    phase = [(n + 1 - h, "L", s) for h, _, s in phase]
                trace = []
                expected = _literal(n, phase, trace)
                assert _apply(n, [phase]) == expected
                for t, actual in zip(offsets, trace[4:]):
                    for c in centers:
                        for sign in (-1, 1):
                            site = c + sign * t
                            if mirrored:
                                site = n + 1 - site
                            assert actual[site] == (sign == -1)
                            assert expected[0][site - 1] == (
                                face if sign == -1 else FLIP[face]
                            )
                for shift in (-1, 1):
                    shifted = [(h + shift, s, f) for h, s, f in phase]
                    try:
                        _apply(n, [shifted])
                    except ValueError as err:
                        assert "exterior" in str(err)
                    else:
                        raise AssertionError("outward shift was accepted")
    print("32 signed edge layouts and 64 one-site clipping corruptions passed")


def debruijn(order):
    """Binary de Bruijn cycle by outgoing-edge traversal."""
    used, stack, out = set(), [0], []
    while stack:
        for bit in (1, 0):
            edge = 2 * stack[-1] + bit
            if edge not in used:
                used.add(edge)
                stack.append(edge % (1 << (order - 1)))
                break
        else:
            out.append("MV"[stack.pop() % 2])
    cycle = "".join(out[:-1])
    wrap = cycle + cycle[: order - 1]
    assert (
        len(cycle)
        == len({wrap[j : j + order] for j in range(len(cycle))})
        == (1 << order)
    )
    return cycle


def challenge(word, phases):
    count = replay(word, phases)
    assert count == sum(map(len, phases))
    # Spatial reflection reverses the target and swaps moving sides.
    mirrored = [[(len(word) + 1 - h, MIRROR[s], f) for h, s, f in p] for p in phases]
    assert replay(word[::-1], mirrored) == count
    if word:
        # Earlier mistakes can be hidden by later writes. Mutating the last
        # paid turn must fail at a visible site without changing geometry.
        h, s, f = mirrored[-1][-1]
        mirrored[-1][-1] = h, s, FLIP[f]
        try:
            replay(word[::-1], mirrored)
        except ValueError as e:
            assert str(e).startswith("site ")
        else:
            raise AssertionError("last sign mutation survived")
    return count


def _saw_batch(n, phases, depth, tails):
    """Check an actual phase for the promised growth and plateau of crossings."""
    for phase in phases:
        if len(phase) < depth + 1 + tails:
            continue
        hinges = [h for h, _, _ in phase]
        gaps = [abs(a - b) for a, b in zip(hinges, hinges[1:])]
        if any(a <= b for a, b in zip(gaps[:depth], gaps[1 : depth + 1])):
            continue
        if any(a >= b for a, b in zip(gaps[depth:], gaps[depth + 1 :])):
            continue
        trace = []
        assert _literal(n, phase, trace) is not None
        if all(len(row) == 1 << min(i, depth + 1) for i, row in enumerate(trace)):
            return True
    return False


def forced(compile_word):
    for n, cells, depth, tails in [(4097, 16, 1, 2), (65536, 24, 2, 2)]:
        raw = shake_256(b"crease/all-audit/2").digest(n)
        word = "".join("MV"[b % 2] for b in raw)
        stats = {}
        phases = compile_word(
            word, policy="cube", cells=cells, depth=depth, tails=tails, stats=stats
        )
        cost = challenge(word, phases)
        print("forced", (n, cells, depth, tails), "turns", cost, stats)
        assert stats["batches"] and _saw_batch(n, phases, depth, tails)
        baseline = challenge(word, compile_word(word, policy="base"))
        proof = challenge(word, compile_word(word, policy="proof"))
        auto = challenge(word, compile_word(word))
        fast = challenge(word, compile_word(word, policy="fast"))
        print("base / proof / fast / auto", baseline, proof, fast, auto)
        assert auto <= min(baseline, fast)
    # Concentrate one sign near either edge, both polarities, in residue two.
    n = 6561
    for face, edge in product("MV", ("left", "right")):
        patch = range(1, n // 4) if edge == "left" else range(n - n // 4, n + 1)
        word = "".join(
            face if j in patch and j % 3 == 2 else FLIP[face] for j in range(1, n + 1)
        )
        stats = {}
        phases = compile_word(
            word, policy="cube", cells=16, depth=1, tails=2, stats=stats
        )
        cost = challenge(word, phases)
        print("cluster", face, edge, cost, stats)
    # Force the proof's concentration step. The initial minority support
    # lies wholly inside one cell, so no first-scale long shift is possible.
    cells = 320
    width = 2 * cells
    n = 6 * cells * width
    start = 1 + 6 * (cells - 4) * width
    letters = bytearray(b"M" * n)
    letters[start : start + 6 * width : 6] = b"V" * width
    word = letters.decode()
    stats = {}
    phases = compile_word(
        word, policy="cube", cells=cells, depth=1, tails=2, stats=stats
    )
    cost = replay(word, phases)
    assert stats["batches"] and _saw_batch(n, phases, 1, 2)
    print("concentrated", n, cost, stats)


def main():
    if not __debug__:
        raise SystemExit("Run with assertions enabled.")
    controls()
    layouts()
    signed_edges()
    from allfold import compile_word

    total = 0
    for length in range(11):
        for letters in product("MV", repeat=length):
            word = "".join(letters)
            for policy in ("proof", "cube", "base", "fast", "auto"):
                challenge(word, compile_word(word, policy=policy))
            total += 1
    print(
        f"all {total} targets through ten marks passed all five policies with mirrors and final-sign tests"
    )
    for n in (
        63,
        64,
        65,
        255,
        256,
        257,
        1023,
        1024,
        1025,
        2047,
        2048,
        2049,
        4095,
        4096,
        4097,
    ):
        raw = shake_256(b"crease/all-audit/1").digest(n)
        corpus = [
            "V" * n,
            ("MV" * n)[:n],
            ("MMVV" * n)[:n],
            "M" * (n // 2) + "V" * (n - n // 2),
            "M" + "V" * (n - 2) + "M",
            "".join("MV"[i.bit_count() % 2] for i in range(n)),
            "".join("MV"[b == 0] for b in raw),
            "".join("MV"[b % 2] for b in raw),
        ]
        print(f"n={n}", [challenge(w, compile_word(w)) for w in corpus])
    for order in (12, 16):
        n = 1 << order
        for label, word in (
            ("uniform", "M" * n),
            ("alternating", "MV" * (n // 2)),
            ("de Bruijn", debruijn(order)),
        ):
            results = {}
            for policy in ("base", "cube", "proof", "fast", "auto"):
                stats = {}
                p = compile_word(word, policy=policy, stats=stats)
                results[policy] = challenge(word, p), stats["batches"]
            print(f"{label} n={n}, turns and candidate batches", results)
            assert results["auto"][0] <= min(results[k][0] for k in ("base", "fast"))
    forced(compile_word)


if __name__ == "__main__":
    main()
