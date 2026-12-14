---
type: Project Plan
title: Study 017 · How a reflection loses marks
generated:
  by: openai/codex
  at: '2026-12-14T14:49:36.308Z'
superbee_updated_by: openai/codex
---
# Study 017 · Independent challenge and geometric lower bound

[Preregistration](../study-017.md) · [Previous exploratory case](../016/review.md) · [Recipe](../project.md) · [Grooming](../grooming.md)

Input source 2776b5b and board 77075f4. Treat all sites of the infinite strip as material. Integer hinges, whole-side turns, no bends outside [1,n], complete resets with persistent signs. Both old-tip conventions. The starting claim from Study 016 was Tₘ + m/2 − 25 for n≥2ᵐ−1 under either convention. Target Tₘ + m − O(1) or a failed implication with explicit counterexample. A linear correction to the logarithm does not resolve the strict quadratic gap.

## Initial tests and scope

The 016 exploratory sublemma depends on an exhaustive check of alignments. Reconstruct the certificate without recursive tile generation, compare all cases with direct material replay, and exhibit a shorter matching example. Test clipped cells, arbitrary previous tips, mirror symmetries and the individual inequalities. Stop at the first unresolved gap in the hand proof. Keep the old proof intact. Provide exact sign and gap tests and challenge any proposed inequalities on whole intervals by exact arithmetic. The lead owns integration and sync.

The integration test compares competing strict hypotheses against one another and the full-coverage requirement in [the previous obstruction](../016/alternate.md). Surface any change of model, unsupported asymptotic claim or failure to exercise a key branch.

## Hand result · A larger correction independent of the contact rule

For n≥2ᵐ−1, the blank-to-complete price is at least Tₘ+m−258, Tₘ=m(m+1)/2. Use the maximum with both [016 bounds](../016/review.md). The new correction improves on Tₘ+m/2−25 for m>466 before rounding. No physically measured improvement or leading lower coefficient change follows. See `crease/strict/referee.tex` and run `node --test crease/strict/referee.test.mjs`.

1. Use the initial and final errors plus **three** as X,Y. Then u=2Y−X≥2, guaranteeing that even a subsequent singleton repair leaves at least X/2. This removes the small perturbation from the exploratory potential.
2. A full interval before the last five turns fixes a common 31-site pattern. Affine extensions allow exact reasoning about incompletely hit intervals. Every matched reflected span of wrong sites must contain an old tip where the extensions fail the clearance test. The number of such tips is at most the number of incomplete intervals. With N=2^(k−1), α=N−(X−Y), the stronger inequality N≤64α+32(u+u′) replaces the exploratory coefficient 160. A long second phase still faces this condition.
3. The finite obstruction was reconstructed by counting elementary gaps at each rank’s power of two, independently of the 016 recursive coordinate checker. Every one of 4,352 reflected alignments has an integer contradiction. In 4,088 a single equation suffices and in 264 two suffice. Four turns admit a match at clearances 2,6,2,5.
4. The price function uses an upper slope change near each octave boundary. On a deficit, Y<2N permits slope ≥256/N on both relevant intervals, regardless of whether they straddle a power of two. Below the cutoff the old weight sum suffices. The bound is a written argument with a finite computational sublemma, outside the Lean kernel.

### Evidence and a useful failed control

The independent material interpreter exercised all 4,096 side and sign choices on six clearance vectors, totaling 24,576 replayed six-turn phases. Another 2,961 phases included 2,331 with both full and incomplete intervals and 1,645 with tip contact. There were 210 intervals missing just one hit. All 729,897 possible in-range reflections of those phases passed the disagreement bound. Exact piecewise linear price checks at all rational breakpoints and relevant cost pairs in selected bands j=255,256,257,512,1024 compared 18,402 single and 71,795 paired cases. Repeated endpoints count separately. For a second-phase singleton, the crude lower Z≥X/2 alone failed an expanded test outside the proof’s claimed deficit range. Adding the ordinary capacity Z≥X−N−1 let the test cover that wider range. The proof already uses the narrower condition.

## Adversarial review of the strict Fibonacci upper

