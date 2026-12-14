---
type: Project Plan
title: Study 017 · Can unrelated progressions evade the strict obstruction?
generated:
  by: openai/codex
  at: '2026-12-14T14:44:43.515Z'
superbee_updated_by: openai/codex
---
# Can unrelated progressions evade the strict obstruction?

[Study 017](../study-017.md) · [Earlier rank obstruction](../016/alternate.md)

Source 2776b5b, whole-side infinite line, last sign wins, complete resets, no old tip at any hinge. Use symmetry to work with all mountains. Study the entire touched support of a correct suffix, including forgotten sites. Try to remove the common-period assumption of the earlier bound by forcing small affine relations from dense local coincidences, then challenge the propagation rule against small legal phases. The target is a lower bound above quadratic or a necessary condition on every possible quadratic plan. No external priority or physical claim.

## Study result

A proposed quadratic construction now makes a general superquadratic obstruction an unsuitable target unless a defect appears in that construction. The lower result instead shows how much organization an arbitrary successful quadratic schedule must maintain. It works even with contact. It does not assume a regular grid or any number of common or unrelated progressions.

[Companion cube test](transfer.md) · [Earlier rank obstruction](../016/alternate.md)

**Local statement.** Put X equal to all sites touched by the remaining suffix and consider a phase of k turns prepended to it. Let h be the first actual bend and b=2h. Every later bend y to its right has its simultaneously bent mirror b−y with the opposite sign. Write p(y) for the V member of this pair. These points are distinct and belong to X. Let R(t) count ordered pairs in X of difference t.

For any positive integers r,L, there are at most

    r · sum(binomial(k,j), 1≤j≤L)

exceptions among these y to the following conclusion. The point p=p(y) has at least L witnesses

    2u+c−d=b,     p in {c,d},     u,c,d in X all distinct,
    R(c−d)≥r,

with distinct u. In at least ceil(L/4) witnesses the distance from p to u, or from p to b−u with the same choice throughout, decreases by factors of at least two.

**Proof.** Recursively split [h,n+1] at the earliest interior bend x. The interval was straight until then. Take the shorter child as light, breaking ties consistently. Every subsequent bend y in that open child has a simultaneous bend z=2x−y on the opposite side, with opposite sign. Write v,w for the V and M members of {y,z}. If x receives V take (c,d)=(b−w,v). If x receives M take (c,d)=(v,b−w). Both choices give c−d=b−2p(x), and the pairs resulting from the q_x light child sites are disjoint. Their entries and u=p(x) are distinct by injectivity on the right half.

The number of tree vertices reached using fewer than L light edges is bounded by the binomial sum, by adding the binary path counts over lengths 0 through k−1. A vertex with fewer than L light edges whose parent x has q_x≥r can be charged to itself if it never takes an edge failing this test. Otherwise charge it to the parent of the first light edge with q_x<r. Each receiving vertex has fewer than L ordinary light edges in its path, and receives at most itself and r−1 descendants. This proves the exception bound. Among L qualifying ancestors retain one side of y and one choice of whether x and y receive equal signs. At least a quarter remain. For successive retained ancestors x,x′, the light child of x′ containing y has length at most |x−x′|. Hence |x′−y|≤|x−y|/2, giving the stated scales.

**Consequence.** Let m=ceil(log₂ n), fix C>0, 0<ε<1 and 0<η<1. For any correct program of at most C m² turns, at least a 1−ε fraction of dyadic U in [2^(m/3),2^(2m/3)] must have a suffix X with U≤|X|<4U and a single prepended phase gaining Ω(U) previously untouched sites b−p whose partners p each satisfy the test with Ω(m) separated distances and r=ceil(|X|^η). All these incidences use the same b. Constants depend on C,ε,η. This is a statement about some suffix during growth through a range, separate from a statement about every suffix touching a given number.

To see this, the backwards interval from the first suffix touching at least U to the first touching at least 4U starts with fewer than 2U sites. A phase can at most double coverage plus one by the opposite-sign pairing. Intervals overlap at most twice since even and odd exponents separately give disjoint intervals. Thus at least the claimed fraction have cost at most Am, A=max(1,8C/ε). Short phases of fewer than m/8 turns each together account for at most Am·2^(m/8) sites by doubling. At most 8A phases are longer, so one gains at least U/(8A) new sites. Apart from h each has a distinct partner p. Set L=floor(λm) for λ>0 small enough that λ log₂(eA/λ)<(1−η)/4. Then the exception bound is O(U^η·2^(m(1−η)/4))=o(U) by the standard estimate sum(binomial(k,j),0≤j≤L)≤(eAm/L)^L for k≤Am. The material geometry and this counting proof are in crease/strict/lower.tex.

## Reproduction and negative controls

Run node --test crease/strict/lower.test.mjs. This enumerates algebraic witnesses directly from the V set, without building the proof's light-edge tree. Three 2,047-site dyadic histories exercise both moving sides and signs. A repeated stop causing contact still satisfies the additive bound. On 4,095 sites, r=1,L=5 forces at least two scales for 462 points and the direct test finds 2,047. A 7,085-site carrier with paired Fibonacci gaps gives 314 V partners, all passing the three tests (r,L)=(1,2),(2,2),(1,3). Both the coordinate replay and the ordered stack oracle are checked. These tests verify finite instances and do not establish asymptotics.

A long progression has abundant repeated differences and large cubes. Yet the set {4,8,…,1024} fails the relation even at r=L=1 for b=1026 by residues. At b=1024 more than 200 points pass even at r=64 and L=4. The shared axis matters.

The attempt at a universal rigidity theorem for unrelated progressions ran into propagation of the phase origin across unrelated strides. A repeated relation modulo the period of one family need not constrain the shift of another. The counting theorem above instead forces alignments in the actual set of sites without assuming any period. The unresolved geometric question is whether these relations can yield sharp constant bounds for schedules whose support comes from irrational rotations.

## Contribution to the upper construction

The lead proposed using a contracting sequence at Fibonacci scales with two turns per block, initially gaps 7F_j and 3F_j. Searching the golden ratio ring for a simpler bounded invariant gave **2F_j followed by F_(j+1)**, decreasing j by two at each block. Write f=F_j,g=F_(j+1), j≥3. At entry the older tips have relative distances in {0,f,g,2g,f+2g}. Since f<g<2f none is on the first hinge. The absolute-difference update and new tip give a subset of {0,2f,f,2f−g,2g−2f,2g−f}, avoiding g. The second update gives {0,2f−g,g−f,2g−2f,g}, exactly the entry envelope at j−2. Ending at i leaves maximum distance at most F_(i+1). Every signed sum of the gaps has golden-ratio residue norm at most φ^(3−i) by summing the geometric series of individual errors. The lead owns the compiler, signs, coverage, guards, complete cost and main proofs. The local tip identity alone does not certify these other parts.
