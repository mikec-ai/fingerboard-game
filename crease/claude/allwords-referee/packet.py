"""Referee's own phase builder, from Section 1 of all-words.tex."""
from itertools import combinations


def sep_ok(H, t):
    T = t[-1]
    return all(H[i] > sum(H[i + 1:]) + 2 * T for i in range(len(H)))


def tail_ok(t):
    j = [b - a for a, b in zip([0] + list(t), t)]
    return j[0] > 0 and all(x < y for x, y in zip(j, j[1:]))


def subset_sums(H):
    out = {0}
    for g in H:
        out |= {x + g for x in out}
    return sorted(out)


def phase_r2l(B, H, t, face):
    """right-to-left: setup pivots p0=B+D/2, p_i=p_{i-1}-H_i/2, tails B-t_j. Right side moves."""
    D = sum(H)
    assert all(g % 2 == 0 for g in H)
    p = B + D // 2
    ph = [(p, "R", "M")]
    for g in H:
        p -= g // 2
        ph.append((p, "R", "M"))
    assert p == B
    ph += [(B - x, "R", face) for x in t]
    return ph


def phase_l2r(B, H, t, face):
    """mirror image about B+D/2: pivots rise to B+D, tails at B+D+t_j. Left side moves."""
    D = sum(H)
    p = B + D // 2
    ph = [(p, "L", "M")]
    for g in H:
        p += g // 2
        ph.append((p, "L", "M"))
    ph += [(B + D + x, "L", face) for x in t]
    return ph
