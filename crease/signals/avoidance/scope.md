---
type: Research Note
title: Why the uniform window width matters
generated:
  by: openai/codex
  at: '2026-12-14T20:47:55.845Z'
superbee_updated_by: openai/codex
---
# Window families and a sharp obstruction to removing the width hypothesis

14 December 2026 · [Campaign](../avoidance.md) · [Frozen triple theorem](../validation/problem.md)

Hand proofs for the avoidance campaign. The numerical dimension evaluations invoke the three-term theorem in the frozen manuscript `ac0a347`, StudyFSY.tex §6, and its Salem conclusion. The obstruction itself uses only the elementary estimates below. All copies use positive dilations and arbitrary translations. All windows are open. An avoider has no copy in which every window contains a point of the set. Points may repeat. Taking the closure preserves avoidance, even for an infinite family, since a violation uses only one template of open windows.

## Audit of the dichotomy

For a template T with windows (lᵢ,rᵢ) normalized by min lᵢ=0, max rᵢ=1, put u=min rᵢ and v=max lᵢ. The absence of a common open hit means u≤v. The largest nonnegative two-gap margin of an ordered triple of windows is exactly

    γ_T = maxᵢ max(0, min(lᵢ−u, v−rᵢ)).

For a positive value the two outer extremizers and the middle window are necessarily distinct. Use zero for an empty maximum. Put γ=inf_T γ_T.

Assume lengths are at least β>0. If any v−u≤β/2 then two points already suffice to hit T. Place them at u−η and v+η with 0<η<β/4, then transport to the proposed pair by an affine map. Every window has right end ≥u and left end ≤v. Missing both forces length ≤v−u+2η<β.

Otherwise v−u>β/2 throughout. If γ=0 and an avoider contains two bilateral accumulation points x<y belonging to it, send u,v to x,y. The dilation lies between y−x and 2(y−x)/β. Every transported closed window has distance at most 2(y−x)γ_T/β of x or y and has length ≥β(y−x). Fix one point of the set strictly on each side of x and y at distance <β(y−x)/3. Take γ_T small enough that the proximity bound is smaller than all four displacements. Every open window then contains at least one of the two witnesses at its nearer point. Indeed a missing window would have to lie between the witnesses, too short. Contradiction. The points of a subset of the line lacking arbitrarily close neighbors on a specified side are countable by disjoint neighboring intervals. Hence any avoider is countable.

If γ>0 no width hypothesis is needed for positivity. Every violation has three hits whose two consecutive gaps exceed γ times the full span of all hits. A binary end Cantor set of ratio b with b/(1−2b)<γ precludes these at the first split. The same obstruction forbids wrap in a cyclic digit test when each of two occupied pieces has diameter ≤2R and the span is ≥(A−2)R with 2/(A−2)<γ.

For the nonwrapped case the existing witness argument requires only that the transported window length be >2Hδ. Every closed window meeting a rounded representative within δ/4 then contains an original witness in its interior, because the witness pair straddles that hit and has separation ≤2Hδ. The length follows from β times the total hit span >2Hδ by increasing the separation constant. This even handles closed hits in the proposed copy. No assumption on the number of templates or windows per template enters. The packing power law from the same extraction applies on the positive branch.

## The explicit family without a width floor

Use the base-four Cantor set C with digits 0,3, equivalently the intersection of the successive two-end interval constructions with ratio 1/4. Its Hausdorff dimension is 1/2. At the first split of any three distinct points of C one consecutive gap is ≤1/4 and the other ≥1/2 in parent units. Thus C avoids the ordinary three-term progression with tolerance 1/6, since a violation needs gap ratio strictly greater than 1/2.

Fix a family of rational equal-width disjoint templates as follows.

1. Include that ordinary three-term template. In normalized form its windows are (0,1/7), (3/7,4/7), (6/7,1). Its margin is 2/7.
2. Include all rational normalized templates T of disjoint equal-width windows with γ_T≥1/4 that C avoids. In the elementary version allow all finite arities ≥3. In the bounded version use only arity 17 in this step.

These are countable families expressible entirely as ordinary finite pattern problems. For width w, subtract the smallest center from all centers and clear denominators by a common factor D. Take the resulting integer pattern and tolerance Dw/2. The translated and positively rescaled copies of this pattern with its tolerance are exactly those of the template. There is no claim about avoiding all these patterns at a single common tolerance relative to their diameters. A violation by C is witnessed already by finite-stage endpoints by density and openness. Thus “C avoids” is a precise countable test excluding any endpoint witnesses, without a claimed termination algorithm for that test.

For both families the Hausdorff supremum is 1/2. C avoids by construction and the added triple gives the upper bound by the frozen theorem at ε=1/6. The Fourier supremum is exactly log 2/log 5. For the lower bound call x<y<z balanced if

    min(y−x,z−y) > (z−x)/4.

Every forbidden template yields a balanced triple, because open hits give strict gaps and its span is at most one in template units. Having no balanced triple is precisely ordinary three-term avoidance at ε=1/4. The frozen Salem theorem at this tolerance gives the indicated Fourier lower bound. The following proofs establish the upper bound. In particular, neither family can have a positive uniform width floor, by the positive-margin equality theorem. Alternatively, the constructions of narrow templates in the proofs can be applied directly to a finite tuple which does not embed into C.

### Embedding lemma

In any compact avoiding set take a finite ordered tuple normalized to have endpoints 0 and 1 and containing a point t∈(1/4,3/4). For the bounded version require exactly 17 points. The tuple has an affine embedding a+bX⊂C with b≥1/3.

