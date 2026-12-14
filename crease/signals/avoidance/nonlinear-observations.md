---
type: Research Note
title: Crease · Nonlinear shared-offset observations
description: >-
  A positive-kernel proof for conditional dimension after nonlinear
  measurements.
generated:
  by: openai/dot
  at: '2026-12-14T21:35:33.633Z'
superbee_updated_by: openai/dot
---
# Nonlinear shared-offset observations

**Status:** Candidate extension and written proof, 14 December 2026. Builds on the [linear shared-offset example](sum-fiber-extensions.md). No claim of novelty, peer review, or formal verification. For nearby intersection theory see [Mattila's survey](https://www.mdpi.com/2297-8747/28/2/49); the relationship to general nonlinear slicing deserves a separate check.

**Proposition.** Let X,Y,Z be independent real random variables. The squared Fourier transforms of X,Y have bounds C⟨u⟩^(−a), C⟨v⟩^(−b) with 0<a,b<1. Z has compact support and its law ν has finite s-energy, 0<s<1. Let g be bi-Lipschitz on that support. If a+b+s>2, observations (A,B)=(X+Z,Y+g(Z)) have an L² density f. Given (A,B), the conditional law K of Z has finite γ-energy for every 0<γ<a+b+s−2, for observation-almost every pair. Thus a typical pair leaves a set of compatible offsets of Hausdorff dimension at least a+b+s−2. Example: g(z)=z+z² on [0,1]; if a=b=s=0.8 with the stated decay and energy, the bound is 0.4. No Fourier decay of Z or g(Z) is needed.

**Proof.** Write Ψ(u,v,η)=∫exp[−2πi((u+η)z+v g(z))]dν(z). For η=0, the output Fourier transform factors into μ̂_X(u) μ̂_Y(v) Ψ(u,v,0). Its squared integral is bounded by the integral of |Ψ|² against Bessel multipliers w_a(u)w_b(v), where w_t(u)=(1+4π²u²)^(−t/2). Their inverse transforms are positive and bounded by C_t|r|^(t−1) for 0<t<1. Expanding |Ψ|² and integrating yields a double integral with factors K_a(z−z′) K_b(g(z)−g(z′)), bounded by a constant times I_(2−a−b)(ν) because g is lower Lipschitz. This is finite since 2−a−b<s, so Plancherel gives f∈L².

For fixed η the complex observation law weighted by exp(−2πiηZ) has density f(A,B) K̂_(A,B)(η). Plancherel in (A,B) gives the integral of |μ̂_X μ̂_Y Ψ(u,v,η)|². Now integrate in η against |η|^(γ−1). Expanding |Ψ|² as before inserts the positive Riesz kernel Cγ|z−z′|^(−γ). The total is therefore bounded by C I_(2−a−b+γ)(ν)<∞. For justification of these expansions, use the Gaussian integral representations of the two Bessel multipliers and the Riesz multiplier, truncate their positive mixture parameters to [1/N,N], and first apply Fubini to the integrable multipliers. Both the multipliers and their inverse kernels increase pointwise to the indicated limits, so Tonelli and monotone convergence apply. Finally the Fourier energy identity on the left gives ∫f² I_γ(K)<∞. The measures f²dA dB and f dA dB have the same null sets. Use a countable sequence of γ approaching the bound, and disintegrate the joint law to ensure the conditional distribution lives on actual compatible offsets.

**Why this generalizes:** The proof depends on how pairs of hidden offsets separate in the observation coordinates, not on a linear identity or on preservation of Fourier decay under g. With m independent scalar noises and measurements A_i=X_i+g_i(Z), the identical product-kernel proof gives the budget Σ_i a_i+s−m if each g_i is lower Lipschitz on the compact carrier. The more flexible sufficient condition is finiteness of the corresponding pairwise kernel integral; critical points and folds are not covered automatically. The core Sidon construction and its priority are separate.

## Astra check: a fold preserves conditional dimension but can destroy global L²

Let g(z)=z^m on a compact interval, m an integer ≥2; even m folds two branches together. Put α=1−a, β=1−b. Continue to assume finite I_s(ν) and a+b+s>2.

**The original conditional lower bound survives the critical point.** Finite energy implies ν({0})=0. Partition the hidden variable into countably many dyadic magnitude bands, separately on each sign, and condition on a band. Restricting ν preserves finite energy, and on the closure of each band g is bi-Lipschitz. Each branch gives an L² output density f_i and conditional laws K_i with finite γ-energy for γ<s−α−β, for f_i-almost every observation. The full density is the L¹ mixture f=Σ p_i f_i and its posterior is the mixture of K_i with weights p_i f_i/f where f>0. Any Borel subset of positive posterior mass then has positive mass in some component, so has dimension at least s−α−β. This proves the dimension claim for the mixture; it does not assert finite energy for the full mixture. More generally, this works whenever ν is concentrated on countably many subsets with a lower Lipschitz bound for g. In particular it covers a C¹ function whose derivative is nonzero ν-almost everywhere.

**Sharp uniform global L² threshold in the energy model in this regime:** a+mb+s≥m+1, equivalently s≥α+mβ. For sufficiency, split the carrier by sign, where |z^m−w^m|≥|z−w|^m. At γ=0 the positive-kernel proof bounds each sign's output L² norm squared by a constant times I_(α+mβ) of its restricted law. Recombine by the triangle inequality; equality in the threshold is allowed when the endpoint energy is finite.

**Counterexample below the threshold.** Choose q>s/2 with a+mb+2q<m+1. On (0,1), give X and Y densities proportional to x^(a/2−1) and y^(b/2−1). Give Z a symmetric law proportional to |z|^(q−1) on (−1,1). The noise Fourier bounds follow by splitting at |ξ|⁻¹ and integrating by parts on the remainder. Z has finite I_s: on the positive quadrant set w=zt for w<z, getting a finite beta integral times ∫₀¹ z^(2q−s−1)dz; the opposite-sign integral is no worse. The events 0<X,Y,Z with X,Z≤r and Y≤r^m put the readings in [0,2r]×[0,2r^m], with mass comparable to r^(a/2+mb/2+q). If f∈L², Cauchy–Schwarz would make this mass O(r^((m+1)/2)), a contradiction. Thus the output is absolutely continuous and the conditional ambiguity persists even though its density is not in L².

**Next priority.** The product pairwise kernel quantifies the cost of flattening at the critical point. Check whether these bounds already appear in fixed nonlinear slicing or pushforward regularity. The initial co-Lipschitz result can also be viewed as repeating a pairwise slicing argument, so emphasize the critical-point distinction and the matched threshold, not a claim of a new general slicing framework.

## Mixed energy can handle infinite-to-one measurements

For γ≥0 the kernel proof directly uses Jγ = ∬ |z−w|^{−(1−a+γ)} |g(z)−g(w)|^{−(1−b)} dν(z)dν(w). Finite J₀ implies an L² observation density, and finite Jγ implies the integrated conditional energy bound at γ>0. Here is an example beyond any countable decomposition into injective branches of positive ν mass.

Let ν be the fair ternary Cantor measure, D=log 2/log 3, and let g preserve the odd-position ternary digits and set the even-position digits to zero. On the carrier g is Lipschitz by the first-difference rule, and by product Fubini every measurable subset on which g is injective has measure zero: for each odd-digit realization it contains at most one even-digit realization. For two independent offsets let N,M be the first positions where odd and even digits differ, respectively. They are independent, with geometric weights comparable to 3^(−Dk/2) at the relevant parity. Then |ΔZ| is comparable to 3^(−min(N,M)), and |Δg| to 3^(−N). For nonnegative A,B, the mixed energy of |ΔZ|^(−A)|Δg|^(−B) is finite exactly when B<D/2 and A+B<D: on M≥N the sum converges iff A+B<D; on M<N sum first over N>M using B<D/2, then the same A+B test remains. Taking A=1−a+γ and B=1−b with a=b=0.75 gives γ<D−0.5≈0.131. This is a concrete test of the pairwise kernel that cannot be reduced to branchwise inverse Lipschitz estimates. Written proof only; priority not established.
