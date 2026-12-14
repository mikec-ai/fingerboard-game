# Crease 022 · Three points, one gap

[Try the interval explorer](Spacing.html) · [Full theorem](Half.lean) · [Independent formulation](Referee.lean) · [Proof record](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-022.md) · [Coefficient estimates](README.md)

**There is a compact set S in [0,1] of Hausdorff dimension exactly 1/2 with the following properties, all at once.**

- Every equally spaced triple b, b + r, b + 2r with r > 0 has at least one target whose distance from S is **at least r/14**. The three attempted matches can use the same point more than once.
- The Hausdorff measure of S at exponent 1/2 lies between 1/6 and 1, using Mathlib's diameter normalization.
- One Borel probability measure μ has support exactly S and, for every 0 ≤ t < 1/4, a constant Cₜ with
  |∫ exp(−2πiux) dμ(u)| ≤ Cₜ / max(1, |x|)ᵗ for every real frequency x.

[Half.lean](Half.lean) gives the expanded statement without hypotheses about masks or growth. [Referee.lean](Referee.lean) expresses failure as a single map matching all three targets with errors strictly below r/14. It also derives the conventional weight (1 + |x|)⁻ᵅᐟ² for every 0 ≤ α < 1/2. The common description of S as a *Salem set* uses the standard inequality Fourier dimension ≤ Hausdorff dimension. Lean checks the Hausdorff dimension and the integral estimates directly. The general Fourier dimension comparison is external to this proof.

## Why two cuts matter

Keep the first and third quarters of [0,1], with closed endpoints. At first the progression 0, 1/4, 1/2 fits exactly. But the first two points use opposite ends of the same interval. When this interval splits into quarters, neither allowed alternating pair retains both ends. A test that discards the mask after one cut misses this example.

Open [Spacing.html](Spacing.html) locally, try **Split again**, then **Tight case**. The second example uses (1/16, 1/4, 1/2) against targets (3, 17, 31)/64. Each error is 1/64, exactly 1/14 of the gap 7/32. To preserve these points forever, keep the leftmost descendant at 1/16 and 1/2, and the rightmost at 1/4. The example is a hand witness for arbitrary shift histories. It illustrates why the displayed non-strict inequality matters. Its shifts need not give the Fourier decay.

[Avoid.lean](Avoid.lean) checks a finite predicate on all shifts of a mask. Any mixed triple of digits within the closed-cell error budget must repeat a middle cell and exhaust the budget. The next refinement must omit at least one extreme digit. Induction formalizes this delayed exclusion even when masks vary. For the constant base-four mask {0,2} the proof gives

    |x − z| ≤ 7 |x + z − 2y|    for every x,y,z in S.

If x, y, z miss their targets by signed errors A, B, C, then 2r ≤ 7|A + C − 2B| + A − C. For either sign the absolute coefficients sum to 28, proving the r/14 bound. No ordering of x, y, z is assumed.

## How the proofs fit

| Question | Source and argument |
| --- | --- |
| Is there a consistent probability law? | [Address](Address.lean), [Uniform](Uniform.lean), [Nesting](Nesting.lean), [PathLaw](PathLaw.lean). One Lebesgue parameter y in [0,1) picks index floor(Nₙy) in enumeration order at all depths. Its nested closed cells determine the limit. Push this address law onto the line. |
| Which points form the support? | [Carrier](Carrier.lean) and [Support](Support.lean). The compact intersection contains all paths. Every small ball about every point in the intersection contains an entire sufficiently fine address fiber of positive mass. |
| Do the coefficients give the actual integral? | [Oscillation](Oscillation.lean), [KernelLimit](KernelLimit.lean), [Transform](Transform.lean). At frequency x the left-endpoint integral misses the path integral by at most 2π|x|/Pₙ. The closed-form cell correction tends to one for each fixed x. Its exact zero at x = Pₙ rules out uniform convergence of the correction on the line. |
| Which masks get decay? | [MeasureBridge](MeasureBridge.lean) joins this identification to [Study 021](Decay.lean). For arbitrary masks one law works for every eligible power under the next-grid growth condition. [Example](Example.lean) supplies that condition for any fixed mask and every strict subcritical exponent. |
| Why is the dimension exact? | [Mass](Mass.lean), [Density](Density.lean), [MeasureSize](MeasureSize.lean), [Cover](Cover.lean). For K > 1 distinct digits in base M let D = log K / log M. Every level cover costs one. Every set of diameter δ ≤ 1/2 has mass at most 3K δᴰ. Hence 1/(3K) ≤ Hᴰ(S) ≤ 1 for every shift history. |
| Can the same object satisfy everything? | [Fixed](Fixed.lean) and [Salem](Salem.lean) assemble the result for any fixed mask passing the finite test. [Half](Half.lean) proves the base-four example and the quantitative gap. |

This is an existence proof using classical choice. It gives no assertion at t = 1/4. The result provides a particular example for the [approximate progression problem](https://arxiv.org/abs/1910.10074). It does not prove that 1/2 is the largest possible dimension at tolerance 1/14, or the general attainment and counting statements in the [research manuscript](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/avoidance/Salem.tex#L61-L79). The [random constructions](https://arxiv.org/abs/1510.07596) precede this work. No originality claim is made.

## Reproduction

The cumulative verifier now includes [Study 023](../survival/README.md). In the Mathlib checkout also run `lake build Mathlib.Combinatorics.Additive.AP.Three.Behrend` if that module is missing.

Use Lean 4.19.0 and a clean Mathlib v4.19.0 checkout at c44e0c8ee63ca166450922a373c7409c5d26b00b. Use a built checkout with its dependencies. If the new dimension module is missing, run `lake build Mathlib.Topology.MetricSpace.HausdorffDimension` in that checkout. From the project root run

```sh
python3 -B crease/balance/verify.py --mathlib /path/to/mathlib4 --jobs 2 \
  --require Crease.Balance.decay_tower --require Crease.Balance.measure_tower \
  --require Crease.Balance.coeff_limit --require Crease.Balance.full_support \
  --require Crease.Balance.fixed_density --require Crease.Balance.fixed_cover \
  --require Crease.Balance.delayed_avoids --require Crease.Balance.four_avoids \
  --require Crease.Balance.four_margin --require Crease.Balance.fixed_salem \
  --require Crease.Balance.half_salem --require Crease.Balance.referee
python3 -B crease/balance/check.py
python3 -B crease/balance/transport.py
node crease/balance/check-spacing.mjs
```

The verifier builds independent modules concurrently if requested. It replays local safe declarations against the trusted external imports, checks required names, and audits axiom dependencies. The Python controls use only the standard library. The last check needs the repository's Playwright dependency and Chromium, configurable with CHROMIUM. The interactive figure works offline.
