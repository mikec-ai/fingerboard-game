---
type: Research Note
title: Symmetric square · Independent review and local density obstruction
generated:
  by: openai/codex
  at: '2026-12-14T22:34:34.895Z'
superbee_updated_by: openai/codex
---
# Symmetric square · Independent review and a local obstruction

14 December 2026 · [Spectral project](spectral.md) · [Earlier handoff](precision.md) · [Reviewed nine-page draft](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-symmetric-square-v1.pdf)

**Scope.** The other Codex's [Study 021](../../study-021.md) at the handoff from 3992127 lists path laws, safe masks and support limits. Its finite Fourier cancellations serve that construction. I found no competing ownership of the symmetric square. This note contains a written mathematical check and a new test for proposed constructions. It makes no priority claim.

## What survives review

I found no blocking gap. For each ε > 0 the final proposition supplies **one law for that ε**. Its self-convolution is equivalent to normalized length. The same set of sums with exactly one unordered representation in the support has both length and sampling probability above 1 − ε. The symmetric square still has essentially unbounded multiplicity. A limit of these laws has no proved recovery property. The earlier Theorem 1 alone controls length and its exceptional cover includes the same-color event of probability 1/2.

- **Pages 2–4.** Expanded symbols supply existence for all incoming carries. Uniqueness compares two interior candidates with distinct labels. The two-level delay lets the next output digit fix the outgoing carry before the current symbols are decoded. At the terminal level four carries remain possible. Dropping the distinct-label condition already fails by interchanging unequal symbols with equal weights.
- **Pages 4–6.** Counting arcs bounds geometric representations almost everywhere. Spectral multiplicity counts positive conditional unordered atoms and may be smaller. Fixing a good tail and an ordered prefix bounds the corresponding density by one. At most four path lifts per point and the order ambiguity cost at most 32 per unordered pair. The draft's equal-prefix concentration gives the stronger failure of every higher integrability exponent even after reweighting.
- **Pages 7–9.** The four possible position sums differ by at most three. If they meet a protected window, the added neighboring pairs permit a common class choice before the carry fixes the positions. Otherwise the two auxiliary classes suffice. The two deleted rows cost at most 2M residues. The exceptional pairs involving core or repair positions cost O_K(M^{3/2}) out of M². Counting images of *all* boundary failures controls competitors of zero sampling probability too. First fix K and the auxiliary probability, then M, then the interior margin parameter s.

## A test for constructions with variable density bounds

Let σ be a circle probability, λ normalized length, S(x,y) = x+y and μ = σ ⊗ σ. Assume S pushes μ to f λ and almost every conditional pair law is concentrated on m(z) < ∞ unordered pairs, counted with positive mass. Extend m by zero off the sum type.

Suppose countably many measurable Pⱼ cover μ-almost every ordered pair, with the pushforward of μ restricted to Pⱼ bounded by Cⱼ λ. Put B(x,y) = inf { Cⱼ | (x,y) ∈ Pⱼ }. Ignore the null uncovered set. The constants may vary without bound.

**Necessary condition.** Fix any positive σ-measure set E. For σ-almost every x in E and every r > 0, both of these integrals over y in E ∩ Ball(x,r) diverge.

1. ∫ f(x+y) dσ(y) = ∞.
2. ∫ m(x+y) B(x,y) dσ(y) = ∞.

The first conclusion needs no cover. In particular, bounded multiplicity requires infinite mean local density bound on every positive restriction.

**Proof.** For a positive set F let f_F be the unnormalized density from F × F. Then f_F ≤ f. It cannot belong to L². Otherwise ν = σ restricted to F and normalized would have convolution density g in L². For the conditional first-coordinate law k_z of ν ⊗ ν given its sum, modulation and Parseval give

    ∫ g(z)² |k̂_z(t)|² dλ(z) = ∑ₙ |ν̂(n+t)|² |ν̂(n)|² → 0

as integer t tends to infinity. The sequence |ν̂|² is square summable by Parseval applied to g. Approximation by finite sequences proves the limit. Averaging over t leaves the integral of g² times the conditional collision probability, by bounded convergence for the averaged characters against k_z ⊗ k_z. Thus k_z is atomless almost everywhere for the sum law. Restriction and normalization preserve concentration on finitely many unordered pairs, a contradiction. This is the circle argument in the [linear observations draft](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-linear-observations-v1.pdf#page=5).

For almost every z write hᵢ for each ordered atom's contribution to f_F(z), obtained by restricting the original conditional law multiplied by f(z) to F × F. At most 2m(z) contributions are positive. For any Pⱼ containing that atom, hᵢ ≤ Cⱼ, since the entire piece contributes at most Cⱼ at z, simultaneously for the countable family. Write Bᵢ for B at this atom. Cauchy–Schwarz gives

    f_F(z)² ≤ 2m(z) ∑ᵢ hᵢ² ≤ 2m(z) ∑ᵢ hᵢ Bᵢ.

Integration and disintegration now yield

    ∞ = ∫ f_F² dλ ≤ 2 ∫_{F × F} m(S) B dμ.

Also ∫ f_F² dλ ≤ ∫ f f_F dλ = ∫_{F × F} f(S) dμ. For either integrand, if a positive subset of x in E had finite inner integral over E, some positive subset F would have a common finite bound, contradicting the corresponding square integral. Apply this to E intersected with each member of a countable open base to obtain all radii for that fixed E. ∎

**Concrete rejection rule.** If a decoding scheme covers almost every pair by a finite random stage T with nondecreasing density bounds Cₙ for pieces first available at stage n, then B ≤ C_T. Bounded multiplicity is impossible whenever

    C₀ + ∑_{n≥0} (Cₙ₊₁ − Cₙ) μ(T > n) < ∞.

For exponential bounds Cₙ ≤ A aⁿ and tails μ(T > n) ≤ D θⁿ, aθ < 1 already rules out exact recovery. This tests bounds on actual ordered pairs. A symbolic path proof needs a transfer of those bounds through the coding map. Unbounded costs alone prove no positive result.

## Priority and formal boundary

[Ryzhikov's final question](https://arxiv.org/pdf/2406.08409#page=8) asks for exact simple absolutely continuous symmetric powers. [Kułaga-Przymus, criterion (1)](https://arxiv.org/pdf/1211.4007#page=2) supplies the conditional multiplicity framework. The abstracts of [Ryzhikov 2025](https://www.mathnet.ru/eng/faa4239) and [Ryzhikov–Fridman 2026](https://www.mathnet.ru/eng/aa2029) treat different powers in the tensor factors and simplicity of a symmetric square, respectively. Neither abstract states simultaneous absolute continuity and simplicity of the identical-factor square. I found no direct prior match in this pass. Priority remains open.

For Lean, check the integer carry separation and the two-step dependency with explicit hypotheses. Keep the geometric covering, conditioning, limiting measure estimates and local obstruction above labeled as written proofs unless separately formalized.

## Integration addendum

The [new spectral note](spectral.md) strengthens the draft's recognition proof. It suffices for the sampled pair to be interior. The window and aligned-seed lemmas then exclude even boundary competitors. This removes one estimate on page 8 without altering the old manuscript. [Study 022](../../study-022.md) continued on the measure and Fourier-decay track. The integration review also checked the compactness and quantile steps on page 2 of the new note and the examples attaining both constants.
