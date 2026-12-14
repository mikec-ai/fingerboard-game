"""Exact coefficient certificate for all-words.tex at 345f0e3, sections 5–6.

No planner code or numerical libraries are used. The density argument and
validity of the folding phases are separate hypotheses. Let B be the integer
budget P in the paper, a=ln 2, z=B/2^floor(lg B) and

    F(z) = z/2 + sum_j g(2^j z),  g(x) = x 2^(-x),  j >= 0.

We check the curvature of the first four terms. Every higher term is convex
on [1,2], hence so is the pointwise limit. F(1)=F(2) bounds the full sum.
The proof of the rank identity below applies for every integer lane length.
The small exhaustive sweep checks its implementation, especially equality.
"""

from fractions import Fraction as Q


def signed_eighth(n):
    """An increasing function on the whole line, including negative values."""
    return n**8 if n >= 0 else -(n**8)


def endpoint(i, j):
    """Round 100 * 4^j * (.693 x - 2) * 2^(-x) down, x = 2^j i/8."""
    t = i << j
    num = 100 * 4**j * (693 * t - 16000)
    den = 8000
    target = signed_eighth(num)
    factor = den**8 << t
    lo, hi = -abs(num) - 1, abs(num) + 1
    while lo + 1 < hi:
        mid = (lo + hi) // 2
        if signed_eighth(mid) * factor <= target:
            lo = mid
        else:
            hi = mid
    assert signed_eighth(lo) * factor <= target < signed_eighth(hi) * factor
    return lo


def curvature(cells):
    """Per-cell lower bounds for F'' / ln 2 in hundredths.

    q(x)=(a*x-2)*2^(-x) has derivative a*(3-a*x)*2^(-x). Thus each
    minimum occurs at an endpoint. At those endpoints replace a by .693
    in the linear factor only. The atanh series at 1/3 proves this bound.
    """
    assert 2 * sum(Q(1, k * 3**k) for k in (1, 3, 5)) > Q(693, 1000)
    assert 16 * Q(693, 1000) > 2  # omitted terms convex
    step = 8 // cells
    assert cells * step == 8
    return [
        sum(min(endpoint(i, j), endpoint(i + step, j)) for j in range(4))
        for i in range(8, 16, step)
    ]


def enclose_peak():
    # F(1); g(2x)/g(x) = 2^(1-x), decreasing from x=128 onward.
    partial = Q(1, 2) + sum(Q(x, 1 << x) for x in (1, 2, 4, 8, 16, 32, 64))
    tail = Q(128, 1 << 128) / (1 - Q(2, 1 << 128))
    unit = 10**35
    a = int(partial * unit)
    assert a < partial * unit < (partial + tail) * unit < a + 1
    return a, a + 1


def rank_checks():
    """Compare two integer interpretations of the step price.

    Each removed request gets its own rank r in descending order. In a
    batch starting at m, r<=m so the price at r dominates that paid at m.
    For k=floor(lg B), the scaled price B*2^(-d(r)) in units of z starts
    at 1 and adds 2^j precisely when r < N*2^(-z*2^j), j=0,1,...
    At equality the cheaper depth remains feasible.
    """
    tested = equal = negative = 0
    for B in (*range(1, 34), 63, 64, 65, 127, 128, 129):
        k = B.bit_length() - 1
        for N in range(2, 66):
            previous = None
            for r in range(1, N // 2 + 1):
                # Direct depth search, including the positive continuation
                # of price at negative depths, only for the bound.
                d = k
                while N**(1 << max(0, d)) > r**(1 << max(0, d)) << (B << max(0, -d)):
                    d -= 1
                # Independently count strict dyadic jumps at this rank.
                left, right = r**(1 << k), N**(1 << k)
                units, j = 1, 0
                while left << (B << j) < right:
                    units += 1 << j
                    j += 1
                equal += (left << (B << j)) == right
                negative += d < 0
                assert units == 1 << (k - d)
                assert previous is None or previous >= units
                previous = units
                tested += 1
    assert equal and negative
    return tested, equal, negative


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without -O")
    lower = curvature(8)
    assert min(lower) > 0
    assert min(curvature(4)) <= 0  # coarser enclosure inconclusive
    print("Curvature lower bounds in hundredths:", lower)
    lo, hi = enclose_peak()
    print("Strict endpoint enclosure:", lo, hi, "in units of 10^(-35)")
    print("Rank checks, equality cases, negative depths:", *rank_checks())
