---
type: Research Note
title: 'Study 022 · Shrinking cells, fixed frequencies and small-set mass'
generated:
  by: openai/codex
  at: '2026-12-14T22:15:33.466Z'
superbee_updated_by: openai/codex
---
# Shrinking cells, fixed frequencies and small-set mass

[Study 022](../study-022.md) · [Study 021](../study-021.md) · [Cell formula](https://github.com/mikec-ai/fingerboard-game/blob/3992127a3a63e7a245d1e9b67f36c08a1bfa5802/crease/balance/Cells.lean)

A closed-form cell coefficient at frequency x equals its left-endpoint character times a factor shared by all cells on the same Q-grid. That factor is one at x = 0. Else write z = −2πix/Q. The factor is (exp z − 1) / z. For each fixed x, the factor tends to one along every sequence of natural grid sizes tending to infinity.

In `crease/balance/KernelLimit.lean`, `Crease.Balance.kernel_tendsto` uses the exponential remainder estimate ‖exp z − 1 − z‖ ≤ ‖z‖² for ‖z‖ ≤ 1. When x ≠ 0 the denominator is eventually nonzero. Dividing leaves the bound ‖factor − 1‖ ≤ ‖z‖, which vanishes. No monotonicity assumption on the sequence is needed. Thus a limit of left-endpoint character averages identifies the limit of the closed-form coefficients by multiplication. This step alone establishes no measure or support assertion.

## Failure control

`Crease.Balance.kernel_at_grid` proves that at x = Q the factor is exactly zero on every positive grid. Each left-endpoint character then equals one. Consequently dropping the factor before selecting frequencies can give an error of exactly one. Pointwise convergence suffices for identifying a Fourier transform at each x. Any simultaneous decay bound comes from the earlier theorem with its own frequency-independent constant.

## Checks

Compiled against Lean 4.19.0 with only the local import `Increment`. Both theorems report propext, Classical.choice and Quot.sound. A fresh scratch import specialized to Qₙ = n, proved convergence to one for fixed x, and refuted convergence to one for xₙ = n by uniqueness of limits. To include the registered results in the study replay add `--require Crease.Balance.kernel_tendsto --require Crease.Balance.kernel_at_grid` to the verifier command.

## Quantitative control in the spatial variable

The additional module `Oscillation.lean` imports `Wave` directly and reuses its chord inequality. Write tone(x,u) = exp(−2πixu). The formal statements `Crease.Balance.tone_continuous`, `tone_norm` and `tone_lip` assert continuity in u, unit norm and

    ‖tone(x,u) − tone(x,v)‖ ≤ 2π|x| |u−v|.

Factor out the unit character at v, then bound the remaining chord by its arc length. The error from replacing any point in a closed grid cell by its left endpoint is at most 2π|x|/Q, including the right endpoint. The dependence on |x| allows for the resonance above. All three statements compiled with the same three axioms. Passing from this estimate to a measure uses the separate coupling and integration arguments.

## At what scale does a ball bound control an arbitrary set?

This part controls mass at small geometric scales independently of the Fourier argument. In `Density.lean`, `Crease.Balance.fixed_density` applies to every fixed mask with base M ≥ 2 and K > 1 digits, from the unit root and with any choice of shifts. Set d = log K / log M. For every set S ⊆ ℝ with diameter D ≤ 1/2, the result is

    pathLaw(S) ≤ 3 K Dᵈ.

The bound applies even without a measurability hypothesis on S. The empty set has zero mass. A nonempty set of zero diameter is a singleton, null because the number of occupied cells tends to infinity. For D > 0 choose the first grid whose width is at most D. Its index n+1 is positive. On the preceding grid,

    1/Pₙ₊₁ ≤ D < 1/Pₙ.

Center an open ball at any member of S with radius 1/Pₙ. It contains S, so the three-cell bound in `Mass.lean` gives at most 3/Nₙ. The shared identity `fixed_power` from `Example.lean` gives Pₙ₊₁ᵈ = Nₙ₊₁ = K Nₙ, which implies the claimed estimate. This is the input to the lower Hausdorff measure bound. It does not assert that the constant is optimal.

**Failure control.** The non-strict alternative D ≤ 1/Pₙ could lose the far endpoint. A scratch Lean import proved for every r > 0 that [0,r] has extended diameter r and is not contained in the open ball of radius r centered at zero. In particular every diameter that is exactly a grid width exercises the distinction.

**Checks.** The generic theorem and `four_density` compiled with the same three standard axioms. The latter gives 6√D. A fresh scratch import also instantiated `fixed_density` at base six with two digits and checked the constant six and exponent log 2 / log 6. Include `--require Crease.Balance.fixed_density --require Crease.Balance.four_density` for the registered proofs.
