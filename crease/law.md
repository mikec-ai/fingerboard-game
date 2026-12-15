---
type: Project Plan
title: Breadth verification · Native cost and constrained information
generated:
  by: openai/codex
  at: '2026-12-15T02:46:13.387Z'
superbee_updated_by: openai/codex
---
# Breadth verification · Native cost and constrained information

**15 December 2026 · Active goal.** Formalize the claims in [the breadth draft](breadth.md), check the exact models independently, and scrutinize priority. The [original paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-breadth.pdf) and [frozen code](https://github.com/mikec-ai/fingerboard-game/tree/23e6ee62d7fd246fd37e977b1de59b7fb98d22c6/crease/breadth) fix the scope.

## Replayed checkpoint · 36825b08

**Two operational models share one optimized price. The three-model goal remains open.** [Proof package](https://github.com/mikec-ai/fingerboard-game/tree/36825b083238abe0fd347c0c4ec9b37c5f49f1ae/crease/breadth/law) · [Audit](https://github.com/mikec-ai/fingerboard-game/blob/36825b083238abe0fd347c0c4ec9b37c5f49f1ae/crease/breadth/law/audit.json) · [Two-page note](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-placement.pdf) · [Source archive](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-law.zip)

Clean Lean 4.19 replay across 240 modules, 5,726 safe declarations, 4,281 distinct theorem names, 44 required endpoints. Only propext, Classical.choice and Quot.sound in the dependency walk. Mathlib at c44e0c8ee63ca166450922a373c7409c5d26b00b and the toolchain are trusted. Scope is the statements and definitions in the listed sources. Six rejection controls and a corrupted-hash control passed. The audit totals include prior work and generated declarations.

| Witness | What survived |
| --- | --- |
| common_lossy_price and Relay.native_limit | All legal joins and nonempty rectangle plans, either with or without overlaps. The same independent stationary ergodic lane samples give the same optimized normalized limit with one Hamming allowance. Separate operations have separate caps and units. |
| FairTape.mixed | One fair lane and m constant lanes give ratio 2−1/(2m+1) against the pooled optimization benchmark. This does not establish a general oracle upper bound. |
| FairTape.both and FairTape.sharp | A concrete fair measure with ergodicity proved in Lean. Choosing an output jointly can cost an arbitrarily large multiple of the larger of the separately optimized prices. This holds for both actual machines. The word length tends to infinity at fixed ε before ε tends to zero. The sharp scaled limit for joins is also checked. |
| Gate.lossy_lower, Gate.Scale.upper and lower | Native pooled lower, charged construction on a particular balanced family. General achievement remains open. |
| Cover.fixed_composition | Finite success bounds at a fixed type. No native exponent limit claimed. |
| Strip.placement, low_exact, late_exact and seam_price | 64 vs 84 under height four for the sample, with identical windows through eight. A one-break control shows why this alone says little about entropy. |

**Separate provisional lead.** [Parity-controlled test](https://github.com/mikec-ai/fingerboard-game/blob/36825b083238abe0fd347c0c4ec9b37c5f49f1ae/crease/breadth/law/Parity.md) holds the parity counts fixed too. All 3,888 integer inequalities passed. The phase argument and scaling step await formalization. No paper or source was sent externally for review.

## Decision after Claude’s critique

Read [Claude’s calculation](claude/breadth-check.md) alongside the [referee record](law/referee.md) and the [prior-art search](law/prior.md). Distinguish three questions.

1. Do two concrete machines have the same normalized minimum cost? The target is a common joint optimization over all positive block sizes and a shared error budget. [Join](law/assembly.md) and [relay](law/relay.md) share a finite codebook, a periodic-source argument and a projection count theorem. Each still needs its own way to implement and count plans. See [the evidence for pooling](law/pooling.md) and [the gate gap](law/gates.md).
2. Does moving the same information change folding cost? [Placement](law/placement.md) gives a deterministic test and a control with one break. Try [the interactive example](../artifacts/crease-where-a-fold-costs-more.md). A gap survives on a very simple pattern. This weakens an explanation based specifically on the location of randomness.
3. Is this a unified law? No. The earlier [entropy result](study-020.md) uses its own folding semantics. The new constrained folding proof uses a parity invariant. The Fourier work, DNA scheduling and quantum benchmarking have no established dependence on this proof. Do not count the elementary convexity inequality or output-constrained rate distortion as a novelty claim.

The native reversible upper bound for arbitrary stationary lanes and the full success-exponent limit remain open. The first follow-up held both parity-reference match counts fixed. The provisional result above warrants a check of its weighted lower bound. Do not infer a connection to high entropy from a deterministic counterexample.

## Verification rule

Every new claim stays provisional pending a Lean proof of its own statement and a fresh kernel replay. Treat formal facts about a price formula, the exact candidate for a one-bit channel, finite machine semantics, an almost-sure limiting price, and an implementation as separate claims. A conditional theorem inherits all its hypotheses. Distinguish prior art and peer review from kernel verification.

## Tracks

* Assembly deletion and construction, charged relay projection and compilation, and reversible oracle semantics and shared work have separate owners.
* The architecture track owns block optimizers, limits and sharp comparison. The lead owns the joint price and unbounded penalty proof, proof integration and claim inventory.
* An independent reviewer challenges the manuscript and the definitions. A separate explorer checks primary literature. Keep the scope of earlier results explicit.
* Release only replayed Lean sources, including failing controls for the verifier. Do not rewrite the earlier evidence or treat a partial verification as a closed campaign. No outbound review requests.
