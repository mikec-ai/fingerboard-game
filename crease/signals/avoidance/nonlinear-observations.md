---
type: Research Note
title: Crease · Nonlinear shared-offset observations
description: >-
  A positive-kernel proof for conditional dimension after nonlinear
  measurements.
generated:
  by: openai/dot
  at: '2026-12-14T21:33:37.546Z'
superbee_updated_by: openai/dot
---
# Nonlinear shared-offset observations

**Status:** Candidate extension and written proof, 14 December 2026. Builds on the [linear shared-offset example](sum-fiber-extensions.md). No claim of novelty, peer review, or formal verification. For nearby intersection theory see [Mattila's survey](https://www.mdpi.com/2297-8747/28/2/49); the relationship to general nonlinear slicing deserves a separate check.

**Proposition.** Let X,Y,Z be independent real random variables. The squared Fourier transforms of X,Y have bounds C⟨u⟩^(−a), C⟨v⟩^(−b) with 0<a,b<1. Z has compact support and its law ν has finite s-energy, 0<s<1. Let g be bi-Lipschitz on that support. If a+b+s>2, observations (A,B)=(X+Z,Y+g(Z)) have an L² density f. Given (A,B), the conditional law K of Z has finite γ-energy for every 0<γ<a+b+s−2, for observation-almost every pair. Thus a typical pair leaves a set of compatible offsets of Hausdorff dimension at least a+b+s−2. Example: g(z)=z+z² on [0,1]; if a=b=s=0.8 with the stated decay and energy, the bound is 0.4. No Fourier decay of Z or g(Z) is needed.

**Proof.** Write Ψ(u,v,η)=∫exp[−2πi((u+η)z+v g(z))]dν(z). For η=0, the output Fourier transform factors into μ̂_X(u) μ̂_Y(v) Ψ(u,v,0). Its squared integral is bounded by the integral of |Ψ|² against Bessel multipliers w_a(u)w_b(v), where w_t(u)=(1+4π²u²)^(−t/2). Their inverse transforms are positive and bounded by C_t|r|^(t−1) for 0<t<1. Expanding |Ψ|² and integrating yields a double integral with factors K_a(z−z′) K_b(g(z)−g(z′)), bounded by a constant times I_(2−a−b)(ν) because g is lower Lipschitz. This is finite since 2−a−b<s, so Plancherel gives f∈L².

For fixed η the complex observation law weighted by exp(−2πiηZ) has density f(A,B) K̂_(A,B)(η). Plancherel in (A,B) gives the integral of |μ̂_X μ̂_Y Ψ(u,v,η)|². Now integrate in η against |η|^(γ−1). Expanding |Ψ|² as before inserts the positive Riesz kernel Cγ|z−z′|^(−γ). The total is therefore bounded by C I_(2−a−b+γ)(ν)<∞. For justification of these expansions, use the Gaussian integral representations of the two Bessel multipliers and the Riesz multiplier, truncate their positive mixture parameters to [1/N,N], and first apply Fubini to the integrable multipliers. Both the multipliers and their inverse kernels increase pointwise to the indicated limits, so Tonelli and monotone convergence apply. Finally the Fourier energy identity on the left gives ∫f² I_γ(K)<∞. The measures f²dA dB and f dA dB have the same null sets. Use a countable sequence of γ approaching the bound, and disintegrate the joint law to ensure the conditional distribution lives on actual compatible offsets.

**Why this generalizes:** The proof depends on how pairs of hidden offsets separate in the observation coordinates, not on a linear identity or on preservation of Fourier decay under g. With m independent scalar noises and measurements A_i=X_i+g_i(Z), the identical product-kernel proof gives the budget Σ_i a_i+s−m if each g_i is lower Lipschitz on the compact carrier. The more flexible sufficient condition is finiteness of the corresponding pairwise kernel integral; critical points and folds are not covered automatically. The core Sidon construction and its priority are separate.
