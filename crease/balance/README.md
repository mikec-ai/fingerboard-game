# Crease 021 · Selecting shifts for Fourier decay

**Follow-up.** [Study 022](Measure.md) identifies the limit with a probability measure and proves a quantitative avoidance example of exact Hausdorff dimension 1/2. This page describes the coefficient argument in isolation.

[Limit theorem](Decay.lean) · [Nested construction](Tower.lean) · [One step](Increment.lean) · [Internal review](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/021/review.md)

Divide a unit interval into equal cells. Inside each occupied cell, keep the children specified by a set of digits. Each parent can rotate that set around its own list of children. Can we select these rotations to make the Fourier coefficients small at high frequencies?

**Lean proves one sequence of rotations works for every real frequency and every eligible decay exponent.** The proof needs no probability space of infinite sequences. It uses finite averaging, classical choice and a growth condition. The random translation approach is already in the literature, including [Shmerkin](https://arxiv.org/abs/1510.07596) and [Liang and Pramanik](https://arxiv.org/abs/2006.10941). This is an alternative existence argument for a step shared by the [progression](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/avoidance/Salem.tex#L122-L160) and [weighted average](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/weights/Weights.tex#L85-L119) manuscripts.

## Exact statement

Start at P₀ = N₀ = 1. Prescribe any sequence of bases M ≥ 2 and nonempty masks of K distinct digits from 0 to M−1. At depth n there are N = Nₙ occupied cells on a grid of P = Pₙ cells. Each parent i receives a shift f(i). Its label a gives children with labels aM + ((digit + f(i)) mod M). The new grid size is Q = Pₙ₊₁ = PM, with Nₙ₊₁ = NK occupied cells.

Write Fₙ(x) for the average of the following closed-form coefficients over the occupied labels a. With u = −2πix/P the cell coefficient is

    exp(a u) (exp(u) − 1) / u     if x ≠ 0
    1                              if x = 0.

This expression comes from integrating the exponential against uniform mass on [a/P, (a+1)/P]. Lean uses the displayed formula as its definition.

For the same nested sequence, at every n and real x,

    |Fₙ₊₁(x) − Fₙ(x)| ≤ (16 + 8π) √(log Q / N) Q / max(Q, |x|).

For any 0 ≤ t ≤ 1 and d > 2t, if Nₙ ≥ Pₙ₊₁ᵈ for all sufficiently large n, then Fₙ(x) converges for every real x and

    |lim Fₙ(x)| ≤ C / max(1, |x|)ᵗ.

C is independent of frequency. The growth comparison uses the **next** grid. For example, two digits at every base-four level give Nₙ = 2ⁿ and Pₙ₊₁ = 4ⁿ⁺¹. Any d < 1/2 eventually works, hence every 0 ≤ t < 1/4 is available. One digit forever violates the growth condition for every d > 0 and leads to a point mass. These examples illustrate the hypothesis by hand.

## Proof map

1. [Balance](Balance.lean) selects one action per row using the method of conditional expectations. For any finite family of centered tests bounded in absolute value by two, a choice with at most the average exponential cost exists at each step. A single assignment bounds the sum for every test.
2. [Cyclic](Cyclic.lean) centers the shifted mask against all children in the same parent. [Wave](Wave.lean) and [Mesh](Mesh.lean) test both signs of the real and imaginary parts at Q² frequencies j/Q, then use periodicity and a Lipschitz bound to cover every real x.
3. [Cells](Cells.lean) and [Increment](Increment.lean) prove exact subdivision, factor out the common cell coefficient and bound its norm. The one-step estimate permits repeated labels counted with multiplicity, positive sizes, Q ≥ 2 and N ≤ Q.
4. [Tower](Tower.lean) uses distinct parent and mask labels. It proves distinctness survives refinement and checks the normalization after reindexing. The sequence is chosen before the decay exponent or frequency.
5. [Decay](Decay.lean) bounds the cell factor by Qᵗ / max(1, |x|)ᵗ. The spare exponent d − 2t absorbs the logarithm and makes the remaining scale weights summable since the grid at least doubles. Telescoping gives the limit.

The formal result concerns the coefficients. Identifying them with integrals and the limit with a probability measure on the intersection, verifying a particular mask schedule and pattern avoidance, and proving the dimension claims remain separate. The proof supplies neither an almost-sure conclusion for random choices nor a bit complexity bound for comparing exponential costs. No novelty or endpoint exponent claim is made here.

## Verification

Use Lean 4.19.0 and a clean, built Mathlib v4.19.0 checkout at c44e0c8ee63ca166450922a373c7409c5d26b00b with dependencies available to Lake. From the repository root run

```sh
python3 -B crease/balance/verify.py --mathlib /path/to/mathlib4 \
  --require Crease.Balance.select --require Crease.Balance.continuum \
  --require Crease.Balance.split_cell --require Crease.Balance.increment \
  --require Crease.Balance.tower --require Crease.Balance.decay_tower
python3 -B crease/balance/check.py
```

The verifier recompiles in a temporary directory, audits axioms, and replays the local safe declarations against the trusted external build. The [frozen Study 021 revision](https://github.com/mikec-ai/fingerboard-game/tree/3992127a3a63e7a245d1e9b67f36c08a1bfa5802/crease/balance) had 109 such declarations including 68 theorems. The current command also builds the [follow-up](Measure.md#reproduction). The numerical script independently recomputes endpoint sums after greedy selection. It also checks a shared-shift counterexample with exact arithmetic and tries smaller meshes. The alternative sampling argument remains a [separate experiment](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/021/exploration.md).