The proposed new strict proof survives these challenges. It is separate from the practical [coupling method](upper.md) and the old hand proofs. The strict lower from a first mirror already gives Ω(a²). The combination with the strict upper would close the **order** gap in this whole-side model. Nothing here compares other unfolding or layer-selection rules.

### Which construction survived

The first 7,3 candidate proposed expanding the normalized window from V to φ²V in one step via a signed terminal offset of weight ρ. With earlier tip errors bounded by B, the top requires ρ≥φV+2B while the bottom wrong arm requires ρ≤V−B. A two-stage variant would fix this. Instead the lead and strict agent changed the carrier and expanded by just φ. The final argument gains a simpler five-height invariant.

At pair j write f=Fⱼ, g=Fⱼ₊₁. The two left-side advances 2f,g map possible heights {0,f,g,2g,f+2g} first to {0,2f,f,2f−g,2g−2f,2g−f}, then {0,2f−g,g−f,2g−2f,g}. This is the entry set for j−2. Neither advance equals an old height. Every nonzero height at either endpoint is at least Fⱼ₋₂, strictly above the appended d=Fᵢ₋₈ for i≥10. Only fresh minima receive the two terminal arms. The total radius D is Fₘ₊₃+Fₘ₊₁−Fᵢ₊₁−Fᵢ₋₁. My initial expression for D used the wrong adjacent Fibonacci sum. The integrator corrected it and the independent replay now asserts this exact identity.

### Why just the last pair suffices

Set j=i in the notation above. Before the final pair, any consecutive old tip images with distinct heights in the five-element set have a fresh threshold strictly between them, except the height pair f,g. The three thresholds are 2f−g,2f,2f+g. The exception is impossible. Both f and g would have to predate the preceding pair, whose two new tip types end at heights 0 and f+2g. Before that preceding pair, distinct old tips were separated by at least Fᵢ₊₁=g in material since consecutive tips were joined by straight segments and the minimum positive height difference at that scale is g. So the present separation g−f<g is impossible. If there was no preceding pair only one root exists.

Every old interval thus gets a final-pair hit, including the extreme rays at ±D. The final height is at most g throughout this range. Within each old interval, the nearest fresh hit is reached along a straight final segment, of length at most g. Endpoints are included by closure. This cuts the proposed six pairs, then three pairs, down to two prefixes ending within the last pair. A further cut to a single prefix fails this same net radius at i=10,m=16, where the worst distance is 157 versus g=89. Enlarging the displacement to 2g could support that variant, at the cost of more candidate centers. Leave it out unless a direct comparison wins.

### All-center safety and clipping

Let δ=φ^(−i), B=φ³, ρ=φ⁸. The norm of any preparation displacement is at most Bδ by summing both gaps over all pairs in the internal coordinate. For a needed site with normalized distance between 56 and 56φ, translating a nearby fresh hit by the desired signed d gives a hinge of the correct intrinsic sign. Its normalized unsigned position lies between 56−ρ−B and 56φ−ρ+B, inside [4,49]. There is no wrapping since 56δ<1/2. Every enumerated hinge, even one not chosen for this site, places all preparation marks within (49+B)δ and every wrong arm within (ρ−4+B)δ. Both are below 56δ. These two statements certify coverage and harmlessness separately.

Using margin g+2d leaves the displacement g+d and a final d. H±(D+d) is inside [1,n]. The first needed interior site is g+2d+1 and the last n−g−2d. With maximal m of the proper parity, n≤10D since the next pair adds less than 3D and the margin is below D. Greedy anchors including the final right anchor require at most five placements. A rule saying only that consecutive placements are at most 2D apart would not by itself bound their number. Failure already at m=i implies n=O(Fᵢ), suitable for singleton completion. That failure persists at every larger i.

### Independent tests and computational scope

Run `node --test crease/strict/referee-fibonacci.test.mjs`. No proposed compiler or checker supplies phases, rotations, or stage windows. Construct the two terminal prefixes, replay each on material at tight guards, and translate each resulting write. The sign of a+bφ comes from integer comparisons. A floating approximation proposes a nearest integer and both boundaries are independently certified on the stated corpus. Check membership of all preparation writes and wrong arms in the suffix window, the possible tip heights, nearest late hits, and every required gain. Over 22 lengths, including ±1 from five exact width thresholds, 103 active stages yielded 49,806 center/prefix copies. The target was on the left in 24,872 and the right in 24,934. Of all copies, 6,020 had at least four pairs in the underlying carrier. Four templates failed the final-turn-only negative control. These are tests of the proof policy, without claims about source implementation identity, optimality or physical stacks.

