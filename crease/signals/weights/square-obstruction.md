---
type: Research Note
title: Crease · Unbounded multiplicity after reweighting
generated:
  by: openai/codex
  at: '2026-12-14T22:04:59.302Z'
superbee_updated_by: openai/codex
---
# Why restriction cannot give simple multiplicity

14 December 2026 · Independent review for [finite precision and the symmetric square](precision.md). This note checks pages 1–6 of the [symmetric-square proof](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-symmetric-square-v1.pdf). The construction gives Lebesgue spectral type with integrable, essentially unbounded multiplicity. The exceptional set can have arbitrarily small Haar length, but it contains the same-color event of probability 1/2. The distinction between length and probability matters.

**Follow-up.** Pages 7–9 give a second construction with small exceptional length and sample probability simultaneously. This reviewer checked the first-table choice, the distinct-class coverage rule and the sparse repair. The obstruction below persists with constants depending on the fixed finite initial positions. The same-color warning above concerns the first construction only.

## Local check of the construction

In the [construction](square-construction.md) use one fair color bit, and include the symbols through max(0,n−2) in the level-n label. Let η=2^(−s−n), s≥16. Distinct offsets a,b have spacing at least 1/η, their difference divides both, and q is 1 modulo each difference. For A the maximum offset take ηq>(A+1)². Put δ=a−b, p=q+a, r=q+b and M=q². The raw alphabet is I=[−B,q+B] intersected with the integers, B=⌈64ηq⌉.

The solutions of pu+rv=0 modulo M have an integer basis

    e₂=(c,q+d),   e₁=e₂+(r,−p),   c=b²/δ,   d=−ab/δ.

Indeed both vectors have dot product M with (p,r), their determinant is M, and w=(h,1−h) with h=(1−r)/δ has dot product 1. The basis matrix differs from qI₂ by at most 4(A+1)² in maximum absolute row sum. Thus nonzero kernel vectors have sup norm at least q−4(A+1)².

For any desired digit t, reduce tw into the half-open fundamental parallelogram. Both coordinates lie between −4(A+1)² and q+4(A+1)². For incoming carry κ in {−1,0,1,2} subtract κw, changing either coordinate by at most 6ηq. The adjusted symbols are legal and the outgoing carry is unchanged. A single tail in units of its parent lies in [−0.01,1.01] by geometric summation, so these four carries suffice for a pair. After fixing opposite colors, the next level knows its labels before the current symbols have been committed. Compute its outgoing carry, then commit the current symbols. Telescoping the equations gives a coding of every circle point.

Conversely for two candidate symbol pairs in [4B,q−4B]², the difference after compensating the incoming carries with w has norm at most q−8B+9ηq. This is too small for a nonzero kernel vector. Hence among interior candidates the outgoing carry is known without knowing the incoming one. One digit of lookahead recovers both current symbols. Distinctness of the two delayed labels is required in these arguments.

An independent integer control tested 70,980 residue and carry choices across five spacings, including endpoints and all four carries. The test uses exact inverse-matrix reduction and two to six local labels. It checks the local formula only. The proof covers the growing alphabets.

## Counting atoms with density bounds

Write Pₙ=2∏_{j≤n}mⱼ for the number of single-path prefixes, including the color, and Dₙ=∏_{j≤n}qⱼ². Here mⱼ is the alphabet size at step j. The equiprobable path law is π. Then 4≤Pₙ²/Dₙ≤C_* since mⱼ/qⱼ=1+O(2^(−s−j)).

On the event of goodness after R, meaning all later labels differ and both symbols are interior, any fixed ordered pair of length-R prefixes and a depth-n observation allow at most four extending prefix pairs. Decode up to n−1 and retain the four possible incoming carries at n. Each length-n pair has mass Pₙ^(−2). Passing to refining observation cells shows that the restricted sum law has density at most one. These events of eventual goodness exhaust full probability by summability. This proves absolute continuity without selecting any inverse measurably.

