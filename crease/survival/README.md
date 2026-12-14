# Study 023 · Which progressions survive?

[Interactive comparison, download and open locally](Comparison.html) · [Lean decision](../balance/Decision.lean) · [Combined theorem](../balance/Survival.lean) · [Independent review](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/023/review.md)

Start with [0,1]. Divide each retained interval into M equal closed cells. Keep the cells whose labels belong to a cyclic shift of a fixed set of K distinct digits in {0,…,M−1}. Each parent gets one shift, chosen independently at every depth. Take the intersection over all depths.

**Can any choice of shifts leave three distinct, equally spaced points?** At most K³ integer tests decide this for every M ≥ 2 and K ≥ 1. A failure gives three infinite addresses with constant tails. A pass guarantees a quantitative gap for every allowed history.

## Try two examples

* **Base 4, digits {0,2}.** In the first row you can point to 0, 1/4 and 1/2. To survive, the first two points would need one parent to retain both its leftmost and rightmost children. Neither rotation of {0,2} can do that. The apparent progression disappears.
* **Base 12, digits {0,2,6}.** Choose 0, 1/4 and 1/2 again. Their root labels are 0, 2 and 6. Keep the left, right and left endpoints respectively by repeating child labels 0, 11 and 0. Each address now owns a different parent, so these choices are compatible forever.

Changing the rules can reverse the answer. One shared shift per depth would prevent the base-12 example. All labels have the same parity and there is no nonconstant label progression in any rotation. At the first split the absolute integer error is at least two, while the common next row spans less than one cell and cannot cancel it. Allowing a changing mask also breaks necessity. Starting with both binary digits and keeping just one child per parent thereafter leaves at most two points.

## The finite rule

For each ordered triple of digits a, j, k, including repeats, put v = (j−a) mod M and w = (k−a) mod M. If |w−2v| ≤ 2, require either

* v = w = 0, or
* |w−2v| = 2 and either v = 0 or v = w.

Every test must pass. The original **one-cut** test allows only the first case. At the first split, the offsets within three unit cells can correct at most two units of integer error. When correction requires both ends of the same cell, the next refinement decides whether that can happen. Repeated indices in the finite rule detect circular neighbors at distance one.

| Step | Lean evidence |
| --- | --- |
| Reduce all rotations to anchored triples | [Gaps](../balance/Gaps.lean) proves `gapSafe_iff` for the [Study 022 criterion](../balance/Avoid.lean). |
| Turn a failure into compatible endpoints | [Barrier](../balance/Barrier.lean), [Adjacent](../balance/Adjacent.lean) and [Obstruction](../balance/Obstruction.lean). Rotate a neighboring pair to 0,1 and then to M−1,0. Otherwise three distinct cells can independently correct the integer error with endpoints. |
| Keep the witnesses forever | [Persistent](../balance/Persistent.lean) extends the choices below each parent. [Decision](../balance/Decision.lean) proves `decide_universal` and `decide_failure`. |
| Characterize the improvement | [FirstCut](../balance/FirstCut.lean) proves that among accepted masks, rejection at one cut is equivalent to a circular pair at distance two. This includes {0,3} in base 5. |

## How close can a progression get?

For targets b, b+r, b+2r with r positive, at least one target has distance **at least εr** from the limit set. [UniversalGap](../balance/UniversalGap.lean) proves that existence of such a uniform ε > 0 is equivalent to passing. Every pass permits ε = 1/(4M−2). The bound follows from |z−x| ≤ (2M−1)|x+z−2y| at the points being fitted, together with the signed target errors. See [Avoid](../balance/Avoid.lean) and [Tolerance](../balance/Tolerance.lean).

**Whenever the second cut is needed, this is the largest ε valid across all histories.** [SharpCells](../balance/SharpCells.lean) and [Sharp](../balance/Sharp.lean) construct one history containing 1/M², 1/M and 2/M. Take b = 3/(4M²) and r = (2M−1)/(2M²). Each of the three errors is 1/(4M²), exactly r/(4M−2). The history chosen for Fourier decay may have a stronger gap.

| Base | Digits | Hausdorff dimension | Sharp ε over all histories |
| --- | --- | --- | --- |
| 4 | 0, 2 | 1/2 | 1/14 |
| 57 | 0, 2, 7, 9, 26, 28, 38, 40 | log 8 / log 57 ≈ 0.514325 | 1/226 |

[Gain](../balance/Gain.lean) verifies the second example and [Survival](../balance/Survival.lean) verifies its threshold. The dimension gain costs spacing. Searching bases 2 through 64, the maximum number of retained digits increased in **19 of 63** bases. In base 57 it rose from six to eight with only one optimal mask up to rotation. Base 54 already exceeds dimension 1/2 with a one-cut mask. Base 57 is the first to do so with a mask requiring the second cut. These finite maxima come from exhaustive computation.

## Beyond the search

[`beyond_one_cut`](../balance/Survival.lean) supplies, for every real s < 1, a fixed mask requiring the second cut, a compact set E ⊆ [0,1] and a full-support probability μ on E. Lean proves

* D = dimH E = log K / log M > s and 1/(3K) ≤ Hᴰ(E) ≤ 1,
* the target gap above, including optimality over the allowed histories of that mask, and
* for the **same** μ, |μ̂(ξ)| ≤ Cₜ / max(1,|ξ|)ᵗ for every 0 ≤ t < D/2.

[Seed](../balance/Seed.lean) embeds a largest three-term progression-free subset of {0,…,N−1} in the group modulo 2N. [Cluster](../balance/Cluster.lean) replaces each symbol a by 7a and 7a+2 modulo 14N. The offsets can change the midpoint error by at most four. A near triple therefore forces the symbol contribution to be a multiple of seven within six of zero. All three symbols must coincide. The two digits in each cluster give the required distance-two pair.