Indeed, for rational w↓0 choose the two outer windows (0,w),(1−w,1) and interior rational windows of width w containing the corresponding points of w/2+(1−w)X. For small w they are disjoint and the window for t gives margin >1/4. They are hit by the avoider after affine change of variables. Hence C must hit the template too. Pass to the smallest common construction interval for these C hits and normalize it to [0,1]. All hits still belong to C, with span ≥1/2 because both children occur. Write the normalized hits as a_w+b_w h_i, with h_i in the windows. Then 1/2≤b_w≤1/(1−2w), and a_w is bounded. A convergent subsequence yields the embedding, even with b≥1/2.

### Elementary proof with unrestricted arity

If a compact avoiding support contains a balanced triple x<y<z, take increasing finite nets in the support intersected with [x,z], including these three points, and normalize x,z to 0,1. By the lemma and compactness of the embedding parameters a subsequential limit embeds this whole compact portion into C.

No probability on C can have Fourier transform tending to zero. Under multiplication by 4ⁿ modulo one every pushforward misses the open middle half, yet decay would force every fixed nonzero integer Fourier coefficient of the pushforwards to tend to zero. Trigonometric polynomial approximation would give convergence to uniform measure, a contradiction.

Suppose a probability giving an avoider full mass has Fourier decay of positive exponent. A nonzero smooth compactly supported cutoff and normalization preserve the decay by convolution with a rapidly decreasing Fourier transform. Its compact support is contained in the closure of the avoider, hence avoids. If that support has a balanced triple, localize once more by a nonnegative smooth cutoff inside (x,z) positive near y. This has positive mass by the definition of support. Its support embeds into C and affine transport preserves decay, impossible. Thus the original compact cutoff support has no balanced triple. Its Hausdorff dimension is at most log 2/log 5, bounding the Fourier exponent. No restriction of a measure by a discontinuous indicator was used.

### Quantitative proof with at most 17 windows

Suppose the exponent s exceeds log 2/log 5, in the convention |μ̂(ξ)|≲(1+|ξ|)^(−s/2). By the same compact localization and Hausdorff bound there must be a balanced triple. Normalize its endpoints to 0,1. Apply a second smooth cutoff near the middle point inside (1/4,3/4), obtaining a probability ν with the same decay. It has no atoms by Fourier decay. For example the symmetric Cesàro average of exp(2πiξx)ν̂(ξ) tends both to the mass at x by dominated convergence and to zero by the bound. Draw 15 independent points from ν. Almost surely they and the two fixed endpoints are distinct. The embedding lemma gives parameters a,a+b∈C with b≥1/2 sending all samples into C.

For c=cos(2πt), set

    F(t) = 1 + c(1−c)/2 = 3/4 + cos(2πt)/2 − cos(4πt)/4.

It is nonnegative everywhere and ≥1 on C modulo one. Its constant coefficient is p=3/4 and the sum of absolute Fourier coefficients is 3/2. Uniformly for b≥1/3 and real a,

    ∫ ∏_{j=0}^{n−1} F(64ʲ(a+bx)) dν(x) ≲ pⁿ.

Expand the finite product. The all-zero term is pⁿ. Group the other terms by the highest index j with nonzero frequency digit. Digits have absolute value ≤2, hence the frequency magnitude is ≥b(1−2/63)64ʲ. The sum of absolute coefficients in the group is at most p^(n−1−j)(3/2)^(j+1). After decay and division by pⁿ this gives a convergent geometric sum with ratio 2·64^(−s/2)<1, since s>log 2/log 5>1/3.

Cover C by points in C within δ64^(−n) using level 3n+h endpoints for fixed h with 4^(−h)≤δ. There are O_δ(8ⁿ) choices. Approximate both a and a+b this way, hence at most O_δ(64ⁿ) pairs (a′,a′+b′), retaining b′≥1/3. Interpolation on [0,1] moves every image by at most δ64^(−n). Since multiplication by 64ʲ preserves C modulo one, each corresponding factor at the approximated parameters is at least 1−Lip(F)δ64^(j−n). Choose δ small and fixed so their product is ≥1/2 by summing the deficits. For any particular pair the integral bound and Markov's inequality put probability O(pⁿ) on this event for one sample. Independence and the union bound put probability O_δ((64p^15)ⁿ) on success for all 15 samples with any such pair. This tends to zero because 64(3/4)^15<1, contradicting almost sure embeddability.

The bounded-arity conclusion concerns arities 3 and 17 together. The proof does not require a choice of embedding parameters to be measurable, since the finite-net events have probability one and measurable definitions. The argument does not address one fixed arity of three windows or the least possible maximum arity.

## Direct width check

For rational 0<w<1/64 take the 17 intervals of width w starting at i(1−w)/16 for 0≤i≤16. The triple with indices 0,8,16 has margin (1−3w)/2>1/4. Any hits span more than 1−2w with consecutive gaps at most (1−w)/16+w, strictly less than half that span. Any nonconstant finite subset of C has a consecutive gap at least half its span, by the smallest common construction interval. Thus these templates really occur at arbitrarily small widths.

## Finite controls

Running `python3 checks.py` exhausts all normalized families of 2 through 5 distinct windows with endpoints on a grid of sixths and empty common interior. Direct triple enumeration and the two-extremizer formula agreed on 16,282 families, including 15,395 with zero margin and 3,475 with u=v. For the Fourier bound all 15,624 nonconstant choices of six digits in {−2,−1,0,1,2} obeyed the stated lower frequency bound. The final union factor is 14348907/16777216 at 15 samples and 4782969/4194304 at 14. Reducing to 14 samples fails this estimate. These tests check finite implications only.
