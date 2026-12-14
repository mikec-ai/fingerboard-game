# Study 024 · The one-fourteenth limit

[Five-page proof](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-024-fourteenth.pdf) · [Download the interactive HTML](Fourteenth.html) · [Lean theorem](../balance/Fourteenth.lean) · [Superbee record](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-024.md)

For any real b and positive spacing r, at least one of b, b+r, b+2r must be at distance **at least r/14** from every point of E. The largest Hausdorff dimension of any such subset of the line is

**s = log 2 / log (10/3) ≈ 0.575716642493445.**

A compact set attains the maximum. The proof of the upper bound applies to arbitrary sets, including unbounded ones. The [precise statement](../balance/Fourteenth.lean) contains no mask assumption. Equality at the edge of a window counts as a miss.

## What changed

In [Study 023](../survival/README.md) the base-57 example exceeded dimension ½ by shrinking the exclusion radius from 1/14 to 1/226 of the spacing. Here we hold it at 1/14.

| Class | Result at 1/14 | Evidence |
| --- | --- | --- |
| Cyclic masks, bases 2 through 256 | Maximum ½, realized in base 4 | Two exhaustive searches |
| 64 digits in base 4,073 | Dimension log 64 / log 4073 ≈ 0.500339 | [`beat_half`](../balance/Capacity.lean) |
| Fixed cyclic masks, unrestricted base | Supremum s over masks safe for every history | [`cyclic_sup`](../balance/Capacity.lean) |
| Ordinary closed unit cells | Supremum s, measured by log K / log M | [`plain_sup`](../balance/Capacity.lean) |
| Compact examples with subcritical Fourier decay | Supremum s | [`decay_sup`](../balance/Capacity.lean) |
| All subsets of the real line | Maximum s, attained on a compact set | [`sharp_fourteenth`](../balance/Fourteenth.lean) |

The base-4 pattern {0,2} remained the best at every search cutoff from 4 to 256. Repeated doubling crosses ½ at step six. We have no minimality result for base 4,073.

### The geometry

Three points x < y < z have an optimal equal-spacing fit at r = (z−x)/2, b = x−(x+z−2y)/4. Each error has absolute value |x+z−2y|/4. The radius rule at 1/14 is equivalent to the larger of y−x and z−y being at least 4/3 times the smaller. See [Fit](../balance/Fit.lean), [Anywhere](../balance/Anywhere.lean) and [Gluing](../balance/Gluing.lean).

Normalize the extreme points of a compact piece to 0 and 1. Its middle seventh must be empty apart from possible endpoints. If the two side intervals together have length at most 0.60, keep them. Otherwise use the two inner endpoints to exclude further regions. The remaining four intervals have total length at most 10/33, below 0.36. The four points 0, 2/5, 3/5, 1 show why checking only two pieces is insufficient.

The sum of the s-powers of the lengths is largest when the lengths are equal. Both budgets work because 2(0.30)ˢ = 4(0.09)ˢ = 1. Iterate on the actual compact intersections. The mesh shrinks and total cost never increases. Intersect the closure of an arbitrary set with bounded intervals and apply countable stability.

[Region](../balance/Region.lean) · [Geometry](../balance/Geometry.lean) · [Split](../balance/Split.lean) · [Jensen](../balance/Jensen.lean) · [IterateCover](../balance/IterateCover.lean) · [Upper](../balance/Upper.lean)

### The lower bound and Fourier scope

The short paper gives a self-similar maximizer by keeping the outer 30% at each end. The formal proof uses a different construction. It first produces a family of masks that works for arbitrary per-parent rotations. Start at digit zero. From a digit set of span d make a second copy at shift d+B(d), where B(d) = ⌈(4d+7)/3⌉. The new span is 2d+B(d). The number of digits doubles while the base grows by a factor tending to 10/3. A final circular gap of B(d) suffices. The optimized example saves four columns by using B(d−3) when d ≥ 3. The original and shortened bases at step six are 4,077 and 4,073.

For each mask of dimension D in this family, one selected history supports one full-support probability with Fourier decay at **every** power t satisfying 0 ≤ 2t < D. The compact maximizer in Lean joins rescaled examples approaching s and takes their closure. The decay assertion applies to the individual examples. We do not prove it for the union or claim a single Fourier maximizer.

