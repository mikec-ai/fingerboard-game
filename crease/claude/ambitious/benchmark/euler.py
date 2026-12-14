"""Matched-local-statistics controls: uniform Euler-tour shuffle preserving all (h+1)-mer counts.

Vertices are h-mers, the word is an Euler trail in the multigraph of its (h+1)-mers.  A uniformly
random trail with the same edge multiset and the same start is sampled by (i) a uniformly random
arborescence into the terminal vertex (Wilson's loop-erased walks on the multigraph), whose edges
become the LAST exits, (ii) a uniformly random order of the other exits at every vertex
(Kandel-Matias-Unger-Winkler 1996 / BEST theorem).  The output has the same first h and last h
letters and identical counts of every substring of length <= h+1.
"""
import math
import numpy as np

def kmer_ids(x, k):
    """ids of the n-k+1 windows of length k (k <= 62)."""
    n = len(x)
    if k == 0: return np.zeros(n + 1, dtype=np.int64)
    ids = np.zeros(n - k + 1, dtype=np.int64)
    for i in range(k): ids = (ids << 1) | x[i:n - k + 1 + i].astype(np.int64)
    return ids

def kmer_counts(x, k):
    ids = kmer_ids(x, k)
    return np.bincount(ids, minlength=1 << k) if k <= 24 else np.unique(ids, return_counts=True)

def euler_shuffle(x, h, rng, max_steps=None):
    x = np.asarray(x, dtype=np.uint8); n = len(x)
    assert 1 <= h < n and h <= 24
    ids = kmer_ids(x, h); mask = (1 << h) - 1
    start = int(ids[0]); term = int(ids[-1])
    src = ids[:-1]; lab = x[h:]
    c1 = np.bincount(src, weights=lab, minlength=1 << h).astype(np.int64)
    c0 = np.bincount(src, minlength=1 << h).astype(np.int64) - c1
    c0 = c0.tolist(); c1 = c1.tolist()
    verts = np.unique(src).tolist()
    in_tree = {term}; last = {}
    if max_steps is None: max_steps = 200 * n + 10 ** 6
    steps = 0; method = 'wilson'
    rnd = rng.random(1 << 16).tolist(); ri = 0
    for u in verts:
        if u in in_tree: continue
        cur = u
        while cur not in in_tree:
            if ri == len(rnd): rnd = rng.random(1 << 16).tolist(); ri = 0
            a0 = c0[cur]; a1 = c1[cur]
            b = 1 if rnd[ri] * (a0 + a1) < a1 else 0; ri += 1
            last[cur] = b; cur = ((cur << 1) | b) & mask
            steps += 1
            if steps > max_steps: break
        if steps > max_steps: break
        cur = u
        while cur not in in_tree:
            in_tree.add(cur); cur = ((cur << 1) | last[cur]) & mask
    if steps > max_steps:
        # fallback (still inside the class, not uniform): keep the original last exits
        method = 'orig-last'; last = {}
        for t in range(n - h - 1, -1, -1):
            v = int(src[t])
            if v not in last: last[v] = int(lab[t])
    for v in verts:                                  # reserve the last exits
        if v == term and method == 'wilson': continue
        if v in last:
            if last[v]: c1[v] -= 1
            else: c0[v] -= 1
    if method == 'orig-last' and term in last:
        pass
    out = np.empty(n, dtype=np.uint8); out[:h] = x[:h]
    res = [0] * (n - h); v = start
    rnd = rng.random(n - h).tolist()
    for t in range(n - h):
        a0 = c0[v]; a1 = c1[v]
        if a0 + a1 == 0:
            b = last[v]; last[v] = -1
            assert b >= 0
        elif rnd[t] * (a0 + a1) < a1:
            b = 1; c1[v] = a1 - 1
        else:
            b = 0; c0[v] = a0 - 1
        res[t] = b; v = ((v << 1) | b) & mask
    out[h:] = res
    return out, method

def same_counts(x, y, h):
    """True iff all substring counts up to length h+1 agree (checks lengths h+1 and the ends)."""
    return (len(x) == len(y) and np.array_equal(kmer_counts(x, h + 1), kmer_counts(y, h + 1))
            and np.array_equal(x[:h], y[:h]) and np.array_equal(x[-h:], y[-h:]))

def class_bits(x, h):
    """log2 of the size of the sub-class obtained by permuting all but the final exit at each h-mer
    (the indexed family of HARD.md section 2): a lower bound on the log-size of the control class."""
    x = np.asarray(x, dtype=np.uint8); n = len(x)
    ids = kmer_ids(x, h); src = ids[:-1]; lab = x[h:].astype(np.int64)
    # remove the final departure of each vertex
    order = np.arange(len(src)); lastpos = np.full(1 << h, -1, dtype=np.int64)
    np.maximum.at(lastpos, src, order)
    keep = np.ones(len(src), dtype=bool); keep[lastpos[lastpos >= 0]] = False
    d = np.bincount(src[keep], minlength=1 << h); a = np.bincount(src[keep], weights=lab[keep], minlength=1 << h).astype(np.int64)
    from scipy.special import gammaln
    lg = gammaln(d + 1) - gammaln(a + 1) - gammaln(d - a + 1)
    return float(lg.sum() / math.log(2))
