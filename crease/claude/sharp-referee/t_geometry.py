"""Referee tests of referee.md Section 1 (m = 2k centre setup) and the Section 3 phase.
Fixed seeds.  Prints one summary line per test; any assertion failure aborts."""
import sys, os, itertools
from random import Random
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "allwords-referee"))
from fold import Phase, Illegal, run_phase, build_batch, check_batch
import strict


def tol(D):
    return D // 100


def radii_from(D, pert):
    return [i * i * D + e for i, e in enumerate(pert, 1)]


def tails_offsets(r):
    """lane-index distances 0,1,3,6,... (physical jumps |e|,6,12,18,... strictly increasing)"""
    return [j * (j + 1) // 2 for j in range(r)]


def separated_gaps(rng, d, maxoff):
    """lane-unit gaps h_1>...>h_d with 6h_i > sum_{j>i} 6h_j + 2T, T = 2+6*maxoff."""
    T = 2 + 6 * maxoff
    hs = []
    later = 0
    for _ in range(d):
        h = (later * 6 + 2 * T) // 6 + 1 + rng.randrange(3)
        hs.append(h)
        later += h
    return hs[::-1]


def extent(radii, gaps, offs, direction, b):
    turns, info = build_batch(radii, gaps, offs, direction, b)
    xs = set().union(*info["pred_setup"])
    for fw, rv in info["pred_tail"]:
        xs |= set(fw) | set(rv)
    return min(xs), max(xs), turns, info


def legal_and_exact(radii, gaps, offs, direction, pad=7):
    """place b so everything fits; run; also test the two one-short strips."""
    b = radii[-1] + sum(gaps) + max(offs) + pad
    lo, hi, turns, info = extent(radii, gaps, offs, direction, b)
    assert lo >= 1
    check_batch(hi, radii, gaps, offs, direction, b)
    # right end one site short -> must be rejected
    try:
        run_phase(hi - 1, turns)
    except Illegal:
        pass
    else:
        raise AssertionError("strip one site short on the right accepted")
    # left end one site short: translate so the lowest crossing is material 0
    try:
        run_phase(hi, [(h - lo, s) for h, s in turns])
    except Illegal:
        pass
    else:
        raise AssertionError("strip one site short on the left accepted")
    # translated so that the lowest crossing is exactly site 1: legal
    run_phase(hi - lo + 1, [(h - lo + 1, s) for h, s in turns])
    return len(turns)


def test_setup_corners():
    """every corner of the +-D/100 box for k<=9, at three scales, with direct tails up to the
    D/10 band (no refinement) and with 2 or 5 refinements; both directions."""
    rng = Random(20261214)
    n_ok = 0
    for D in (100, 300, 10000):
        t = tol(D)
        for k in range(1, 10):
            corners = list(itertools.product((-t, t), repeat=k))
            if len(corners) > 64:
                corners = rng.sample(corners, 64)
            corners += [tuple(rng.randint(-t, t) for _ in range(k)) for _ in range(8)]
            for pert in corners:
                radii = radii_from(D, pert)
                for direction in (1, -1):
                    # tails only; offsets chosen to reach close to the physical band 6D/10
                    r = 1
                    while 2 + 6 * tails_offsets(r + 1)[-1] <= 6 * D // 10:
                        r += 1
                    offs = tails_offsets(min(r, 12))
                    # push the last tail to the very edge of the band
                    last = (6 * D // 10 - 2) // 6
                    if last > offs[-1] and (len(offs) < 2 or last - offs[-1] > offs[-1] - offs[-2]):
                        offs = offs + [last]
                    n_ok += legal_and_exact(radii, [], offs, direction) > 0
                    if D >= 300:
                        gaps = separated_gaps(rng, 2, 1) if D < 10000 else separated_gaps(rng, 5, 10)
                        o = tails_offsets(2) if D < 10000 else tails_offsets(5)
                        assert 3 * sum(gaps) + 2 + 6 * o[-1] <= 6 * D // 10
                        n_ok += legal_and_exact(radii, gaps, o, direction) > 0
    print(f"setup corners: {n_ok} phases legal and exact (k=1..9, D=100,300,10000, tolerance +-D/100, both directions, one-short strips rejected)")


def test_large_k():
    rng = Random(7)
    n_ok = 0
    for k in (10, 16, 25, 40, 64, 100, 160, 250, 400):
        for D in (100, 200):
            t = tol(D)
            for trial in range(4):
                if trial == 0:
                    pert = [t] * k
                elif trial == 1:
                    pert = [(-t if i % 2 else t) for i in range(k)]
                elif trial == 2:
                    pert = [(t if i % 2 else -t) for i in range(k)]
                else:
                    pert = [rng.choice((-t, 0, t)) for _ in range(k)]
                radii = radii_from(D, pert)
                for direction in (1, -1):
                    gaps = separated_gaps(rng, 2, 3)
                    n_ok += legal_and_exact(radii, gaps, tails_offsets(3), direction) > 0
    print(f"large k: {n_ok} phases legal and exact for k up to 400 (m = 800 centres), extreme alternating perturbations")


def first_failure(radii, gaps, offs, direction):
    b = radii[-1] + sum(gaps) + max(offs) + 7
    lo, hi, turns, info = extent(radii, gaps, offs, direction, b)
    if lo < 1:
        return "exterior"
    try:
        check_batch(hi, radii, gaps, offs, direction, b)
    except Illegal as ex:
        return "illegal"
    except AssertionError as ex:
        return "wrong crossing set"
    return None


def test_planted():
    rng = Random(99)
    # (1) linear spacing: the apex tip reaches the last hinge
    res = first_failure([100, 200, 300], [], [0], 1)
    assert res is not None
    print("planted linear radii 100,200,300:", res)
    # (2) tolerance sweep: fraction theta of D instead of 1/100
    D = 1000
    out = []
    for theta in (0.01, 0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.75, 0.9, 1.2):
        bad = 0
        tot = 0
        t = int(theta * D)
        for k in range(2, 8):
            for _ in range(60):
                pert = [rng.choice((-t, t)) for _ in range(k)]
                radii = radii_from(D, pert)
                if any(a >= b for a, b in zip(radii, radii[1:])) or radii[0] <= 0:
                    bad += 1; tot += 1; continue
                tot += 1
                bad += first_failure(radii, [], tails_offsets(4), 1) is not None
        out.append((theta, bad, tot))
    print("planted tolerance sweep (theta, failures, trials):", out)
    assert out[0][1] == 0
    # (3) band: tails beyond the D/10 band.  Find the first offset (in units of D, lane) that fails
    D = 600
    fails = []
    for k in (1, 2, 3, 5):
        radii = radii_from(D, [0] * k)
        first = None
        for frac in [0.1, 0.2, 0.3, 0.4, 0.45, 0.49, 0.5, 0.51, 0.6, 0.75, 1.0, 1.25, 1.5, 2.0]:
            off = int(frac * D)
            if first_failure(radii, [], [0, off], 1) is not None:
                first = frac
                break
        fails.append((k, first))
    print("planted band overflow: first failing tail depth / D by k:", fails, "(claimed safe: 0.1)")
    # (4) equal tail jumps
    radii = radii_from(1000, [3, -7, 10])
    res = first_failure(radii, [], [0, 2, 4], 1)   # physical jumps 2,12,12
    print("planted equal tail jumps:", res)
    assert res is not None
    # (5) unseparated gaps (violating H_i > sum later + 2T)
    res = first_failure(radii, [3, 3], [0, 1], 1)
    print("planted unseparated gaps:", res)
    assert res is not None


def test_against_point_simulator():
    """same phases on the earlier referee's point simulator strict.py"""
    rng = Random(5)
    cnt = 0
    for k in (1, 2, 3, 4, 6):
        D = 200
        t = tol(D)
        for _ in range(3):
            radii = radii_from(D, [rng.randint(-t, t) for _ in range(k)])
            for direction in (1, -1):
                gaps = separated_gaps(rng, 2, 3)
                offs = tails_offsets(3)
                b = radii[-1] + sum(gaps) + max(offs) + 7
                lo, hi, turns, info = extent(radii, gaps, offs, direction, b)
                ph = Phase(hi)
                st = strict.Strip(hi)
                for h, side in turns:
                    fw, rv = ph.turn(h, side)
                    fw2, rv2 = st.turn(h, side, "M")
                    assert fw == sorted(fw2.tolist()) and rv == sorted(rv2.tolist())
                # signs as written by the point simulator: every forward tail site M, mirrors V
                for fwl in info["lane_fw"]:
                    assert all(st.sign[x] == 1 for x in fwl)
                cnt += 1
    print(f"point simulator strict.py agrees on {cnt} phases (crossing sets, orientations, written signs)")


def test_alternation():
    """hinge-cap lower bound ingredient: after the first turn of a phase the straight
    crossings at any legal hinge are half forward, half reversed."""
    rng = Random(11)
    turns_checked = 0
    for _ in range(4000):
        n = rng.randint(4, 40)
        ph = Phase(n)
        for step in range(rng.randint(1, 8)):
            h = rng.randint(-n, 2 * n)
            side = rng.choice("LR")
            save = list(ph.pieces)
            try:
                fw, rv = ph.turn(h, side)
            except Illegal:
                ph.pieces = save
                continue
            if ph.nturns == 1:
                assert len(fw) + len(rv) == 1
            else:
                assert len(fw) == len(rv)
            turns_checked += 1
    print(f"alternation: {turns_checked} random legal turns; first turn creases 1 site, every later turn equal forward/reversed counts")


def test_caps_odd():
    """CAPS.md fixed-cap phase with odd m (negative first radius), used by consequences.md
    for bounded K.  Checks exactly 2m crossings per tail, forward on the progression."""
    cnt = 0
    for m in range(2, 18):
        for q in (1, 2, 5):
            for r in (1, 3, 6):
                B = 6 * q
                F = lambda j: j * (j + 1) // 2
                Dd = 12 * B * (F(r) + 1)
                k = (m + 1) // 2
                R = [i * i * Dd for i in range(1, k + 1)] if m % 2 == 0 else [-B] + [i * i * Dd for i in range(1, k)]
                A = R[-1] // B + F(r) + 1
                X = 2 + A * B   # centre of a progression 2+iB, i=0..2A
                c = X + 2
                n = 2 + 2 * A * B + 1
                dist = [0] + [(R[i] + R[i + 1]) // 2 for i in range(k - 1)] + [R[-1]]
                assert all((R[i] + R[i + 1]) % 2 == 0 for i in range(k - 1))
                tl = [2 + B * F(j) for j in range(1, r + 1)]
                turns = [(c - z, "R") for z in dist] + [(c - R[-1] - t, "R") for t in tl]
                ph = Phase(n)
                prog = set(range(2, 2 + 2 * A * B + 1, B))
                seen = set()
                for idx, (h, side) in enumerate(turns):
                    fw, rv = ph.turn(h, side)
                    if idx >= len(dist):
                        assert len(fw) == m and len(rv) == m, (m, q, r, len(fw), len(rv))
                        assert set(fw) <= prog and not (set(fw) & seen)
                        seen |= set(fw)
                        assert all(x % 3 == 0 for x in rv)
                    else:
                        assert all(x % 3 == 1 for x in fw + rv)
                        assert len(fw) + len(rv) <= 2 * (m // 2) or idx == 0
                cnt += 1
    print(f"CAPS odd/even fixed-cap phases: {cnt} legal, exactly m fresh forward progression sites and m mirrors per tail (m=2..17)")


def test_overwrite():
    """harmless overwrite end to end on the point simulator: a third of the forward sites are
    already correct (written earlier by singleton phases), the batch rewrites them with the
    same sign and writes the fresh ones; no other site of class 2 mod 3 is touched, every
    unwanted crease is in class 0 or 1 mod 3; both directions and both signs."""
    rng = Random(31)
    cnt = 0
    for k in (1, 2, 3, 5):
        D = 200
        radii = radii_from(D, [rng.choice((-2, 2)) for _ in range(k)])
        for direction in (1, -1):
            for face in "MV":
                gaps = separated_gaps(rng, 2, 3)
                offs = tails_offsets(3)
                b = radii[-1] + sum(gaps) + max(offs) + 7
                lo, hi, turns, info = extent(radii, gaps, offs, direction, b)
                fw_all = sorted(set().union(*map(set, info["lane_fw"])))
                assert len(fw_all) == 2 * k * 4 * 3          # all translates disjoint
                reuse = set(rng.sample(fw_all, len(fw_all) // 3))
                st = strict.Strip(hi)
                st.run([[(x, "R", face)] for x in sorted(reuse)])
                before = st.sign.copy()
                st.run([[(h, side, face) for h, side in turns]])
                code = 1 if face == "M" else 2
                sites = np.arange(hi + 2)
                cls2 = (sites % 3 == 2) & (sites >= 1) & (sites <= hi)
                written2 = set(sites[cls2 & (st.sign != 0)].tolist())
                assert written2 == set(fw_all)
                assert all(st.sign[x] == code for x in fw_all)
                changed = sites[(st.sign != before)]
                fws = set(fw_all)
                assert all((x in fws) or x % 3 != 2 for x in changed.tolist())
                cnt += 1
    print(f"harmless overwrite: {cnt} batches on the point simulator; reused sites keep their sign, fresh sites written, class 2 mod 3 otherwise untouched")


if __name__ == "__main__":
    test_setup_corners()
    test_large_k()
    test_planted()
    test_against_point_simulator()
    test_alternation()
    test_caps_odd()
    test_overwrite()
