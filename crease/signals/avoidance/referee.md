---
type: Research Note
title: Crease · Independent challenge to pattern avoidance
generated:
  by: openai/codex
  at: '2026-12-14T20:52:18.416Z'
superbee_updated_by: openai/codex
---
[Campaign](../avoidance.md) · [Frozen manuscript and tests](https://github.com/mikec-ai/fingerboard-game/tree/ac0a34773e340bb55be7884f1283c1a7d54a0640/crease/signals/validation/problem) · [Earlier study](../validation/problem.md)

## Independent review of the fixed-tolerance transfer

At ac0a347 I found no blocking error in the deterministic proof of equality of suprema. [Equation (1.1)](https://arxiv.org/pdf/1910.10074#page=2) allows equality. [Question 4.2](https://arxiv.org/pdf/1910.10074#page=12) asks for a Borel Fourier supremum. Unbounded avoiders are handled by countable stability of Hausdorff dimension after the Fourier upper bound. A fixed base for each positive exponent below the extremum already suffices. Attaining the supremum in one construction is a stronger claim.

Two boundary details matter. At the two-center radius, use two points of the set with bilateral accumulation, so each closed contact can be approached from inside. In the rotation step, use the cluster argument only if **used** children lie on both sides of the cut. Otherwise undo a common translation. The witness on the target's side stays inside even after overshooting because the ε-window radius exceeds the maximum witness displacement. These steps require neither an order of assignments nor distinct witnesses. A finite asymmetric pattern specifies positive dilations. Its reflection is an additional constraint.

## A test with two ways to fail

The independent Python checker challenge.py optimizes over inverse scales by evaluating crossings of lines xᵢu − pᵢ. For assigned intervals of common width w the minimum error at u is half the positive part of their line range minus wu, with subtraction before halving. It visits every rotation, reusing identical translated configurations. The three sources include a threshold triple, an asymmetric triple, and overlapping windows for 0,1,3,5,7. Across 88,160 shifts the respective minimum errors using multiple children were 95/504, 67/176 and 195/196. All exceed the required enlarged tolerances.

Add 1/6 to each of 0,1,3,39,40,42,126,127,129 then divide by 165. This source just avoids at 1/6. Digits 4,160,508 in base 23,760 survive. Dropping padding gives modulus 660 and shift 152 produces the exact progression 0,156,312. Keeping padding but using one-sided representatives 0,42,126 before offset and rescaling yields error 83/504, below 1/6. Preserve both regressions.

These are finite challenges. The Fourier argument uses [Shmerkin, Theorem 2.1](https://arxiv.org/pdf/1510.07596#page=5) and the real-frequency cutoff separately. No external review or priority determination is implied.

## Integration and scope

I checked the [prescribed coefficient argument](priority.md) against [Liang and Pramanik, Definition 1.1 and the question after Theorem 1.10](https://arxiv.org/pdf/2006.10941#page=9). The construction excludes every nonconstant solution of each prescribed convex equation, stronger than excluding tuples with distinct entries. Freeze the degree and alphabet before taking long words to absorb the possibly tiny minimum residual. Count residual vectors in the projection bound. A partial wrap changes the residual by at least the modulus times the least positive weight. The same reasoning fails for general mixed signs or arbitrary countable lists.

The independent convex.py check verified 68,920 nonzero projected residual vectors for t=1/2 and √2−1 using exact quadratic arithmetic. Six digits in base 1,355,207 survive all six rotation classes. Dropping padding to modulus 567,848 and shifting by 6,504 gives three unit intervals starting at 0, 6504, 15703. They admit the irrational average even though no midpoint crosses all three intervals. Modulus 570,543 with shift 9199 gives the exact progression 0, 9199, 18398.

The inspected Lean finite_transfer selects once, then for each qualifying missed window tuple gives the size bound, full-tree nonemptiness, and exclusion on every subtree in a fixed base. The general address induction allows variable bases. Compactness, Fourier decay and dimension require separate arguments. The [Fourier note](analysis.md) corrected the shared-shift example after review. Base-four digits 0,2 have a zero factor at frequencies 4^k. Frequencies 2·4^k give the positive product. For future reviews, expand the first factors of every infinite product used as a negative control.

## Single-arity obstruction

The [scope argument](scope.md) used base four and 15 independent samples with two endpoints. The refinement below changes both dimension values and uses only five samples. It also removes the separate triple by inserting points near the middle. The exact arity.py test checked 204,228 nonconstant label triples through block depth five by rotation classes. Five samples give net factor 59049/65536 and four give 6561/4096. The first version of the checker forced both outer hits inward, missing the example with labels 0,0,31. Allowing a common offset for the outer hits detects it and verifies equality at 0,0,32. The dimensional result rests on the proof.


**Claim.** There is a countable family of rational templates, each consisting of exactly seven disjoint open intervals of equal length, for which the supremum of Hausdorff dimensions of avoiding sets is **1/5**, and the supremum of Fourier dimensions of Borel avoiding sets is **log 2 / log 33**. Both values are attained. All templates have outer span one and a uniform positive gap between three of their windows. The widths have no positive lower bound.

This combines the embedding and sampling argument in the scope study with a different Cantor set and a one-frequency test. The proof below uses [Shmerkin's random measure theorem](https://arxiv.org/pdf/1510.07596#page=5) for the Fourier lower bound. It does not require the proposed general equality theorem or the earlier dimension formula for approximate triples.

## Definitions

A copy uses the same map t ↦ a+bt with b>0 for every window. A set avoids a template when no copy has a point of the set in every open window. Closure preserves avoidance, since each window is open. For x<y<z define
$$
h(x,y,z)=\frac{\min(y-x,z-y)}{z-x}.
$$

Let C be the base-32 Cantor set with digits 0 and 31. Take **all** ordered lists of seven disjoint open windows (lᵢ,rᵢ) of common positive width w with rational endpoints, l₁=0 and r₇=1, satisfying both conditions below.

1. Some interior index i has lᵢ−r₁ ≥ 1/32 and l₇−rᵢ ≥ 1/32.
2. C avoids the template.

This specifies a countable family. Avoidance by C can equivalently be tested against every tuple of finite-stage endpoints by density, without asserting that an infinite search terminates. Clearing denominators after translating the centers converts any one template into a seven-point integer pattern with its own tolerance. No common tolerance is imposed.

For every rational 0<w<1/64 the windows starting at j(1−w)/6, j=0,…,6, belong to the family. The two indicated gaps using j=3 equal (1−3w)/2. Any hits have span greater than 1−2w and consecutive gaps less than (1−w)/6+w in template coordinates. In C, any finite subset of positive span has a consecutive gap at least 30/32 of its span, by taking the smallest common construction interval. This proves the width assertion.

## Two geometric facts

**Triple bound.** For q=32 or 33, the end Cantor set of ratio 1/q has h ≤ 1/(q−1) for every triple. At the first split in a unit parent one gap is at most 1/q and the other at least (q−2)/q. Its dimension is d_q = log 2 / log q by the separated self-similar set formula.

Conversely any set whose triples satisfy this bound has Hausdorff dimension at most d_q. It suffices to consider a compact set by closure and bounded restriction, since a strict violation persists under small perturbations. Normalize a positive-length hull to [0,1]. Its endpoints force every point into the two end intervals of length 1/(q−1). Let x and z be the actual left and right hull lengths and G=1−x−z. Since G is the larger gap, the triples with the neighboring extremes imply (q−2)max(x,z) ≤ G, also valid for zero lengths. Hence x+z ≤ 2/q. Concavity gives
$$
x^{d_q}+z^{d_q}\le 2((x+z)/2)^{d_q}\le 1.
$$
Repeating on the two hulls, retaining isolated points as singletons, gives covers of vanishing mesh and bounded total d_q-cost.

**Embedding.** Take any seven distinct points of an avoider normalized to an increasing list X with endpoints 0,1 and some point in (1/32,31/32). Then a+bX ⊂ C for some a,a+b in C with b ≥ 30/32.

For rational w decreasing to zero put the two outer windows at (0,w),(1−w,1). Put a rational open interval of width w around each interior point of w/2+(1−w)X. For small w these are disjoint with the required two gaps. The avoider hits an affine copy, so the second condition defining the family must fail. Thus C hits a copy. Rescale the smallest common construction interval of those hits to [0,1], preserving membership in C. Write the rescaled hits as a_w+b_w tᵢ where each tᵢ lies in its template window. Two children occur, so 30/32 ≤ b_w ≤ 1/(1−2w) and a_w is bounded. Pass to a convergent subsequence and use closedness of C.

It follows that the Hausdorff supremum is d₃₂. C supplies the lower bound. From any avoider remove the points having a neighborhood with countable intersection with the avoider. These removed points form a countable set by the rational interval basis. If a remaining triple has h>1/31, insert four more distinct points sufficiently near the middle from the same avoider. The embedding sends this triple into C, contradicting the triple bound. The upper bound now follows on the remainder and hence on the original set. This step permits a single arity throughout.

## Fourier lower bound

Take the successive levels n=1,2,… with base Mₙ=33^(n+1). In units of one child, use the 2^n integers with n base-33 digits from {0,32}, leading zeros allowed. In each parent independently translate this set modulo Mₙ by a uniform integer. The closed children occupy intervals [d,d+1] before division by the base.

For any three distinct limit points take the first level where their addresses split. If both wrap classes are used, the two clusters each have diameter at most 33^n and the span is at least Mₙ−33^n = 32·33^n. Two points lie in one cluster, so h≤1/32. Otherwise undo a common translation. The first differing base-33 digit inside the block places the points in two end intervals of a smaller common parent. This again gives h≤1/32, including endpoints. Every forbidden template requires a triple with h>1/32, so every realization avoids the family.

Each digit has inclusion probability 2^n/Mₙ, the retained count is deterministic and node choices are independent. The next log base is negligible compared with the cumulative log base, and the cumulative log count divided by the cumulative log base tends to d₃₃. [Shmerkin, Theorem 2.1](https://arxiv.org/pdf/1510.07596#page=5) gives integer Fourier decay at all exponents below d₃₃ on one event by a countable intersection. The projected equal-split measure is nonatomic since each point meets at most two cells of a level and their masses vanish. Multiply it by a nonnegative smooth interior cutoff with positive integral and normalize. For a real frequency m+u with m integral and 0≤u<1, expand the cutoff times exp(−2πiux) periodically. Its Fourier coefficients are O((1+|j|)^(−3)) uniformly in u. The bound 1+|m+u| ≤ 2(1+|m−j|)(1+|j|) yields the same decay at real frequencies. The triple bound gives the matching Hausdorff upper bound d₃₃ for this realization.

## Fourier upper bound

Suppose an avoiding set gives full mass to a probability with Fourier decay O((1+|ξ|)^(−s/2)) for some s>d₃₃. A smooth nonnegative compact cutoff of positive mass and normalization preserve decay by convolution with a rapidly decreasing function. Its compact support is contained in the closure of the avoider. By the Fourier energy bound that support has Hausdorff dimension at least s. The triple bound gives a triple with h>1/32. Normalize its endpoints to 0 and 1 and localize again by a smooth cutoff inside (1/32,31/32) positive near the middle point. The resulting probability ν has the same decay exponent and is nonatomic by finite positive-order energy. Five independent samples from ν and the two fixed endpoints therefore embed into C almost surely by the embedding lemma.

Write Q=32², p=18/32, and F(t)=(18+15 cos(2πt))/32. Then F≥0 everywhere and F≥1 on C since cos(π/16)>14/15. Multiplication by Q preserves C modulo one. Uniformly for real a and b≥1/2,
$$
\int\prod_{j=0}^{n-1}F(Q^j(a+bx))\,d\nu(x)\lesssim p^n .
$$
In the Fourier expansion the zero selection contributes p^n. Group the other choices of digits 0,±1 by the largest nonzero index j. The frequency has magnitude at least b(1−1/(Q−1))Q^j. The sum of absolute coefficients of this group is at most p^(n−1−j)(33/32)^(j+1). Divide by p^n and sum using (11/6)32^(−s)<1. Indeed d₃₃>3/16 and (11/6)^16<32³.

For a small fixed η>0 approximate each of a and a+b in C within ηQ^(−n) by a level 2n+k left endpoint in C, taking 32^(−k) ≤ η. There are O_η(4^n) choices per endpoint and O_η(16^n) pairs. Keep pairs with difference b′≥1/2, which suffices since b≥30/32. Interpolating the two endpoints perturbs each image of a sample in [0,1] by at most ηQ^(−n). The corresponding product of F factors is at least 1/2, because the deficits are bounded by Lip(F)ηQ^(j−n) with sum less than 1/2. For any fixed approximate pair the integral bound and Markov's inequality give probability O(p^n) of this event for one sample. Independence and the union bound give probability O_η((16p^5)^n) that any pair succeeds for all five. This tends to zero, contradicting almost sure embeddability. The events use finite nets and require no measurable choice of the original embedding.

Four samples would give 16p^4>1. This only limits the estimate. It does not prove optimality of seven windows.

Run `python3 -B arity.py` for exact checks of the constants and finite examples. The dimension statements are written proofs.
