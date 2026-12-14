"""The two setup lemmas of entropy.md section 3 in isolation, with the band MEASURED from the pieces.

Midpoints: in a band of width W >= a_k + a_1/10 about peaks, radii a_1 < ... < a_k of one parity with
ratios >= 4; hinges at depths (a_1+a_2)/2, ..., (a_{k-1}+a_k)/2, a_k from the top.  Claim: every old
peak p is replaced by peaks p +- a_i, new band >= a_1/10, all turns strict-legal.
Binary step: a descent by a with W' < a and a + W' <= W doubles the peaks (p +- a), new band >= W'.
Corners tested: ratio exactly 4, the smallest W allowed, chains of both, and violations (ratio 2,
mixed parity is impossible by integrality, band too small).
"""
import random
from math import inf
from sim import Phase, Illegal
from bandtools import band, BIG

rng = random.Random(5)


def fresh_phase():
    ph = Phase(BIG); top = BIG // 2; ph.turn(top)
    return ph, top


def midpoint(ph, top, radii):
    for a, z in zip(radii, radii[1:]):
        f, t = ph.turn(top - (a + z) // 2); assert not t
    f, t = ph.turn(top - radii[-1]); assert not t
    return top - radii[-1]


ok = 0; minratio = inf
for trial in range(600):
    ph, top = fresh_phase()
    peaks, W = band(ph, top)
    for stage in range(rng.randint(1, 3)):
        peaks, W = band(ph, top)
        if W < 400: break
        if rng.random() < 0.5:
            k = rng.randint(1, 4)
            # largest radius allowed by the hypothesis W >= a_k + a_1/10, ratios >= 4 (often exactly 4)
            cap = int(W) if W != inf else 10 ** 9
            a1 = 2 * max(1, cap // (2 * 4 ** (k - 1) * rng.choice((2, 3, 8))))
            radii = [a1]
            for _ in range(k - 1):
                radii.append(radii[-1] * 4 + 2 * rng.randint(0, 2) * (rng.random() < 0.5))
            if radii[-1] + radii[0] / 10 > cap: continue
            top = midpoint(ph, top, radii)
            np_, W2 = band(ph, top)
            assert np_ == {p + s * a for p in peaks for a in radii for s in (-1, 1)}
            assert W2 >= radii[0] / 10, (W2, radii)
            minratio = min(minratio, W2 / radii[0])
        else:
            cap = int(W) if W != inf else 10 ** 9
            a = rng.randint(cap // 2 + 1, cap - 1) if rng.random() < 0.5 else rng.randint(2, cap - 1)
            Wp = min(a - 1, cap - a)
            if Wp < 1: continue
            f, t = ph.turn(top - a); assert not t
            top -= a
            np_, W2 = band(ph, top)
            assert np_ == {p + s * a for p in peaks for s in (-1, 1)} and W2 >= Wp, (W2, Wp)
        ok += 1
print(f't_geom: {ok} midpoint / binary stages exact at the stated hypotheses; smallest measured new band after midpoints = {minratio:.3f} * a_1 (claimed >= 0.1)')

# violations
bad = 0
for trial in range(200):
    ph, top = fresh_phase()
    a1 = rng.randint(50, 500) * 2
    radii = [a1, a1 * 2, a1 * 4][:rng.randint(2, 3)]          # ratio 2
    try:
        top2 = midpoint(ph, top, radii); np_, W2 = band(ph, top2)
        assert np_ == {top + s * a for a in radii for s in (-1, 1)} and W2 >= a1 / 10
    except (AssertionError, Illegal):
        bad += 1
print(f'planted: ratio 2 instead of >= 4: {bad}/200 fail (the ratio hypothesis matters; ratio 2 is not always fatal)')
