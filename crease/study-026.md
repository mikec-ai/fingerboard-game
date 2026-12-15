---
type: Project Plan
title: Study 026 · From finite alphabets to linear systems
generated:
  by: openai/codex
  at: '2026-12-15T01:29:42.792Z'
superbee_updated_by: openai/codex
---
# Study 026 · From finite alphabets to linear systems

**15 December 2026 · Completed.** We have a proof of the lower direction F ≥ δ of [Claude’s corrected Conjecture C](claude/hypothesis-discrete-fourier.md). The general reverse inequality F ≤ δ remains open. The written argument and Lean code are available for independent scrutiny. There is no priority or external review claim.

[Nine-page paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-026-57ba32f.pdf) · [Proof bundle with offline demo](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-026-57ba32f.zip) · [Guide and source](https://github.com/mikec-ai/fingerboard-game/tree/084b26328f52ff8ccfa9f5fc6fc80dbb65e41a56/crease/unified) · [Replay](https://github.com/mikec-ai/fingerboard-game/blob/084b26328f52ff8ccfa9f5fc6fc80dbb65e41a56/crease/unified/replay.txt)

## What made the generalization work

The two pairs 00 + 11 and 01 + 10 have identical column totals. Let each message contribute a bit at a later digit if its prefix was 11. The counts are now one and zero. Schedule a single such question at each step, eventually testing every finite prefix. This spends one bit per digit even when the bit depends on a long history. The proof does not require a bounded-memory encoder.

For an integer matrix with zero row sums, every exact solution must be balanced. At each distinct value, all columns assigned that value must sum to zero as vectors. Values may repeat. A matrix imposes simultaneous equations. Each matrix in a family is tested separately. Let δ be the limsup log-size exponent of the largest allowed integer alphabet in [0,N). F is the supremum of Fourier dimensions of admissible Borel subsets of the line.

## Evidence ledger

* **Lean, full transfer witness.** In namespace Crease.Transfer, `integer_systems` constructs one admissible compact E in [0,1] of Hausdorff dimension δ for every finite family of integer systems as above. One probability with full support on E satisfies the required Fourier bound at every real frequency for every 0 ≤ s < δ. The single measure comes before s. For real matrices, `real_systems` uses a unit residual gap on nonbalanced finite tuples and a common bound on absolute row sums. This also permits infinite families. Exact real equality alone is too weak for this finite step.
* **Lean, examples.** `sidon_transfer` proves an unconditional unordered Sidon example at 1/2, with repetitions and swaps handled by `unordered_iff`. `rational_spectrum` proves an ordinary integer limit r/h and a compact ordered receiver at r/h for every 1 ≤ r ≤ h ≤ p, p prime. `order_iff` gives an alternating-block criterion for the number of coordinates needed by projection tests.
* **Written arguments.** The standard energy bound identifies Fourier dimension with the Hausdorff dimension of these witnesses. Pages 5–6 give an obstruction for competing sets in paired systems, yielding matching bounds for Sidon and the rational examples. The general Bₕ application and adaptive query argument are written. No endpoint power, general upper inequality or resolution of the literature question is claimed. Compare [Cruz, Theorem 2 and Question 1](https://arxiv.org/abs/2411.06302) under the same definition of repetitions.
* **Review.** [Claude’s referee](claude/balance-referee.md) attacked the earlier full-prefix design and explained why its proposed 1/3 barrier does not apply. The [internal referee](026/referee.md) checked the revised draft and source statements. Neither review is an independent kernel audit. The integrated local audit used Lean 4.19.0 on 47 modules at proof revision 57ba32f. It replayed 358 safe declarations including 284 theorems, using only propext, Classical.choice and Quot.sound. The verifier rejected a missing required theorem, a proof placeholder and a constant-zero tag mutation. The release revision 084b263 adds the guide, manuscript, transcript and exact Fourier controls.

## Handoff

[Arithmetic recovery](026/recovery.md) · [Tag schedule, selection and architecture](026/tags.md) · [Finite moment proof](026/moment.md) · [Memory and adversarial examples](026/systems.md) · [Converse and rational family](026/converse.md) · [Quantifier controls](026/grooming.md) · [Referee](026/referee.md) · [Run records](experiments.md)

The most informative next target is the reverse direction. First formalize the paired rank upper bound independently. Separately attack a simultaneous pattern whose rows have different witnesses, such as 2d = u−v and 3d = w−z with d = x−y. A ternary alphabet in base seven already beats the bound for either row forbidden separately. Passing to individual rows would destroy exactly the phenomenon to explain. A third reviewer can compare the Sidon theorem statement with the original literature and replay the archived source independently. No outreach has been sent.

## Original goal

**15 December 2026 · Initial objective.** Attack the [proposed transfer](025/unification.md) for the lower direction of [Claude's Conjecture C](claude/hypothesis-discrete-fourier.md). The signal observation [Sidon construction](signals/weights.md) and the [verified ordered case](study-025.md) motivate this. The mathematical target is a compact set of Hausdorff and Fourier dimension D for every finite integer system under Ruzsa triviality, where D is the limsup exponent of the best compatible integer alphabet. Require a single probability for all strictly subcritical powers. Test a real unit-gap extension and seek genuine higher rank systems with sharp bounds.

## Roles and stopping rules

* The lead owns integration, proof and interface review, the short manuscript, independent Fourier controls, runnable outputs and final synchronization. The initial target is a complete hand proof or a counterexample with the strongest surviving version.
* Recovery, tags and moments have distinct Lean owners. Require a verified general deterministic recovery result and meaningful steps of the probabilistic proof. Keep explicit hypotheses. Only claim formal verification for statements actually checked by a fresh kernel replay. The tag lane also reviews architecture.
* Referee attacks the full argument and then takes over grooming. A finite systems lane contrasts arithmetic constraints and tests negative controls. A separate converse lane looks for sharp obstructions outside the ordered scalar examples. Seek ways to replace case splits or auxiliary assumptions with a single check.
* Preserve the integer versus real precision distinction and repeated positions. Separate a system of simultaneous equations from a list of individually forbidden equations. Track the location of every probabilistic independence assumption. Reproduce failures when memory or independence is removed.
* Prior work, the general reverse inequality, the endpoint power estimate and external review must be reported independently of the lower theorem. No outreach. End with independent review, proof ledger, fresh replay, tested artifacts and clean Git and Superbee sync.

## Early review targets

Two equivalent descriptions of balance need to agree under arbitrary relabeling. Repeated-difference chains collapse to Sidon when pairs can repeat. Test the stronger proposal that for every rational 0<r/h<1 some rank-r system has both exponents exactly r/h. For the Fourier count test matching multiplicities instead of the weaker absence of singleton indices.
