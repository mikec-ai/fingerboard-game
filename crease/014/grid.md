---
type: Project Plan
title: Study 014 · Quadratic grid construction
generated:
  by: openai/codex
  at: '2026-12-14T05:03:21.853Z'
superbee_updated_by: openai/codex
---
# The quadratic grid construction

[Study 014](../study-014.md) · [Checkpoint traversal](slots.md) · [Geometric primitive](finite-lean.md) · [Exposure and ties](review.md) · [Independent transcript checker](grid-audit.md) · [Manuscript pp. 8–10](https://github.com/mikec-ai/fingerboard-game/blob/df9d6f7/crease/construction/note.tex)

**Claim under the stated rules.** Take a uniform or alternating target at the first n positive integers of an infinite strip. Move an entire world half at each integer hinge. Write only through crossings. Carry a preexisting tangent rigidly, never opening or rewriting it. Preserve the last sign through a free complete reset and forbid any exterior write. Then Θ(log² n) turns suffice and are necessary. The result also holds after cutting at 0 and n+1. The lower bounds are from 013 and the finite bridge in 014. The construction below is a hand argument. The treatment of tangencies deserves independent review before transferring the theorem to other definitions.

## Work backwards

Record residue classes the planned suffix already corrects. In addition **every site the suffix touches ends correct**, even after its record is dropped. A singleton correction works on any incoming ink. To add sources to a suffix, require every newly wrong write to be corrected by that suffix. A desired new site then either survives or gets the correct last write later.

Let P be a period. If c and c−d are known modulo P, gain c+d by a prepended turn sequence, for 0<d<P. More generally gain a list at once if the gaps of d from zero are positive and nondecreasing. Split centers c+kP into the two index parities. In each parity cover the usable centers from the two ends by overlapping dyadic blocks, each the largest power of two fitting the count. For a block with last center B the distance preparation writes only c modulo P. The sweep folds left at B+d for each stop, with rising sense M. It writes V on the known source at each center minus d and M on the target on the right. All overlapping blocks agree. See natural_packing and the sign argument in 014/finite-lean.

Normalize c to [0,P). Use full cells 1≤k≤H=floor((n+1−P−c)/P). A target in 1..n requires −1≤k≤H+1. Save missing right arms at indices −1,0,H+1 as final individual corrections. This includes H<1. Each s-stop batch costs ≤4(a+1)+7s with a=max(2,ceil(log₂ n)). A single gain can reflect any x through c, using d=(c−x) mod P, or doing nothing at zero.

## Store powers in separated slots

Use the depth-five schedule in [slots](slots.md), giving K=1+5(ceil((a−1)^(1/5))−1) slots, ≤5(a−1) doublings and a−2 creations in total. Let L=2K+1, R=2(8K+4)²+1, J=LR. At each l=a,…,2 set S=2^l and P=JS. Maintain the grid of every multiple of S plus both representatives ±X(i,e) modulo P for each active slot i of exponent e, where X(i,e)=iR2^a+2^e. At the start slot 1 holds 0. The grid and the two initial aliases each cover at most one site. Save those individually.

To double x=X(i,e) into y=X(j,e+1) reflect 2x−y, a known grid point, in x. At the end of a chain reflect y in zero to get −y. Also, whenever x+y is divisible by S, reflect known x in zS to gain y by solving 2z=(x+y)/S modulo J. This is possible since J is odd.

At level l the top exponent is l−2. Put c=P/4. The perturbation of the top is S/4. Select its sign so x+c is divisible by S. Thus both c and −c can be gained. Next use all distances 0<d<P congruent to c modulo S. The first gap is smaller than S, all later gaps equal S. The sources are exactly the grid modulo P and the gains are its P/2 translate. The grid now has spacing w=S/2.

For every retained signed x, require the stop (c−x) modulo P. This gains P/2−x. Because both signs are retained, the two lifts of each signed alias are now covered. Halve P and S and drop the top. At the end ±c in the last round are ±J modulo 4J, giving J modulo 2J. With all evens known, each odd y follows via reflection of J through an even center. This costs at most J additional single gains.

## Why the second sweep exists

Measure in units w. Retained perturbations have size at most 1/4. The ideal ranks ±i2^(a−l) are distinct modulo L, so the ideal positions are 2R apart or more. The axis is at least R/2 from any ideal slot because L is odd. The first mandatory gap is at least R/2−1/4, each later one at least 2R−1/2. All exceed (8K+4)². Half-integer stops have grid sources and are safe fillers.

If the previous gap is g, advance to the first half-integer with positive gap G≥g, so G<g+1. Let s=ceil(G). The remaining distance D to this mandatory stop exceeds (8K+4)²−(8K+1)≥s² as long as g<8K. Put q=floor(D/s)≥s. Write D=qs+r+f with integer 0≤r<s and 0≤f<1. Take q−r gaps of size s and r of size s+1. Add f to the final gap. This reaches the stop by nondecreasing gaps with all fillers on the half-integers. The new gap is less than g+4, closing the induction for at most 2(K−1) mandatory stops.

There are at most 2J fillers. The complete cost is O((a+J)a+a(J+K)) = O(a²), since J=O(a^(3/5)). Turning the even world hinges with opposite sense gives the pleat. The actual code tries smaller odd R and up to four paths for the second batch. Any failure throws away that candidate before execution. The large guaranteed R always permits one path. This minimizes neither moves nor leading constant.

## Tests and challenge

Run sh crease/construction/verify.sh and GRID_WIDE=1 node crease/construction/grid.audit.mjs. The small forced-width tests exercise the arithmetic and singleton fallback. The larger forced-width transcript exercises the actual long sweeps. See [the large audit](grid-audit.md) for independent coverage. Study the [ordered layers at ties](review.md) before promoting the result to any wording of “all layers” that counts previously bent tips as fresh requirements. The [binary scheme](discovery.md) avoids contact completely and retains a log log n overhead.
