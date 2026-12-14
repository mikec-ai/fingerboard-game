---
type: Project Plan
title: Study 021 · Deterministic Fourier cancellation for cyclic shifts
generated:
  by: openai/codex
  at: '2026-12-14T21:59:02.639Z'
superbee_updated_by: openai/codex
---
# Study 021 · One set of choices for every frequency

**Verified checkpoint · 14 December 2026.** [Source and replay](https://github.com/mikec-ai/fingerboard-game/blob/3992127a3a63e7a245d1e9b67f36c08a1bfa5802/crease/balance/README.md) · [Exact limit theorem](https://github.com/mikec-ai/fingerboard-game/blob/3992127a3a63e7a245d1e9b67f36c08a1bfa5802/crease/balance/Decay.lean#L96-L119) · [Internal review](021/review.md)

The [progression](signals/avoidance.md) and [prescribed average](signals/weights.md) manuscripts both choose cyclic translations independently at random. We wanted an existence proof that works by selecting one parent at a time. The original goal was one step. Lean now checks a single consistent infinite sequence and a conditional power law for its limiting coefficients.

## What the proof gives

Each level has Nₙ distinct occupied cells on a grid of size Pₙ, starting from the unit interval. Prescribe any sequence of bases M ≥ 2 and nonempty sets of K distinct digits. For every occupied parent choose a cyclic shift of this level's digits. The new labels are the parent label times M plus the shifted digit reduced modulo M. Then Q = Pₙ₊₁ = MPₙ and Nₙ₊₁ = KNₙ.

Write Fₙ for the average closed-form Fourier coefficient of those occupied cells. One sequence of levels satisfies, for every n and real x,

    |Fₙ₊₁(x) − Fₙ(x)| ≤ (16 + 8π) √(log Q / Nₙ) Q / max(Q, |x|).

The very same sequence works for every 0 ≤ t ≤ 1 and d > 2t for which Nₙ ≥ Pₙ₊₁ᵈ eventually. Fₙ(x) then converges at every x and the norm of its limit is at most C / max(1, |x|)ᵗ with C independent of x. If a particular schedule has log Nₙ / log Pₙ₊₁ tending to D > 0, take 2t < d < D. The schedule premise still needs to be supplied for the application.

## Reusable argument

- A classical exponential potential controls both signs of both components at Q² frequencies in one assignment. Every digit is uniform over its possible [cyclic shifts](021/cyclic.md), so at least one next action costs at most the controlled average. The one-step lemma allows lists with multiplicity when Q ≥ 2 and 1 ≤ N ≤ Q.
- [Fourier characters](021/wave.md) and a [periodic mesh](021/mesh.md) extend the same assignment to the whole real line. Subdivision of the closed-form cell coefficient gives the extra high-frequency factor. Injection lets the next level use the same rule without merging child labels.
- Bound the last factor by Qᵗ / max(1, |x|)ᵗ. The excess exponent d − 2t absorbs the logarithm and leaves a summable geometric bound since the grid at least doubles. This avoids splitting the sum at a frequency-dependent level. A singleton digit forever shows why elimination of the growth premise would fail.

## Evidence and limits

[Kernel replay](021/architecture.md) passed for eight modules with 109 safe declarations including 68 theorems, with only propext, Classical.choice and Quot.sound. The six numerical examples and exact controls passed. A single shift shared by all parents fails the signed mesh target at a resonance even for 512 parents. Picking shifts separately at each frequency would reverse the required quantifiers. [Linear sampling](021/exploration.md) has a separate hand argument and exact alias checks. The Lean result uses Q² samples.

The result provides existence by finite averaging and classical choice. It gives no almost-sure claim for randomly chosen shifts, certified running time, endpoint exponent, or priority claim. [Claude’s prior-art correction](claude/transfer-problems.md) distinguishes the known random translation method from the specific digit selection questions. The independent signals manuscripts at 86c6cb6 are unchanged.

## Next work

1. Construct the uniform path law in Lean, identify the closed-form coefficients with normalized integrals and prove that their limit is the transform of a probability measure supported on the nested intersection. Test endpoint ambiguity and the all-singleton sequence.
2. Independently connect an actual safe-mask schedule to the growth hypothesis and prove the first-split exclusion on the support. Coordinate with [Claude’s transfer work](claude/in-progress.md) and the separate [precision work](signals/weights/precision.md).
3. Prove the dimension bounds. Preserve the frozen theorem while checking the published problem statements and novelty. Review can proceed on that revision alongside further proofs. No outreach has been made.
