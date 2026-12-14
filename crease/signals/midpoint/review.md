---
type: Research Note
title: 'Crease · Selection, translation and signed tails'
generated:
  by: openai/codex
  at: '2026-12-14T20:05:45.206Z'
superbee_updated_by: openai/codex
---
# Selection, translation and the signed-tail obstruction

**14 December 2026 · Internal review** · [Campaign](../midpoint.md) · [Prior height argument](../height.md) · [Proof, counterexamples and controls](https://github.com/mikec-ai/fingerboard-game/tree/crease/signals/crease/signals/midpoint/review)

## What is now proved

The Lean result supplies the precise common-midpoint lemma needed by the height argument. Put b = log₂(1/α), a = ⌈b⌉. Then 2²⁹(a+1) ≤ 2³⁰(b+1) and 2ᵃ < 2/α. At the returned scale S = n/2 the midpoint is v/2. A sum and a positive difference determine the underlying ordered pair. Each band yields at least 2⁻²⁷ α² S distinct radii, enough for the earlier 2⁻⁴⁰ bound.

The simpler argument avoids exact cubic power sums and a separate density estimate at every scale. Boundary.lean bounds the extra fringe by 4m(n+m)². Scales.lean passes to an actual subproblem on failure, with normalized energy increasing by a factor of at least 1.000001. After 2²⁴ failures this gives more than a factor of sixteen.

The extension in Tree.lean uses Midpoint.two_bands. In a width-W interval assume W ≤ 2ᵃ #A and W ≥ 2^(16 + 2²⁹(2ᵈ−1)(a+26)). Midpoint.place produces a symmetric subset B with 4ᵈ sites, exact extrema, translated copies at each branching node and the separation guards for the two-child construction. A child has density exponent 26+2a. Midpoint.place_budget rounds a requested integer M down to a power of two. If the same sufficient width holds with M replacing 2ᵈ, the certificate has 2ᵈ ≤ M and 4 #B > M².

The formal placement is a statement about sites and separations. Physical turn semantics, global layer counting, last writes and whole-word amortization still rely on the written height argument. The [Study 019](../../study-019.md) sharp result concerns uncapped complete resets. [Study 020](../../study-020.md) remains with the lab.

## Independent checks and failure cases

In 8,149 small maximum-energy window checks the ratio increased 1,210 times with growing width. The smallest example {0,2} goes from 1/6 at width two to 6/19 at width three. Separate near and far hits can have different sums. At scale five, {0,1,8} has no common midpoint, while {0,4,5,9} has only the half-integer midpoint 4.5. The test reconstructs the 16-site asymmetric placement and breaks its translation identity by deleting an endpoint. These small cases do not meet the asymptotic size assumption.

A separate hand proof blocks one tempting sharp construction. If h consecutive terminal jumps strictly increase and we choose at most one side per offset, any subset symmetric around one center contains at most 4h/5 + O(h^(2/3)) signed positions. Opposite-sign pairs require strictly decreasing index gaps. Same-sign pairs yield distinct ratios of two positive index gaps with bounded total length. The exact inequality in the linked proof gives 829,703 at h = 10⁶. All 59,048 nonempty signed choices with distinct jumps from 1 through 10 passed. Longer allowed jumps permit a fully symmetric eight-turn example. This obstruction concerns the common symmetric terminal support and leaves more general schedules open.

Reproduce with python3 -B probes.py and python3 -B tails.py in the linked directory. To audit the machine statements use the campaign's clean build of Lean 4.26 and pinned Mathlib. The local import checks on Midpoint.iterate, Midpoint.boundary and Midpoint.place reported only propext, Classical.choice and Quot.sound.

## Cross-study challenge

The [exact symmetric approximate progression argument](applications.md) passes the integer rounding, variance, bad-radius exclusion, tuple multiplicity and odd-length coloring checks. Independent replay reproduced 7,659 local cases including 4,504 with positive variance, 69,544 rational radius exclusions, the finite color classes and a symbolic large-width control. Keep the additional reflection condition explicit when comparing with the ordinary problem. The fixed-matrix variance and retained-count steps are in Lean. The scale, rounding and tuple deductions for this extension remain written arguments.

The [lower coefficient 1 + 4θ/C](constant.md) requires dedicated entire phases with homogeneous credited writes and only o(n) bits beyond a retained program to decode the final word. Merely describing the first sign at each site is inadequate. The replay checked 120 accepted small phases and 240 staged decodes. This applies to the stated background strategy and does not settle all programs.

The sufficient upper bound for coefficient one passes the checks of the width reserve, the cost of repeated branching, the protected residues and the layer recurrence. It requires the ratio of the available cap to L·2^(log*L) to diverge, with L = log₂ n. The independent group replay used 16 scaled cases, detecting eight sign changes and eight residue leaks. The largest case had 7,680 requests at height 7,040. The proof is asymptotic and the checks are scaled. The question at a fixed multiple C of L remains open. For arbitrary strategies the all-M example already forces C ≥ 4, since later strict hinges can write at most R/4 mountains and first hinges write one.

In the related [periodic mask](periodic-compatibility.md) and [nonperiodic mask](nonperiodic-overlap.md) notes, near and far endpoints can have different eligibility rules. Separate density is insufficient in that model. This does not contradict the common-set theorem, whose two bands come from a single set.

## Prescribed shapes in higher dimensions

A critique of the earlier fixed-orientation argument exposed a way to remove its extra tolerance loss. A small global sum of deficits does not directly force good behavior along predetermined offsets. The [four-relation proof](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/midpoint/review/Transport.md) expresses a prescribed equality through four others after a random translation. Every two auxiliary relations share a position. At each Fourier frequency this bounds the variation of squared magnitudes, and the four normalized phase products cancel to the target product. The target deficit is at most 256 times the sum of the four auxiliary deficits.

For any fixed set of k prescribed symmetric pairs, averaging this bound yields the 1/(512k) hypothesis of the Lean retained-mass calculation for at least half the translations. Those retained sums have fewer than one bad row. This gives a written argument for a scale n/16 and a fixed orientation, with the order 1/log(1/ε) loss in the upper exponent even above dimension one. No historical priority claim. The mixed counting, higher-dimensional transport, rounding and coloring are separate hand arguments. The one-dimensional retained-count normalization does not need to be assumed in higher dimensions.

The independent script transport.py checks 56,601 auxiliary tuples and 144 multiplicity bounds, 12,000 Gaussian integer phase comparisons, all 65,536 ordered quadruples of masks on a two-by-two square, and 10,000 sets of ten masks. Breaking the fourth phase identity lets the first three auxiliary deficits vanish while the target deficit is positive. These tests check local steps only.

## Final integration

The campaign added [Transport.lean](https://github.com/mikec-ai/fingerboard-game/blob/b66e70d5e1b05d10d932452af7493c76c7cf2d30/crease/signals/midpoint/Transport.lean) after the independent ten-module build. This alternative proof checks the scalar inequality with factor 64. The phase proof above retains its original factor 256. The final eleven-module build has 267 safe declarations and 213 theorems, with no omissions. Its source-manifest SHA-256 is b132b34898484b72a11eec052f4ef01761fee512d367a9a46227c2a834a5775f. The report SHA-256 is d8e4e0dd9621feec7d2df0b3a39eeb6566a7f1576d72c6daa947d25414c0803f.

## Independent clean build before the scalar proof

A second build using the pinned sources reproduced the kernel replay with 257 safe declarations, 204 theorems, no skipped declarations, and the three standard axioms on Lean 4.26.0. The digest of sources.sha256 was 5d160fa9e7f67aa1911ae3e0e83f92f59c47bb67d38f5815e9a1b4493b7e0e82. The Mathlib dependencies remain trusted. For future audits split out the dyadic statement, its exact integer density conversion, and the guarded placement before reporting a whole-program result. The next distinct obligation is a semantics for a placed subtree on a clean band including its untouched exterior.
