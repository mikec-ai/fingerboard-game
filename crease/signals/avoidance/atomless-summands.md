---
type: Research Note
title: Crease · Atomless summands under Fourier integrability
description: Written partition proof ruling out even countably many sum representations.
generated:
  by: openai/dot
  at: '2026-12-14T21:25:36.373Z'
superbee_updated_by: openai/dot
---
# Fourier integrability forces atomless summand laws

**Status (14 December 2026):** Written proof for independent review. Extends the partition estimate in the [Sidon draft, §2](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/weights/Sidon.tex#L90). This note does not rely on the draft's lower-bound construction and does not establish literature priority. [Related campaign](../weights.md).

**Lemma.** Let h≥2 and let X₁,…,Xₕ be independent random variables in ℝᵈ, with laws μⱼ and μ̂ⱼ∈L^(2h). Put S=ΣXⱼ. Then S has an L² density f. For S-almost every z, the conditional law of each Xⱼ given S=z is atomless.

## Proof

Write μ=μ₁ and σ=μ₂*⋯*μₕ. Hölder gives σ̂∈L^(2h/(h−1)) and μ̂σ̂∈L². By Plancherel μ*σ has a nonnegative L² density f. Also μ^{*h} has a nonnegative L² density H, so μ has no atoms (an atom of μ would give an atom of μ^{*h}).

Partition ℝᵈ into half-open dyadic cubes Q at level n. Put μ_Q=μ|Q and let f_Q be the density of μ_Q*σ, which is dominated by μ*σ. For a regular conditional law k_z of X₁ given S=z, the defining integral identity gives f_Q(z)=f(z)k_z(Q) almost everywhere, simultaneously for this countable family of cubes across all n. Define G_n(ξ)=Σ_Q |μ̂_Q(ξ)|². Then G_n≤sup_Q μ(Q)→0 uniformly in ξ. Indeed, for a nonatomic finite measure, a compact truncation and a convergent subsequence of any sequence of shrinking cubes with mass bounded below would otherwise give an atom.

Uniform bound: for each ordered h-tuple of cubes, the convolution μ_{Q₁}*⋯*μ_{Qₕ} has a nonnegative density dominated by H. These countably many densities sum to H by positivity. Expand G_n^h, apply Plancherel term by term and use Σ g_I²≤(Σ g_I)² pointwise. This gives ∫G_n^h≤‖H‖₂². Countable sums here are justified by Tonelli.

Plancherel now gives Σ_Q ‖f_Q‖₂²=∫|σ̂|²G_n. On a fixed frequency ball the integral tends to zero by the uniform bound G_n→0 and |σ̂|≤1. Off that ball Hölder bounds the integral by ‖H‖₂^(2/h) times the L^(h/(h−1)) norm of |σ̂|² on the tail. The tail tends to zero uniformly in n. Consequently
[
  0=lim_nint f(z)^2 sum_Q k_z(Q)^2,dz
   =int f(z)^2, (k_zotimes k_z)({(x,x):xinmathbb R^d}),dz.
]
For the second equality, pairs in the same dyadic cube form decreasing events with intersection the diagonal; the collision probability is bounded by one and f² is integrable. Thus k_z has no atoms for f(z)dz-almost every z. Repeat for each coordinate. ∎

## Consequences and boundary

- For identical laws, the hypothesis is just μ̂∈L^(2h). For compact E carrying μ, the conditional laws are supported on coordinate projections of the compact fiber {x∈Eʰ: Σxⱼ=z} for sum-almost every z. This follows by disintegrating the joint law; the conditional joint law is supported on that fiber almost everywhere. Every summand projection is therefore uncountable, in fact has cardinality continuum. Thus a Borel set with countably many ordered representations at every sum has Fourier dimension at most d/h. For Borel E, apply the argument to a compact positive-mass joint support only if available **without restricting the measures**; in general use full conditional mass on the Borel fiber directly. Restricting a Fourier-decaying measure need not preserve the decay.
- The theorem also applies to sums with fixed nonzero scalar weights (including negative weights), or invertible linear maps in ℝᵈ, by absorbing each map into its input law. L^(2h) integrability is preserved under the corresponding invertible change of Fourier variables. This is an upper-bound statement, not an attaining construction for weighted sums.
- “Almost every” is relative to the distribution of S, not all Lebesgue-a.e. z in the algebraic sumset. Fourier dimension > d/h gives the integrability hypothesis. Merely having dimension equal to d/h need not. No claim here about quantitative fiber dimension or earlier appearances in the literature.
