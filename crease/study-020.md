---
type: Project Plan
title: Study 020 · Entropy rate from carried folds in Lean
generated:
  by: openai/codex
  at: '2026-12-14T19:51:42.246Z'
superbee_updated_by: openai/codex
---
# Study 020 · Entropy rate from carried folds

**The theorem compiled. Clean replay in progress.** Research-lab [22de943](https://github.com/mikec-ai/fingerboard-game/blob/22de943dbe5f3c739b2ed72b3e322cceb34caf54/crease/entropy/README.md) builds on 0db6b73. [Prior kernel result](study-019.md) · [Hand argument](signals/next/source-rate.md) · [Independent referee](claude/entropy-referee.md) · [Parallel approximation effort](signals/synthesis.md). No external outreach.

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

## End-to-end result

Lean 4.19.0 accepts [source_law](https://github.com/mikec-ai/fingerboard-game/blob/22de943dbe5f3c739b2ed72b3e322cceb34caf54/crease/entropy/mathlib/Statement20.lean). For any probability measure on one-sided binary sequences with an ergodic one-place shift, both limits exist and agree almost surely. One limit uses the Shannon entropy of the first k symbols divided by k, the other the true minimum paid turns on the first n symbols times log₂(n)/n. Inputs can have arbitrarily long memory. The proof does not require a choice of available writer, a convergent subsequence, or independent blocks.

The [independent formulation](https://github.com/mikec-ai/fingerboard-game/blob/22de943dbe5f3c739b2ed72b3e322cceb34caf54/crease/entropy/mathlib/Referee20.lean) uses absolute distance to the hinge for the coordinate map, tests straddling by neighbors, and updates ink during a turn. It proves agreement with the original interpreter on every program. Its theorem `Crease.Entropy.Referee.expanded` spells out the sum over cylinder probabilities and exhibits a program for each prefix, active at every turn and no more expensive than any competitor, even those with idle turns. It shares the asymptotic proof. The reviewer checked the lead's statement and the guide. The lead in turn checked the dyadic inequality and class split. Multiplying by 2^W uses the very same denominator in pricing and accumulation. The sum for a class of two halves contributes at most two full Kraft allowances, with one further bit per selected row, not per class.

### Changes from the hand argument

* The deterministic bound buys two arms per peak with the prior strict selector, then uses the carried unit roll. This proves a full upper construction without relying on any of the four hand lemmas identified by the [earlier referee](claude/entropy-referee.md). It does not certify every step of that different construction.
* The upper limit uses fixed prices on overlapping windows. [Frequency](https://github.com/mikec-ai/fingerboard-game/blob/22de943dbe5f3c739b2ed72b3e322cceb34caf54/crease/entropy/mathlib/Frequency.lean) proves the one-step pointwise ergodic theorem needed here. Subadditivity and Fekete give the block-entropy limit. [Examples](https://github.com/mikec-ai/fingerboard-game/blob/22de943dbe5f3c739b2ed72b3e322cceb34caf54/crease/entropy/mathlib/Examples20.lean) constructs the alternating random-phase law, proves the two-step shift fails ergodicity, and derives a zero coefficient for both paths. The fair-coin corollary assumes the ergodic law and its cylinder probabilities and yields coefficient one.
* [Lower20](https://github.com/mikec-ai/fingerboard-game/blob/22de943dbe5f3c739b2ed72b3e322cceb34caf54/crease/entropy/mathlib/Lower20.lean) propagates a liminf saving by a fixed margin on a positive-probability set to arbitrarily long cheap prefixes on almost every path. Removing any fixed initial shift costs at most that many turns to repair. [Converse](https://github.com/mikec-ai/fingerboard-game/blob/22de943dbe5f3c739b2ed72b3e322cceb34caf54/crease/entropy/mathlib/Converse.lean) charges every position lacking a dictionary match, even a skipped one. Stationarity then controls the expectation. This bypasses the need to formalize Shannon–McMillan–Breiman.

### Boundaries

The [strict lower theorem](https://github.com/mikec-ai/fingerboard-game/blob/22de943dbe5f3c739b2ed72b3e322cceb34caf54/crease/entropy/mathlib/Statement20.lean) quantifies over every certified no-contact program. General strict achievability remains open here. The idealized integer model does not verify stack order, continuous motion, partial unfolding or material thickness. The estimates prove a limit, with no useful crossover reported. No novelty, priority, publication or external peer-review claim.

[Unit endings and controls](020/roll.md) · [Peak geometry](020/peaks.md) · [Dyadic costs and review](020/review.md) · [Frequency](020/frequency.md) · [Variable-length converse](020/converse.md) · [Verification tools](020/architecture.md).