[Approach](../balance/Approach.lean) and [Asymptotic](../balance/Asymptotic.lean) use [Mathlib’s Behrend bound](https://github.com/leanprover-community/mathlib4/blob/v4.19.0/Mathlib/Combinatorics/Additive/AP/Three/Behrend.lean) of N exp(−4√log N) on seed size. The resulting dimensions approach one. The bases change and the guaranteed tolerance shrinks. The existence argument uses classical choice for the [measure and Fourier bounds](../balance/Measure.md).

The standard comparison of Fourier and Hausdorff dimension used to call E a Salem set is external to this Lean proof. See [Shmerkin’s earlier construction](https://arxiv.org/abs/1510.07596) and [work on approximate progressions](https://arxiv.org/abs/1910.10074). Literature priority and the best dimension among all sets at a prescribed tolerance remain separate questions.

## Extra estimate for masks that pass in one cut

**Follow-up.** [Study 024](../tradeoff/README.md) now proves the full pair and triple criterion in [Lean](../balance/Threshold.lean). The cumulative build also imports Mathlib.Analysis.MeanInequalities.

[decide.py](decide.py) reports `lean_lower_bound` and, for K ≥ 2, a rational `witness_ratio` giving an upper bound on ε. For one-cut masks, the original **hand argument** for equality with the optimal ε follows.

Maximize R = |z−x| / |x+z−2y| over nonconstant triples. If y is outside the interval with endpoints x,z the ratio is at most one. Otherwise take x ≤ y ≤ z and work in units of the first split. Write g for the minimum cyclic gap and h = (M−g+1)/M.

1. When two points share a cell, their span is at most h by the next split. The other separation is at least g−1. The ratio is bounded by (g−1+h)/(g−1−h), attained at ((g−1)/M, 1, g) in these units.
2. For three distinct cells with labels 0 < v < w after anchoring at zero, the denominator has fixed sign before taking absolute values. Varying one coordinate gives a linear fractional function, maximized at an endpoint. For w−2v positive, take offsets (0,1,0), and for negative take (1,0,1). The maximum is w/(|w−2v|−2). All three endpoints can persist independently.

Take the largest of these values. For errors e₀,e₁,e₂ about a progression with gap r, the inequality z−x ≤ R |x+z−2y| gives 2r ≤ 4R max |eᵢ| by expanding both choices of sign and using R ≥ 1. Equality in the fit follows with r = (z−x)/2 and b = x−(x+z−2y)/4 at the extremizer. Thus ε = 1/(2R). A singleton has ε = 1 directly.

## Reproduce

Use Python 3.10+ from the repository root with assertions enabled. The optional browser check uses the repository’s Playwright and Chromium (override `CHROMIUM`).

```sh
python3 -B crease/survival/decide.py 12 0 2 6
python3 -B crease/survival/decide.py 57 0 2 7 9 26 28 38 40
python3 -B crease/survival/check.py
python3 -B crease/survival/search.py --audit --table
python3 -B crease/survival/build.py /tmp/Crease-023.html
cmp /tmp/Crease-023.html crease/survival/Comparison.html
node crease/survival/check-ui.mjs /tmp/Crease-023.html
```

The [independent address graph](oracle.py) agreed on all 32,751 nonempty masks through base 14. Exact replay covered 32,295 failures. Of 456 passes, 97 needed the second cut. The spacing check also compared 333 masks to independently enumerated cell vertices. The [search](search.py) compares three cardinality objectives against a second enumeration using literal shifts. Across 63 bases, all 189 optima agreed. Of 372,434 accepted masks anchored at zero, 172,405 passed in one cut.

Use Lean 4.19.0 with a built Mathlib checkout at `c44e0c8ee63ca166450922a373c7409c5d26b00b`. In that checkout, build the [Study 022 prerequisites](../balance/Measure.md) and run `lake build Mathlib.Combinatorics.Additive.AP.Three.Behrend`. From this repository run

```sh
python3 -B crease/balance/verify.py --mathlib /path/to/mathlib4 --jobs 2 \
  --require Crease.Balance.decay_tower --require Crease.Balance.measure_tower \
  --require Crease.Balance.coeff_limit --require Crease.Balance.full_support \
  --require Crease.Balance.fixed_density --require Crease.Balance.fixed_cover \
  --require Crease.Balance.delayed_avoids --require Crease.Balance.four_avoids \
  --require Crease.Balance.four_margin --require Crease.Balance.fixed_salem \
  --require Crease.Balance.half_salem --require Crease.Balance.referee \
  --require Crease.Balance.decide_universal --require Crease.Balance.decide_failure \
  --require Crease.Balance.decide_gap --require Crease.Balance.gapSafe_iff \
  --require Crease.Balance.delayed_only_iff --require Crease.Balance.fixed_margin \
  --require Crease.Balance.sharp_uniform --require Crease.Balance.delayed_threshold \
  --require Crease.Balance.gain_salem --require Crease.Balance.gain_threshold \
  --require Crease.Balance.cluster_safe --require Crease.Balance.large_seed \
  --require Crease.Balance.roth_seed --require Crease.Balance.beyond_one_cut
python3 -B crease/survival/compare_lean.py --mathlib /path/to/mathlib4
```

The clean kernel replay covered 45 modules with 416 safe declarations including 319 theorems across the cumulative development. Reported axioms were `propext`, `Classical.choice` and `Quot.sound`. The [runtime comparison](compare_lean.py) separately matched Lean to an independent endpoint test on all 65,518 nonempty masks through base 15 and on the base-57 example.
