"""Measure the clean band of a folded configuration directly from its pieces."""
from math import inf
BIG = 10 ** 12


def band(ph, top):
    """Largest W such that at every depth in (0, W) below top the preimages are exactly peak +- depth."""
    peaks, W = set(), inf
    for lo, hi, s, c in ph.pieces:
        wl = s * lo + c if abs(lo) != inf else -inf
        wh = s * hi + c if abs(hi) != inf else -inf
        if wl == top or wh == top:
            peaks.add(lo if wl == top else hi)
            other = wh if wl == top else wl
            W = min(W, top - other)
        else:
            W = min(W, top - max(wl, wh))
    return peaks, W


