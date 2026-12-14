"""Greedy shared radii. All comparisons use integers, including the tilt."""
from math import lcm


def eligible(S, R, n, widths, J):
    """Test Z(c) >= 1 + 1/J. Return centers and the exact ratio tau."""
    a, b = (J+1)*n - J*len(R), J*len(S)
    den = lcm(*(w*w for w in widths))
    law = [0]*max(widths)
    for w in widths:
        unit = den // (w*w)
        law[0] += w*unit
        for r in range(1, w):
            law[r] += 2*(w-r)*unit
    weight = [a if x in S else b if x in R else 0 for x in range(n)]
    good = []
    for c in range(n):
        score = sum(law[r]*weight[c-r]*weight[c+r]
                    for r in range(min(len(law), c+1, n-c)))
        if J*score >= (J+1)*b*b*den*len(widths):
            good.append(c)
    return good, a, b


def select(S, R, n, widths, ratio, J, j, trace=None):
    """Freeze each center on first reaching j. Use only the winning prefix."""
    if not S or len(S | R)*2 > n or S & R or J < 2 or not J <= j < 2*J:
        raise ValueError("two disjoint minority subsets and J <= j < 2J required")
    if min(widths) < ratio or len(set(widths)) != len(widths) or ratio < 2:
        raise ValueError("invalid scales")
    good, a, b = eligible(S, R, n, widths, J)
    pending = {c: 0 for c in good}
    # The common factor b^(j+1) makes even the overshoot score integral.
    factor = [a**x * b**(j+1-x) for x in range(j+2)]
    K = 8*J*J
    pool, scales, radii = S | R, sorted(widths), []
    frozen, best = 0, None
    for i in range(min(K, len(scales))):
        if not pending:
            break
        table = [f*max(0, K-i-1-2*J*max(j-x, 0)) for x,f in enumerate(factor)]
        highest = -1
        for w in scales:
            for r in range((w+ratio-1)//ratio, w):
                counts = {c: x + (c-r in S) + (c+r in S)
                          for c,x in pending.items() if c-r in pool and c+r in pool}
                score = sum(table[x] for x in counts.values())
                if score > highest:
                    highest, chosen, step, updated = score, w, r, counts
        if trace is not None:
            trace.append((step, frozen+highest, len(updated)))
        radii.append(step)
        scales.remove(chosen)
        accepted = {c for c,x in updated.items() if x >= j}
        frozen += sum(table[updated[c]] for c in accepted)
        pending = {c:x for c,x in updated.items() if x < j}
        if accepted and (not best or len(accepted) > len(best[1])):
            best = sorted(radii), accepted
    return best
