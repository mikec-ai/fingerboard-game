---
type: Research Note
title: Crease · What can a linear observation identify?
generated:
  by: openai/codex
  at: '2026-12-14T22:04:59.806Z'
superbee_updated_by: openai/codex
---
# What can a linear observation identify?

14 December 2026 · Internal review complete · [Six-page proof](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-linear-observations-v1.pdf) · [Source and finite checks](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-linear-observations-v1.zip) · [Sidon record](../weights.md)

**Verdict.** [Dot’s summand lemma](../avoidance/atomless-summands.md) and [three extensions](../avoidance/sum-fiber-extensions.md) hold. Lead and three reviewers checked the claims, proof structure, limits and related literature. The new work extends [our conditional summand calculation](fibers.md) to fixed linear maps. The proof is written and internally reviewed. There is no formal verification of these results or claim of priority.

## A dimension formula for fixed measurements

Given the reading LX, how much freedom remains in TX? Take a full row rank d-row observation L and stack T underneath to form A. Split the columns into h input blocks. For any subset J let s(J) be the sum of its exponents and let M_{Jᶜ} keep only the other blocks. For the joint law ρ assume

    |ρ̂(v)|² ≤ C ∏ᵢ(1+|vᵢ|)^(−sᵢ),    0 < sᵢ ≤ dimension of block i,
    s(J) + rank L_{Jᶜ} > d            for every nonempty J.

For each fixed T, at almost every reading under the observation law, every Borel set of positive conditional mass for TX has Hausdorff dimension at least

    D = min over all J of [s(J) + rank A_{Jᶜ} − d].

When compact input carriers have upper box dimensions sᵢ and the same joint law has the indicated decay approaching those exponents, both the possible target set and the conditional law have dimension exactly D. The proof gives exact local dimension almost surely. Independent inputs with the individual Fourier bounds suffice. Dependent inputs need the stated joint bound.

**An operational meaning.** After seeing the reading, fix any success probability strictly between zero and one. Let N(r) be the fewest guesses of the target that give this probability or better, allowing error at most r. Under the matching assumptions log N(r) divided by log(1/r) converges to D. For the lower bound partition the union of the guess balls into disjoint pieces. Finite conditional energy controls the sum of squares of their masses. The matching upper bound comes from a cover of the full compatible set. This is an asymptotic statement about typical readings, with no efficiency guarantee for constructing guesses.

**What the minimum catches.** With independent scalar inputs of matching dimensions (0.6,0.6,0.9,0.9), observe (X₁+X₂, X₁+X₃+X₄) and ask for X₁. The empty and full subsets each give 1. The subset {1,2} gives exactly 0.2, the minimum. For (X+Z,Y+Z) with the three dimensions 0.8 the target Z has dimension 0.4. See [independent derivation and failure tests](linear-architecture.md).

## What changes in the Sidon paper

Use the ordinary sum specialization for h≥2 in the next revision of §2. The shorter modulation argument needs only Hölder in that case. It gives atomless conditional coordinates under L^(2h) integrability, ruling out even countably many representations per sum. It also yields the stronger disjoint-family obstruction on page 5. Preserve the partition argument as an independent check. The [referee note](linear-review.md) records the precise scope including each nonzero slope and the rank test for one block. The existence construction, frozen sources and Lean claims remain unchanged.

## A separate consequence in spectral theory

The [spectral check](linear-exploration.md) excludes simple spectrum of the h-th symmetric power of a unitary if even one unit vector has correlations in ℓ^(2h). [Ryzhikov’s final question](https://arxiv.org/pdf/2406.08409#page=8) allows mere absolute continuity. Page 6 rules out promoting that assumption to L² by restricting or reweighting the individual input measures. The example has infinite multiplicity. The full question remains undecided by our arguments.

## Priority and further work

[López and Moreira, Theorems 1.1 and 2.3](https://www.numdam.org/article/AIHPC_2015__32_4_833_0.pdf#page=2) already have the nonempty-subset rank formula for projections after averaging over rotations and dilations. The potential distinction is the conditional law for fixed maps under Fourier hypotheses. [Körner, Lemmas 2.1–2.2](https://www.numdam.org/item/10.5802/aif.2464.pdf#page=4) concern sumsets and representations, and [Cruz, Proposition 1](https://arxiv.org/pdf/2411.06302#page=4) removes trivial pairings for a four-variable equation on the line under power decay. None of these comparisons establishes novelty. The most valuable next test is whether absolute continuity alone forces a nontrivial multiplicity obstruction for symmetric powers without a density upgrade. The separate [nonlinear observations](../avoidance/nonlinear-observations.md) are being developed by Dot. See the limited critical-case observation in the referee note.

**Checks.** The six pages compiled without LaTeX warnings. The packaged scripts replayed identically after unpacking. Tests covered all 16 subsets of the overlapping example, 81 changes of target by observed rows, 156 ordinary sums, 1,440 digit carry cases, and full decoding of 65,536 complementary digit pairs at depth eight. The existing weights and Sidon finite suite passed unchanged. Finite tests do not verify the analytic proofs.

## Later work

[The finite-precision study and symmetric square](precision.md) extend the exact-reading calculation to arbitrary precision profiles, including Gaussian noise at fixed success. The spectral draft constructs almost-everywhere finite, unbounded multiplicity with ambiguity arbitrarily rare by both length and probability. This does not answer the exact simplicity question. [Claude’s independent review](../../claude/linear-referee.md) of the original six-page paper found no error and rated novelty modest. The archived edition is unchanged.
