"""Compression measures on words over a small alphabet given as Python str (e.g. 'M','V').
All exact except repair() (RePair heuristic upper bound on the smallest grammar)."""
COMP = {'M': 'V', 'V': 'M'}
def rc(u): return ''.join(COMP[ch] for ch in reversed(u))
def runs(w): return 1 + sum(1 for a, b in zip(w, w[1:]) if a != b) if w else 0
def lz77(w, with_rc=False):
    """Greedy LZ77 (self-overlapping sources allowed): number of phrases. A phrase is the longest
    prefix of the rest that occurs starting at an earlier position, plus nothing (no extra letter);
    a letter with no earlier occurrence is a phrase of length 1.  with_rc: a phrase may also be the
    reverse complement of a substring of the already parsed prefix."""
    i = 0; z = 0; n = len(w)
    while i < n:
        L = 0
        # forward source: w[i:i+L] occurs starting before i  <=> found in w[:i+L-1]
        lo = 1
        while i + lo <= n and w.find(w[i:i + lo], 0, i + lo - 1) != -1: lo *= 2
        a, b = lo // 2, min(lo, n - i + 1)             # a works (or a = 0), b fails or is out of range
        while b - a > 1:
            m = (a + b) // 2
            if i + m <= n and w.find(w[i:i + m], 0, i + m - 1) != -1: a = m
            else: b = m
        L = a
        if with_rc:
            pre = w[:i]; lo = 1
            while i + lo <= n and rc(w[i:i + lo]) in pre: lo *= 2
            a, b = lo // 2, min(lo, n - i + 1)
            while b - a > 1:
                m = (a + b) // 2
                if i + m <= n and rc(w[i:i + m]) in pre: a = m
                else: b = m
            L = max(L, a)
        i += max(L, 1); z += 1
    return z
def distinct(w, l): return len({w[i:i + l] for i in range(len(w) - l + 1)})
def delta(w, lengths=None):
    """substring complexity max_l d_l / l (exact if lengths is None)."""
    n = len(w); best = 0.0
    for l in (lengths or range(1, n + 1)):
        if l <= n: best = max(best, distinct(w, l) / l)
    return best
def delta_rc(w):
    n = len(w); best = 0.0
    for l in range(1, n + 1):
        best = max(best, len({min(w[i:i + l], rc(w[i:i + l])) for i in range(n - l + 1)}) / l)
    return best
def repair(w):
    """RePair: repeatedly replace a most frequent pair (non-overlapping, left to right) while it
    occurs twice. Returns grammar size = total length of right-hand sides (start rule included)."""
    seq = list(w); size = 0; nxt = 0
    while True:
        cnt = {}; i = 0; last = {}
        for i in range(len(seq) - 1):
            pr = (seq[i], seq[i + 1])
            if last.get(pr) == i - 1 and seq[i] == seq[i + 1]: last[pr] = -5; continue   # aaa: count once
            cnt[pr] = cnt.get(pr, 0) + 1; last[pr] = i
        if not cnt: break
        pr, c = max(cnt.items(), key=lambda kv: kv[1])
        if c < 2: break
        new = ('N', nxt); nxt += 1; out = []; i = 0
        while i < len(seq):
            if i + 1 < len(seq) and (seq[i], seq[i + 1]) == pr: out.append(new); i += 2
            else: out.append(seq[i]); i += 1
        seq = out; size += 2
    return size + len(seq)