Each actual infinite pair representing z gives a length-n cylinder whose sums lie within 4/Dₙ of z. Since some pair exists for every z, Lebesgue differentiation gives density at least 1/(8C_*) almost everywhere. The integral of the number of all ordered representing paths is at most 4C_* by Fatou, using the Pₙ² image arcs of length at most 4/Dₙ and eventual separation of distinct paths into distinct prefixes. This bounds even geometric representations. Off the arcs of opposite-color boundary violations and same-color first sums, decoding gives uniqueness up to permutation. Those exceptional arcs have total length O(2^(−s)+1/q₁).

Fix a color and work on the real lift. Two different paths first differing at j are separated by at least (qⱼ−2)/Dⱼ. An interval of length r with 1/Dₙ≤r≤1/Dₙ₋₁ hits only boundedly many level n−1 parents and O(1+rDₙ/qₙ) children in each. Dividing by Pₙ gives O(√r). This proves the lower Hausdorff measure bound of order 1/2. The cylinder cover proves the upper one. Since the real lift has length less than two and each color has injective real coding, each numerical point has at most four path preimages.

## The obstruction survives arbitrary input reweighting

For a probability ν=wσ, let G={w(X)>0} on paths. The pushforward τ of π restricted to G, without renormalizing, is equivalent to ν. Write f_G for the density of τ*τ. Disintegrate the restricted pair law over the sum. For almost every z, every positive ordered path atom contributes at most one to f_G(z). Indeed the restricted density bound applies simultaneously to the countable family of prefix events with goodness after R, and every conditional atom lies in one of these events. Sorting numerical pairs merges at most 2·4² ordered path atoms. Equivalent product laws have equivalent conditional laws almost surely by positive reweighting. Thus f_G≤32m_ν almost everywhere, where m_ν counts the positive conditional atoms of the sorted numerical pair and is set to zero off its spectral type.

For any finite path measure of mass b>0, two draws sharing their prefix through n−1 have unnormalized product mass at least b²/Pₙ₋₁ by Cauchy–Schwarz. Their level-n labels are equal. The new digit sum depends only on u+v, with at most 2mₙ choices. Therefore all these outputs lie in a union of intervals of total length at most 8Pₙ/Dₙ. For a sum density g, Hölder gives

    ∫ g^p ≥ (b²/Pₙ₋₁)^p · (Dₙ/(8Pₙ))^(p−1)
           ≳ b^(2p) mₙ^(p−1) / Pₙ₋₁        for p>1,
    ‖g‖∞ ≥ b² Dₙ/(8PₙPₙ₋₁) ≳ b² mₙ.

Apply this to both the G-restriction and the path weight w(X). Since qₙ>(Pₙ₋₁+1)^n, the lower bound diverges for every p>1. Hence neither the sum density nor m_ν belongs to any such Lᵖ with respect to Haar length. Only the second bound is needed for unboundedness. No positive restriction can give simple spectrum or even bounded multiplicity.

## Scope and earlier work

[Ryzhikov 2024, pp. 1–2 and 8](https://arxiv.org/pdf/2406.08409#page=8) distinguishes bounded multiplicity, finite multiplicity and the explicit question of simple absolutely continuous symmetric powers. [Ryzhikov 2025](https://www.mathnet.ru/eng/faa4239) treats different powers of a common unitary. The [Ryzhikov–Fridman 2026 abstract](https://www.mathnet.ru/eng/aa2029) describes homogeneous multiplicity two of a tensor square without asserting absolute continuity there. English and Russian searches did not settle priority for the present statement. This is a unitary construction with finite almost-everywhere, essentially unbounded multiplicity. It does not settle simplicity, bounded multiplicity or ergodic realization.

The role of the arithmetic progression is decisive. Its short self-sum makes equal-label pairs extremely concentrated even after restriction. The earlier [L² upgrade failure](linear-exploration.md) did not imply this obstruction. The new proof also uses the uniform density bound for every good prefix pair. Any attempt at simplicity within this framework should replace the short self-sum while preserving the mixed-label decoding argument.