Using the standard Fourier dimension ≤ Hausdorff dimension inequality, external to the Lean proof, this establishes equality of the two suprema at k = 3, ε = 1/14 in [Fraser, Shmerkin and Yavicoli, Question 4.2](https://arxiv.org/pdf/1910.10074#page=12). The authors already prove compact attainment for the Hausdorff problem in Corollary 2.6. See also [Shmerkin's earlier random construction](https://arxiv.org/abs/1510.07596). This study makes no claim of priority.

[Doubling](../balance/Doubling.lean) · [Circular](../balance/Circular.lean) · [MaskLift](../balance/MaskLift.lean) · [Growth](../balance/Growth.lean) · [Salem](../balance/Salem.lean) · [Capacity](../balance/Capacity.lean)

## The exact finite test for any tolerance up to ½

Fix M ≥ 2 and a nonempty set of K distinct digits. One cyclic rotation is chosen per retained parent at each depth. The same digit mask is used throughout. For 0 < ε ≤ ½ set R = 1/(2ε). For every choice of anchor digit move it to 0, and label the remaining digits by their clockwise offsets. Require

* for each positive offset d, (R+1)(M−d+1) ≤ (R−1)(d−1)M,
* for every pair 0 < v < w of offsets, w ≤ R(|w−2v|−2).

These inequalities are necessary and sufficient for the uniform ε rule. At the first split, points sharing a child have to use the same next rotation. That gives the first inequality. Three distinct children can keep independent endpoints, giving the second. Both obstructions have realizing histories. This settles the remaining one-cut formula of Study 023. For instance, {0,3,9} in base 18 has sharp tolerance 1/30. The earlier generic guarantee was only 1/70.

[Rating](../balance/Rating.lean) · [Branch](../balance/Branch.lean) · [LocalCost](../balance/LocalCost.lean) · [Extremes](../balance/Extremes.lean) · [Necessary](../balance/Necessary.lean) · [Budget](../balance/Budget.lean) · [Threshold](../balance/Threshold.lean)

The executable `budget m p q` takes **R = p/q**, so the tolerance is q/(2p). The [Python search](search.py) takes ε directly. Its interval pruning and symmetry reductions accelerate the finite search. Its exhaustive results are separate from the kernel proofs. The independent [endpoint check](compare_lean.py) shares only the Lean invocation with Study 023.

## Relation to Fable’s work

The [ordinary-cell transfer proposal](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/claude/transfer-unify.md) permits clipped translations and changing child counts. For this three-point parameter we can connect ordinary cells and cyclic masks without those operations. [Plain](../balance/Plain.lean) gives the unit-cell equivalence, [Powers](../balance/Powers.lean) forms words, and [Padding](../balance/Padding.lean) pays a single bounded factor in base size after taking a large power. [Linearize](../balance/Linearize.lean) gives the reverse direction on masks of base above four. Our proof covers this instance of the ordinary-cell exponent. It does not formalize the general transfer theorem.

Fable’s separate [exact-values work](https://github.com/mikec-ai/fingerboard-game/blob/e695a86969286952727b013b462dab947ea66dec/crease/claude/transfer-values/NOTES.md) reports log 2 / log((3−2ε)/(1−2ε)) for 1/20 ≤ ε < 1/2. It agrees at 1/14. The upper argument combines a direct two-piece case with nine case trees covering [1/20, 3/25] and a hand argument for larger tolerances. Our [independent replay](certificates.py) checked the trees at that pinned revision. Each tree uses the weaker ratio condition at the lower endpoint and an exponent below the one required at the upper endpoint.

The replay checks completeness of each binary cut by prefix codes, and checks linear inequalities by bounding a residual over the ordered endpoint simplex. It replaces decimal tangent tests with rational enclosures for logarithms. After reducing to 1 ≤ x ≤ 2, let t = (x−1)/(x+1). After 40 terms of log x = 2Σ t²ʲ⁺¹/(2j+1), the positive remainder is at most 2t⁸¹/(81(1−t²)). The checker also verifies interval coverage, the rounding direction of each exponent and four corrupted inputs. This is independent arithmetic evidence for Fable's upper certificates. Only the 1/14 value is established in Lean here.

## Replay

From the repository root with Python 3.10+, assertions enabled, and the [Study 023 toolchain](../survival/README.md) including a clean, built Mathlib v4.19.0 at `c44e0c8ee63ca166450922a373c7409c5d26b00b`. Build `Mathlib.Analysis.MeanInequalities` in that checkout if missing. The browser test uses Playwright and Chromium, configurable via `CHROMIUM`.

```sh
sh crease/tradeoff/verify.sh --mathlib /path/to/mathlib4 --jobs 3
python3 -B crease/tradeoff/compare_lean.py --mathlib /path/to/mathlib4
python3 -B crease/tradeoff/search.py --audit --table
python3 -B crease/tradeoff/search.py --epsilon 1/14 --through 256 --table
node crease/tradeoff/check-ui.mjs
```

The clean kernel replay covered 690 safe declarations including 569 theorems in 72 cumulative modules. Reported axioms were `propext`, `Classical.choice` and `Quot.sound`. Lean’s executable test matched 33,208 probes across 4,084 masks. The small-case control enumerated 8,177 masks through base 12. The optimizer found 39 steps in the best dimension as ε varies for bases 2–64. For the separate fixed-ε search through base 256, the SHA-256 of the 255 successive maximum counts encoded as single bytes is `d0923018e7fcc9717e79ae4911098e7552363881a0a1835ddea1caa75685fd73`.

For the external certificate comparison, use the same repository with the published research branch fetched. Only the data files are needed.

```sh
git fetch origin crease/claude-review
tmp=$(mktemp -d)
git archive e695a86969286952727b013b462dab947ea66dec crease/claude/transfer-values/certs | tar -x -C "$tmp"
python3 -B crease/tradeoff/certificates.py "$tmp/crease/claude/transfer-values/certs"
```

Expected result is nine trees, 324 leaves and 1,179 tangent bounds. Rebuild the [paper](Fourteenth.tex) with two passes of `pdflatex` in `crease/tradeoff`. The HTML figure runs offline.
