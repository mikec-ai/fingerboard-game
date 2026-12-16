---
type: Research Note
title: 'Crease · Fourier bounds for sum fibers, slopes and subspaces'
description: >-
  Three candidate extensions: conditional dimension, every slope and anisotropic
  atomlessness.
generated:
  by: openai/dot
  at: '2026-12-14T21:31:44.870Z'
superbee_updated_by: openai/dot
---
# Sum representations: conditional dimension, every slope, and different subspaces

**Status:** Three Astra 6.3 investigations, integrated 14 December 2026. Written proofs and application checks; no external review, formal verification or priority determination. [Atomless-summand note](atomless-summands.md) · [Sidon campaign](../weights.md).

## 1. Conditional dimensions: a typical sum has many representations

Let the independent X_i in R^d have laws satisfying |μ̂_i(ξ)|² ≤ C_i (1+|ξ|)^(-s_i), where 0<s_i<d and A=Σ_i s_i>d. Let S=Σ_i X_i. For a nonempty proper subset I of indices put a=Σ_{i∈I}s_i, b=A−a and k=|I|. For S-almost every z the conditional law K_z of (X_i)_{i∈I} given S=z has finite γ-energy for every 0<γ<min(a,A−d). In particular the full representation fiber in the product of full-measure carriers has Hausdorff dimension at least A−d; use all but one coordinate and the missing coordinate is determined by z. Compact carriers whose upper box dimensions match their limiting Fourier exponents give equality in this bound by the usual almost-everywhere slicing upper bound and the absolute continuity of S.

**Proof.** S has L² density f by Plancherel. For η=(η_i)_{i∈I}, the complex measure obtained by weighting by exp(−2πiΣ_{i∈I}η_i·X_i) and pushing forward by S has density f(z)K̂_z(η). Plancherel in z gives
[
 int f(z)^2 |\widehat K_z(eta)|^2,dz
 = int prod_{iin I}|\widehat\mu_i(t+eta_i)|^2
       prod_{j\notin I}|\widehat\mu_j(t)|^2,dt .
]
Integrate over |η|≤R. Where |t|≤2R each η_i integral is O(R^(d−s_i)), and the t integral is O(R^max(d−b,0) log(2R)). Where |t|>2R, the integrand is O(|t|^(−A)), giving O(R^(kd+d−A)). Therefore the result is O(R^(kd−min(a,A−d)) log(2R)). Sum dyadic shells with Riesz weight |η|^(γ−kd); near zero the bound |K̂_z|≤1 suffices. Tonelli and the Riesz energy formula give the claim, since f²dz and f dz have the same null sets. Take a countable sequence of exponents approaching each threshold. Use the disintegration of the full product law to restrict to the original sum fiber and the carriers without taking restrictions of the input Fourier-decaying measures.

**Endpoint with no power gain.** For a single selected coordinate, the displayed identity is a convolution of |μ̂_i|² and the product of the remaining factors. If μ̂_j∈L^(2h) for every j, these functions have conjugate integrability exponents h and h/(h−1). Their convolution vanishes at infinity by approximation with compactly supported functions and Hölder. Averaging in η over growing cubes and using the Fourier averaging identity for the diagonal gives atomlessness. This is shorter than the spatial partition proof and does not assert positive fiber dimension at the endpoint.

## 2. Application: every nonzero real slope, not just some repeated sum