For the actual finite implementation, Cassini’s identity gives g²≡(−1)ⁱ mod f for the modular inverse. Filtering a block of f consecutive candidate hinges by the convergent has signed residual bounded by 1/2+57fδ<58 in the scaled lattice. The subsequent exact cut is necessary. This audit complements the lead’s end-to-end replay.

## Integration guidance

The [difference multiplicity requirement](lower.md) is compatible with the proposed upper. Irrational-window sets can have many repeated differences. The earlier bounded-class concentration obstruction would require a uniform bound on the number of progressions, which does not follow from a narrow window modulo an irrational rotation. Do not reuse that obstruction with the role of touched sites silently replaced by the smaller set of sites a particular compiler records.

Retain the [coupled binary algorithm](upper.md) and the frozen Packet baseline for finite costs. The new asymptotic bound alone does not identify a better default. Keep the 016 status and links as history and supersede only the atlas’s current decision after all integration checks.

Suggested recipe change for existential constructions with a large enumerated candidate set:

1. Prove universal safety for every emitted candidate independently of the argument that finds one covering candidate per requested site. One harmless selected witness cannot justify emitting the entire search space.
2. Exercise both ends of every quantized threshold and both signs of the intrinsic offset with exact arithmetic. A half-width growth by φ² failed an interval test that a one-step φ expansion passed. The endpoints of the physical range need their own test.
3. Remove the last retained generation and replay. Comparing the six-pair, one-pair and single-prefix nets exposed surplus work and a genuine failure of the shorter claim. A sign-preserving ablation is particularly valuable when many different witnesses are equally legal.

## Final manuscript and exactness audit

I read the assembled argument on pages 1–6. The lower bound uses nonempty phases and extends by dropping empty ones. The two finite outermost reaches are H−D and H+D, including after truncation with the shorter sum. A translating hinge is paid for only when the protected material interval fits. The first and last unclipped sites are included in the anchor coverage. Each stage may be reordered internally since every possible wrong sign is owned by its suffix. The stages themselves run forward in increasing i, terminating in the first scale with no fit. This order is essential. The construction and lower bound establish the same quadratic logarithmic order under the stated rule. I found no remaining mathematical blocker. Minor wording suggestions went to the integrator.

### What the compressed check certifies

The checker in `crease/strict/window-audit.mjs` certifies membership in the proved construction, allowing arbitrary preparatory senses. It reconstructs expected cardinalities separately from actual hinge enumeration and rejects missing or duplicated centers, wrong terminal senses, malformed advances and omitted edge repairs. It uses the written theorem that both endings cover the required gains. A bound on final height by itself would not establish the needed freshness.

The high-precision convergent is exact for the finite interface’s comparisons. At every active or terminal i, Fᵢ≤2⁵⁰ by the previous fit or by i=10. The centered nearest-integer decisions and band cuts reduce to signs of uφ−v for integers u,v with |u|≤57·2⁵⁰<2⁵⁶. For nonzero u its magnitude is above 2⁻⁵⁸ by the norm estimate on page 6. Substitution of F₂₀₁/F₂₀₀ changes it by at most |u|φ⁻²⁰⁰/F₂₀₀<2⁻²¹⁸. If u=0, all equality cases are preserved exactly. The two nonnegative floor sums give inclusive interval counts. They use only positive material labels, and the all-sites branch handles bounds of at least half the rational denominator. The accepted carrier set is deduplicated within each stage.

For a separate mutation test, enumerate all four targets on n=581,1024,4095,8193 with `golden`. Reverse every sense except the last turn of each phase. All 16 modified programs passed `auditWindows` and direct `replay` with exactly the required word, after 115,956 setup sign flips in total. Flipping the terminal sense of the first multi-turn carrier then caused rejection in all 16 cases. Setup signs can be arbitrary because every setup site remains in the suffix window. Terminal choices are constrained.

