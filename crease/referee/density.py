"""Independent adversarial check of Sections 3–4 of all-words.tex (345f0e3).

Enumerate every tied cell and legal shift in finite localization problems.
Use exact integer and rational bounds on the potential. The scaled instances
test local reasoning, not the size threshold of the asymptotic construction.
"""
from collections import Counter, defaultdict
from fractions import Fraction
from itertools import combinations
from math import isqrt, prod


def potential(m, M, r):
    """2**V, where V = lg M - 2**r lg(M/m)."""
    return M * Fraction(m, M) ** (2**r)


def steps(A, M, C, k, r, stats):
    """Yield (shift or None, lower origin, width, survivors relative to origin)."""
    assert r > 0 and 0 <= min(A) <= max(A) < M
    w = (M + C - 1) // C
    m = len(A)
    old = potential(m, M, r)
    cells = defaultdict(set)
    for x in A:
        cells[x // w].add(x)
    v = max(map(len, cells.values()))
    assert len(cells) <= C and v * C >= m
    for j, J in cells.items():
        if len(J) != v:
            continue
        if (j + 1) * w > M:
            stats["clipped"] += 1
        outside = {y for y in A if abs(y // w - j) > 9}
        if (m - len(outside)) * k > m:
            assert v * 19 * k > m
            assert potential(v, w, r) >= old * Fraction(M, w) ** (2**r - 1) / (19 * k) ** (2**r)
            stats["concentrations"] += 1
            yield None, j * w, w, {x - j * w for x in J}
            continue

        far = Counter(y - x for x in J for y in outside)
        assert len(far) <= M + w and min(map(abs, far)) >= 8 * w
        required = (v * len(outside) + M + w - 1) // (M + w)
        assert max(far.values()) >= required >= 1
        # The implementation may accept a shift using matches inside the
        # neighborhood too. Include every such shift, not only maximizers.
        allowed = {y - x for x in J for y in A if abs(y - x) >= 8 * w}
        alpha = Fraction(k - 1, k) * Fraction(M, M + C) * Fraction(M, M + w)
        limit = old * Fraction(w, M) * alpha ** (2 ** (r - 1))
        for h in sorted(allowed):
            lower = {min(x, x + h) for x in J if x + h in A}
            if len(lower) < required:
                continue
            start = j * w + min(h, 0)
            bases = {x - start for x in lower}
            assert 0 <= min(bases) <= max(bases) < w
            assert potential(len(bases), w, r - 1) >= limit
            upper = {x + abs(h) for x in lower}
            assert lower.isdisjoint(upper) and lower | upper <= A
            stats["negative" if h < 0 else "positive"] += 1
            stats["threshold_above_one"] += int(required > 1)
            stats["padded_left"] += int(start < 0)
            yield h, start, w, bases


def clipped_chain(stats):
    # Concentration, a negative match, then a match whose padded origin
    # equals -1 in the local coordinate system. Actual survivors stay legal.
    C, k, w = 128, 2, 253
    M = w * C * C
    h1, h2 = -24 * w, -251
    first = 10 * w * C + 3 * w
    A = {first + i + t for i in [0, 3, 250, 251] for t in [0, -h1]}
    margin = 2 * w * C + 1
    assert margin <= min(A) and max(A) < M - margin
    start, B, r = 0, A, 2
    for target in (None, h1, h2):
        h, x, M, B = next(row for row in steps(B, M, C, k, r, stats) if row[0] == target)
        start += x
        r -= int(h is not None)
    assert (x, B, start) == (-1, {1}, first - 1)
    lifted = {start + b + u + v for b in B for u in (0, -h1) for v in (0, -h2)}
    assert len(lifted) == 4 and lifted <= A
    # Two tempting changes both break the subset invariant.
    assert not {x - h2 for x in lifted} <= A  # retain upper endpoint
    assert not {x + 1 for x in lifted} <= A  # clamp origin to zero without rebasing
    print("Signed chain, lifted survivors:", sorted(lifted))


def budget_boundaries():
    # Check the scalar inequalities at both ends of each L bin. No need
    # to allocate a lane or exponentiate to the size of the input.
    for s in range(12, 513):
        for L in (2 ** (s - 1), 2**s - 1):
            C = L**4
            for k, P in [(L, L - 12 * s * s), (s, L - L // isqrt(s))]:
                if k == s and s < 64:
                    continue
                assert P >= 4 * s and C >= (38 * k) ** 2
                assert Fraction(2, k - 1) + Fraction(6, C) <= Fraction(3, k)
                V = L - 8 * s - 4 - P - 4 * s * s - Fraction(3 * L, k)
                assert V >= 6 * s * s
                if k == s:
                    assert V * V * 4 * s >= L * L


def shortest(A, M, C, stats):
    """Challenge the proposed alternative without concentration steps."""
    S = sorted(A)
    m = len(S)
    k = (m + C - 1) // C
    spans = [(S[i + k - 1] - S[i] + 1, i) for i in range(m - k + 1)]
    w = min(spans)[0]
    assert w <= (M + C - 1) // C
    # If some w-window had k+1 points this minimum would be too short.
    assert all(S[i + k] - S[i] >= w for i in range(m - k))
    # Enumerate every minimizer in the sparse sweep. For dense tests
    # sample first and last to avoid a quadratic number of histograms.
    starts = [i for width, i in spans if width == w]
    if M >= 4096:
        starts = sorted({starts[0], starts[-1]})
    for i in starts:
        a = S[i]
        J = S[i : i + k]
        far = [y for y in S if not a - 8*w <= y < a + 9*w]
        assert len(far) >= m - 17*k
        hist = Counter(y - x for x in J for y in far)
        assert len(hist) <= M + w
        stats["windows"] += 1
        if not hist:
            assert m <= 17*k
            continue
        assert min(map(abs, hist)) >= 8*w
        best = max(hist.values())
        assert best * (M + w) >= k * (m - 17*k)
        if M >= C*C and m >= C > 37:
            assert best * C*C * M >= (C-36) * m*m
            assert best * C * M*M >= (C-37) * w * m*m
            stats["large"] += 1
        for h, v in hist.items():
            if v == best:
                stats["maximizers"] += 1
                low = {min(x, x + h) for x in J if x + h in A}
                assert max(low) - min(low) < w and len(low) >= best
                assert low | {x + abs(h) for x in low} <= A


def shortest_checks():
    stats = Counter()
    grid = [0, 1, 2, 4, 12, 13, 52, 64, 65, 113, 121, 123]
    for m in range(1, len(grid) + 1):
        for S in combinations(grid, m):
            for C in (2, 3, 5, 9, 12):
                shortest(set(S), 124, C, stats)
    # Merely meeting w <= ceil(M/C) is insufficient. The first two
    # candidates of a legal interior set have no far partner at width 64.
    A = {129} | set(range(192, 319))
    assert len(A) == 128 and max(A) - min(A) < 8 * 64
    shortest(A, 4096, 64, stats)
    # Uneven occupation, residues, holes and clipped ends.
    for M in (4096, 4097, 5101):
        for A in (
            set(range(0, M, 3)), set(range(M//2)),
            {x for x in range(M) if (x*x + 23*x) % 173 < 73}
        ):
            shortest(A, M, 64, stats)
    assert stats["large"]
    print("Shortest windows passed:", dict(sorted(stats.items())))


def moment_trial(S, n, widths, k, divisor):
    """Exact Jensen and derandomization checks with a rescaled cutoff.

    The input is the minority set, not its possible centers. Ordered pairs
    of endpoints with an integral midpoint give a second way to compute
    the conditional weights, without scanning center-radius triples.
    """
    scale = prod(w*w for w in widths)
    D = len(widths) * scale
    centers = defaultdict(set)
    for x in S:
        for y in S:
            if y >= x and (y-x) % 2 == 0:
                centers[(y-x)//2].add((x+y)//2)
    probs = {}
    A = [0] * n
    for w in widths:
        total = 0
        for r in range(w):
            multiplicity = w if r == 0 else 2*(w-r)
            mass = multiplicity * (scale // (w*w))
            probs[w, r] = mass
            total += multiplicity * len(centers[r])
            for c in centers[r]:
                A[c] += mass
        assert total * (n + 2*w) >= w*w * len(S)**2
    assert sum(probs.values()) == D
    assert sum(x**k for x in A) * n**(k-1) >= sum(A)**k

    live = set(range(n))
    selected = {}
    for i in range(k):
        previous = sum(A[c]**(k-i) for c in live)
        weighted = excluded = 0
        options = []
        for (w, r), mass in probs.items():
            score = sum(A[c]**(k-i-1) for c in live & centers[r])
            weighted += score * mass
            if w in selected or r * divisor < w:
                excluded += mass
            else:
                options.append((score, w, r))
        assert weighted == previous
        best, w, r = max(options, key=lambda row: (row[0], -row[1], -row[2]))
        assert best * D >= previous - excluded * n * D**(k-i-1)
        selected[w] = r
        live &= centers[r]
    radii = sorted(selected.values())
    assert all(y >= 8*x for x, y in zip(radii, radii[1:]))
    assert live == {c for c in range(n) if all(c-r in S and c+r in S for r in radii)}
    return radii, live


def moment_checks():
    for n, widths in [(193, (3, 48)), (1601, (2, 32, 512))]:
        examples = [
            set(range(n//2)),
            set(range(0, n, 2)),
            {x for x in range(n) if (x*x + 23*x) % 173 < 73},
        ]
        outcomes = [moment_trial(S, n, widths, len(widths), 2) for S in examples]
        # The parity set has no same-parity center at mandatory radius 1.
        if widths[0] == 2:
            assert outcomes[1][1].isdisjoint(examples[1])
        print("Radius trials:", [(r, len(c)) for r, c in outcomes])
    # At a tiny width, discarding r=0 before estimating the mean
    # can delete its entire mass. The proof must charge exclusions.
    S = {x for x in range(64) if x % 4 < 2}
    assert moment_trial(S, 64, (2,), 1, 2) == ([1], set())


def renewal_checks():
    """Sum coefficients directly, without simulating normalized first passage.

    P(z)=(a+b*z+c*z*z)/8, lambda=1/q, beta=1/16, J=4. All
    subprobability triples on this mesh are considered, including those
    without a constant term. A good center requires P(1/lambda)>=1+beta.
    """
    count = 0
    J, K = 4, 1024
    for a in range(9):
        for b in range(9-a):
            for c in range(9-a-b):
                eligible = [q for q in (2, 3, 5)
                            if 16*(a + b*q + c*q*q) >= 17*8]
                if not eligible:
                    continue
                # T_k=P+P^2+...+P^k=P*(1+T_{k-1}), in units 8^-k.
                total = [0] * (2*J+2)
                scale = 1
                for _ in range(K):
                    total[0] += scale
                    total = [a*x + b*y + c*z for x, y, z in
                             zip(total, [0]+total, [0, 0]+total)]
                    scale *= 8
                for q in eligible:
                    for j in range(J, 2*J+1):
                        if j % 2 == 0:
                            assert 4*q**j * total[j] >= scale
                        assert 2*q**(j+1) * (total[j]+total[j+1]) >= scale
                        count += 1
                if (a, b, c) == (0, 0, 8):
                    assert total[5] == 0 and total[6] == scale
    print("Renewal tests passed:", count, "coefficient bounds including odd overshoot")


def main():
    if not __debug__:
        raise SystemExit("Run without -O to keep checks enabled")
    stats = Counter()
    challenge = [0, 1, 2, 24, 30, 31, 72, 74, 93, 117, 118, 123]
    for m in range(1, len(challenge) + 1):
        for S in combinations(challenge, m):
            assert list(steps(set(S), 124, 48, 2, 2, stats))
    # A dense case with an actual threshold above one.
    assert list(steps((set(range(0, 2048, 2)) - {2}) | {513}, 2048, 64, 2, 3, stats))
    clipped_chain(stats)
    assert all(stats[key] > 0 for key in (
        "clipped", "concentrations", "positive", "negative",
        "threshold_above_one", "padded_left"
    ))
    budget_boundaries()
    shortest_checks()
    moment_checks()
    renewal_checks()
    print("Density tests passed:", dict(sorted(stats.items())))


if __name__ == "__main__":
    main()
