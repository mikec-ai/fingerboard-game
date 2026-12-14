"""Phase builder for the contiguous-block construction (source-rate note section 1), derived by
the referee from the text: tuple setup of entropy-tiles.md section 1 with d_i = i, A = k, and a
unit roll at depths 1..k.  All turns fold the world right side onto the left (x -> p - |x - p|),
so "depth z below apex c" is world c - z.

Lane: X(i) = q + Q*parity + P*i, P = 2Q, columns numbered 1..Q (col(x) = (x-1) % Q + 1).
mode 'dense' : apex X(b)-1-2k+P*sum(h)/2, first radii P*r_i+k, binary P*h_i/2, fan |P*e_l+k|, roll
mode 'sparse': apex X(b)-1-k +P*sum(h)/2,                      binary,          fan,          roll
mode 'init'  : apex X(b)-1   +P*sum(h)/2,                      binary,                        roll
Targets (right arms of wanted peaks): X(b + e_l + r_i + subset) + (step-1), reversed layer.
"""
from itertools import product


def col(x, Q):
    return (x - 1) % Q + 1


def midpoints(top, radii):
    """Hinge worlds for the midpoint construction with radii a_1<...<a_m measured from top."""
    out = [top - (a + z) // 2 for a, z in zip(radii, radii[1:])]
    for a, z in zip(radii, radii[1:]):
        assert (a + z) % 2 == 0
    out.append(top - radii[-1])
    return out


def build(k, Q, q, parity, b, mode, radii=(), gaps=(), fan=()):
    P = 2 * Q
    X = lambda i: q + Q * parity + P * i
    shift = {'dense': 2 * k, 'sparse': k, 'init': 0}[mode]
    axes = [X(b) - 1 - shift + P * sum(gaps) // 2]
    if mode == 'dense':
        axes += midpoints(axes[-1], [P * r + k for r in radii])
    else:
        assert not radii
    for h in gaps:
        axes.append(axes[-1] - P * h // 2)
    if mode != 'init':
        assert fan and (all(e > 0 for e in fan) or all(e < 0 for e in fan))
        axes += midpoints(axes[-1], [abs(P * e + k) for e in fan])
    else:
        assert not fan
    nsetup = len(axes)
    top = axes[-1]
    axes += [top - t for t in range(1, k + 1)]
    subs = [0]
    for h in gaps:
        subs = subs + [s + h for s in subs]
    lanes = sorted(b + e + r + s for e in (fan or [0]) for r in (radii or [0]) for s in subs)
    return dict(axes=axes, nsetup=nsetup, lanes=lanes, starts=[X(i) for i in lanes], top=top)
