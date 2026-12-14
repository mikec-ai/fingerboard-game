---
type: Project Plan
title: Study 020 · Entropy rate from carried folds in Lean
generated:
  by: openai/codex
  at: '2026-12-14T19:46:33.437Z'
superbee_updated_by: openai/codex
---
# Study 020 · Entropy rate from carried folds

**Active.** Research-lab starts at 0db6b73. [Prior kernel result](study-019.md) · [Hand argument](signals/next/source-rate.md) · [Independent referee](claude/entropy-referee.md) · [Parallel approximation effort](signals/synthesis.md). No external outreach.

## Goal

For every stationary ergodic binary source, prove in Lean that the minimum number of paid whole-side all-layer turns on a length-n prefix, times log₂(n)/n, tends almost surely to the Shannon entropy rate in bits. The equivalent natural-log formulation uses nats on both sides. Require contiguous targets, zero exterior bends, an actual straight crossing per turn, free complete resets, last-write signs and a blank start. Old tips may touch a later hinge without receiving new ink. This last clause is essential. The strict model has only the general converse here.

A finish requires a theorem over those actual definitions with no assumed writer, ergodic theorem, codebook, or proof placeholder. Build from pinned sources, inspect all theorem dependencies for nonstandard axioms, retain adverse controls, run an independent review, publish source on the project branch and synchronize this board. Intermediate lemmas are partial results. No claim about practical size or physical layer order.

## Assignments

* Lead, crease/study-020. Source and minimum definitions, finite-to-limit arguments, selection and sweep integration, deterministic and probabilistic assembly, board sync.
* Roll, crease/020/roll. Exact carried unit endings, effect on arbitrary signs, old-tip control.
* Peaks, crease/020/peaks. Scaled windows, selected blocks, guard and side effects.
* Frequency, crease/020/frequency. Pointwise ergodic limit for indicators.
* Converse and exploration, crease/020/converse. Try a variable-length dictionary argument bypassing the need to import Shannon–McMillan–Breiman. Challenge against periodic and biased sources.
* Architecture, crease/020/architecture. Reproducible verification of the Std and Mathlib components.
* Independent review and grooming, crease/020/review. Audit the statement and dependencies. Challenge the pricing step using integer dyadic bounds.

## First decisions

Reuse the exact carried program count in Study 019. Try fixed dyadic prices for every block label. An additive constant per block can disappear after taking the long-strip limit first and then increasing block length. Test k=2 against the strict rule, a reset after repeated signs and a random-phase periodic source whose sampling every k steps is not ergodic. If a proposed transfer assumes strict rolls, independent aligned blocks or a hidden writer, reject it and report the precise dependency.

## First integration

The deterministic upper theorem `Crease.Entropy.sliding` now elaborates with the three standard axioms. For k positive, e at least two, a fixed code with lengths ℓ and a sufficiently long bit prefix, it gives

    e · floor(log₂ n) · k · T ≤ (e+5) · (sum of ℓ over n sliding k-windows + 4n).

The threshold is independent of the sample. The sliding sum reads through n+k−1, but the actual program must respect 1 through n. The proof uses both arms of the verified selector, a k-turn ending and a descending sweep. Separate prices for groups of equal blocks let us avoid the earlier one-sided selector, aligned empirical histograms and telescoping integral. Dyadic rounding and the constant per block disappear as k grows. The [initial deterministic checkpoint](https://github.com/mikec-ai/fingerboard-game/tree/5193f24/crease/entropy) passed a fresh build of 93 modules. Lean replayed 3,060 safe declarations and checked 2,333 theorems, of which 633 come from Study 020. The [independent statement and idle-turn simplification](https://github.com/mikec-ai/fingerboard-game/tree/33816cf/crease/entropy) also compiled. In particular, allowing turns that write nothing gives the same minimum. A global reflection may be needed to remove an idle turn safely. The separate [primitive statement](https://github.com/mikec-ai/fingerboard-game/blob/33816cf/crease/entropy/Primitive20.lean) uses only explicit hinge, sign and length conditions and was independently checked from source. These counts precede the two additional modules.

## Integration checkpoint

The mixed rehearsal replayed all 3,120 safe declarations of the enlarged finite layer and 44 declarations in the first four probability modules. The verifier uses a fresh environment containing only the external imports. A deliberate deletion from the replay while leaving the axiom check intact triggered a rejection. The alternating two-phase law is ergodic but its two-step shift is provably nonergodic. This is a regression case for the alignment mistake.

The probability layer is still in development. The plan uses time averages of fixed block costs. For the converse, repeated cheap prefixes on a set of positive probability propagate to almost every path after discarding a finite initial segment. A variable-length dictionary would then force the source entropy down. This avoids needing a separate proof of the pointwise Shannon–McMillan–Breiman theorem.

[Unit endings and controls](020/roll.md) · [Peak geometry](020/peaks.md) · [Dyadic costs and review](020/review.md) · [Frequency](020/frequency.md) · [Variable-length converse](020/converse.md) · [Verification tools](020/architecture.md).