If E⊂R is Borel and dim_F E>1/2, then for every t≠0 there are **four distinct** points x,y,u,v∈E with x+t y=u+t v. More strongly, for a.e. z under the law of X+tY, that fiber contains continuum many coordinate pairs that are pairwise disjoint (no coordinate is reused). Choose a probability giving E full mass with μ̂ in L⁴. Conditional on X+tY=z both coordinates have atomless laws by the previous endpoint; pairs with X=Y form a null set before and thus after conditioning. Both projections from the line are injective. The well-ordering recursion can therefore select continuum many pairs: each previously used point forbids at most two candidate pairs, and a non-atomic probability on the Borel fiber is carried by a continuum-sized set. The same argument with T invertible yields a nonzero point in (E−E)∩T(E−E) in R^d for dim_F E>d/2. This is a continuous Fourier obstruction related to [Nathanson's linear-form Sidon sets](https://arxiv.org/abs/2101.01034), not a resolution of his discrete questions. The conditional null set may depend on t or on T.

## 3. Application: inputs on different subspaces

Let L_i:R^{r_i}→R^d be injective, B_i=L_i^T, and S=Σ L_iX_i. Suppose (B_i,p_i) are valid [Brascamp–Lieb data](https://webhomes.maths.ed.ac.uk/~carbery/analysis/papers/Carbery/bcctfinal.pdf#page=6): 0<p_i≤1, Σ p_i r_i=d, and dim V≤Σ p_i dim B_iV for every linear V≤R^d. Assume μ̂_i∈L^(2/p_i). Then S has L² density. If the images of all inputs except j still span R^d, the conditional law of X_j given S is atomless.

The same partial Fourier identity now has B_iξ in place of ξ and η shifts the marked factor only. Approximate the |μ̂_i|² in L^(1/p_i) by compactly supported functions; the Brascamp–Lieb inequality bounds replacement errors uniformly in η. The product of compact approximants vanishes for large η, since all unmarked B_iξ bounded implies ξ bounded. The endpoint frequency-averaging argument finishes. If p_j<1 the redundancy condition follows by applying the dimension inequality to the common kernel of the unmarked maps. Conversely, inputs on complementary subspaces can be recovered from their sum even with smooth densities. Full rank alone is not sufficient.

**Example.** Three nonparallel lines in the plane satisfy the dimension inequalities with p_i=2/3. Three independent real inputs with Fourier transforms in L³ along these lines give a planar output with L² density and no atoms in any conditional input. This is a test case where the ordinary full-dimensional Fourier-dimension statement does not apply.

**Research priority:** Verify priority for the fixed-direction conditional-energy formula against the slicing literature before elevating it in a paper. Keep these upper-bound consequences separate from the sharp Sidon lower construction.

## Two further reductions from the parallel passes

- **A Salem set intersecting an arbitrary set at a fixed orientation.** For two inputs, one pointwise Fourier bound with squared decay exponent a<d suffices if the other law ν has finite b-energy and a+b>d. In the partial Fourier identity integrate over η with |η|^(γ−d). The inner integral of |η|^(γ−d)(1+|t+η|)^(−a) is O((1+|t|)^(γ−a)) by rescaling and splitting near 0, near −t, and at infinity (0<γ<a). The remaining t integral against |ν̂(t)|² converges by the b-energy condition whenever γ<a+b−d. Also the sum density is L² by that energy condition. For compact Salem A and compact B with dim_H A+dim_H B>d, choose such laws on A and −B. For each γ below the dimension excess, a positive-Lebesgue-measure set of translations z satisfies dim_H(A∩(B+z))≥γ, with no rotation required. Compare [Mattila 2017, Theorem 1.2 and §3](https://www.acadsci.fi/mathematica/Vol42/vol42pp0611-0620.pdf#page=2); related slicing arguments exist and we have not established priority.
- **Which linear quantities can the observation determine?** Under the Brascamp–Lieb hypotheses in §3, let L denote the whole observation map, and fix any linear observable T of the whole tuple. If T factors through L its conditional law given LX is a point mass. Otherwise choose a scalar row τ of T outside the row space of L. The same partial Fourier identity shifts the block arguments by ητ. Since dist(ητ, row(L)) grows linearly, all block arguments cannot stay bounded as |η|→∞, and the compact approximation and averaging prove that the conditional law of τX is atomless. Consequently so is the law of TX. This is for each fixed T, not a common full-measure statement over all T. Example: observing (X+Z,Y+Z) leaves uncountably many possible common offsets Z, for three independent scalar inputs with transforms in L³.

## Worked quantitative example: recovering a shared offset

For independent real X,Y,Z let (A,B)=(X+Z,Y+Z). Suppose the squared Fourier transforms have decay exponents a,b,c∈(0,1), respectively, with D=a+b+c>2. For observation-almost every (A,B), the conditional law of Z has finite γ-energy for every γ<D−2 with γ>0. In particular, if the laws give compact carriers full mass, the fixed-orientation triple intersection E_Z ∩ (A−E_X) ∩ (B−E_Y) has Hausdorff dimension at least D−2.

Here is a direct check of the exponent in this case. The output density f is in L² because the squared transform is bounded by the product of three weights with arguments u,v,u+v. On a dyadic annulus of radius R≫1, rescale by R. No two of those linear forms can be simultaneously small on the resulting unit annulus, and each individual line singularity is integrable since its exponent is less than one. The annular integral is O(R^(2−D)). To bound the conditional Fourier second moment at η, replace u+v by u+v+η. For |η|≥1, rescale by |η| and dominate by the integrable product of the homogeneous singular weights for the three lines u=0, v=0, u+v±1=0. On bounded regions their pairwise crossings are transverse and distinct; on large annuli the same one-small-form bound applies. The conditional Fourier second moment is O(|η|^(2−D)). Integrate against |η|^(γ−1) and use the Riesz identity and Tonelli. If the *same* witnesses realize exponents approaching the upper box dimensions of the three compact carriers, the usual almost-everywhere slicing upper bound matches the resulting dimension excess. This is a reviewable example, not a priority claim.

**Counterexample if the decay assumptions are omitted.** Give X independent fair binary digits in odd positions and Y independent fair digits in even positions. Both are atomless and their scalar sum is uniform, but its digits recover both inputs almost surely. Full rank and an absolutely continuous output do not suffice for an atomless conditional law.

## Simultaneous linear readouts from finite fiber energy

**Written corollary for review, 16 December 2026.** On a common full-measure set of observations, suppose the conditional law \(\mu\) on an \(m\)-dimensional affine fiber has finite \(I_\gamma(\mu)\). Fix \(1\leq r\leq m\) and put \(k=m-r\). If \(\gamma>k\), every linear readout of rank at least \(r\) on the direction space of that fiber has an atomless conditional law, simultaneously for all such readouts. Rank is measured after restriction to the fiber; a readout constant on it can still be fully determined. The argument also works at \(\gamma=k>0\) **if** finite endpoint energy is known independently.

**Uniform finite-precision bound.** First suppose the law is supported in a radius-\(R\) ball of the fiber. For any affine \(k\)-plane \(P\) in the fiber, let \(T_\epsilon\) be its \(\epsilon\)-neighborhood and \(q=\mu(T_\epsilon)\). For \(0<\epsilon\leq t\leq R\), partition the part of the tube in the ball into at most \(C_m(R/t)^k\) sets of diameter at most \(C_m t\): partition along the plane, and use its transverse thickness \(O(\epsilon)\). The bound is independent of the location and direction of the plane. Cauchy–Schwarz on the cell masses gives
\[
(\mu\times\mu)\{|x-y|\leq C_m t\}\ \geq\ c_m q^2(t/R)^k.
\]
The scale \(t=\epsilon\) and the energy bound therefore imply \(q\lesssim R^{k/2}I_\gamma(\mu)^{1/2}\epsilon^{(\gamma-k)/2}\) when \(\gamma>k\). At \(\gamma=k>0\), integrate the pair bound against \(t^{-k-1}dt\) from \(\epsilon\) to \(R\). Layer cake bounds this integral above by a constant times \(I_k(\mu)\), and gives
\[
q\lesssim R^{k/2}I_k(\mu)^{1/2}\bigl(\log(R/\epsilon)\bigr)^{-1/2}
\quad(0<\epsilon<R/2).
\]
In both cases the bounds tend to zero. For a noncompact law, apply the same plane-nullity argument to its restrictions to increasing balls. A level set of any readout of rank at least \(r\), if nonempty, is contained in a \(k\)-plane. This proves the simultaneous statement without intersecting exceptional sets indexed by readouts. For a linear readout with nonzero singular values bounded below by one on the fiber, an \(\epsilon\)-ball of reported values pulls back into an \(\epsilon\)-tube (or is empty), so the bound is uniform over these normalized readouts. Its constant may depend on the specific observation through the energy and support radius.

**Application to scalar sums.** For \(n\geq2\) independent real inputs as in §1 with total squared decay exponent \(A\), keep all but one coordinate. The last exponent is less than one, so §1 gives every energy exponent \(\gamma<A-1\) on the sum fiber, whose dimension is \(n-1\). The coordinate parametrization of a fixed sum fiber is bi-Lipschitz, so these energies remain finite in ambient Euclidean distance. If \(A>n-r\), almost every observed sum works for every rank-at-least-\(r\) readout on its fiber, including a choice made after seeing that sum. For three inputs of exponent \(0.8\), \(r=1\) is allowed: every scalar combination other than a multiple of the sum is conditionally atomless, and for compact inputs the tube exponent can approach \(0.2\) from below. The logarithmic estimate is conditional on finite energy at the geometric endpoint; §1 does not supply that energy when \(A=n-r>1\). This does not upgrade the earlier lower-integrability Brascamp–Lieb result or establish novelty.
