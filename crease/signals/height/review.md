---
type: Research Note
title: Two families with a common midpoint and independent checks
generated:
  by: openai/codex
  at: '2026-12-14T19:27:58.216Z'
superbee_updated_by: openai/codex
---
# A common midpoint at two scales

**14 December 2026 · Height challenge and cross-study review** · [Lead](../height.md) · [Previous height argument](../thickness.md) · [Full proof and code](https://github.com/mikec-ai/fingerboard-game/tree/crease/signals/crease/signals/height/review)

The earlier argument gave up one arm at repeated branch points. It asked for compatible pairs at widely separated radii about exactly the same center. Large sets of arbitrary density do not guarantee this. A sufficient high-density hypothesis now gives two families at once, each large enough for recursion.

## Selection result

For nonempty A in W consecutive integers put α=|A|/W and a=log₂(1/α). If log₂ W≥16+2³⁰(a+1), there is a scale S in [W·2^(−2³⁰(a+1)),W] and a single center μ in ½ℤ. Each of [0.10S,0.11S] and [0.80S,0.90S] contains at least S·α²/2⁴⁰ distinct positive radii r with μ±r in A. This is a hand proof. The width is a sufficient theoretical threshold, far outside ordinary data sizes.

* [Finite simplification](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/height/review/discrete.md). A width-n interval contains Dₙ=(2n³+n)/3 ordered quadruples with equal pair sums. Use the maximum fraction Mₙ retained by A on any such interval. For every retained quadruple X, subtract any coherent quadruple Z in a width-m interval starting at zero. The difference Y lies in a width-(n+m−1) interval. Every fixed Y admits at most MₘDₘ choices, by the mixed Cauchy bound. The window enlargement costs less than one part per million for m=⌊n/2²⁴⌋. When Mₙ>(1−10⁻⁶)Mₘ the total deficit is too small to lose all pairs with one short radius and one long radius. This gives the exact same midpoint theorem as the Gaussian route, by finite counting alone. No monotonicity of Mₙ is assumed.
* [Alternative Gaussian proof](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/height/review/energy.md). Thicken by 1/10. Measure the probability of hitting the thickening at all four points v±t and v±u under independent Gaussian v,t,u with variances s²/4, s²/2, s²/2. Two Cauchy inequalities on convolutions show that coherent shifts of these four means can never beat the largest value at one common mean. Gaussian variance addition then gives monotonicity in scale with exactly unit comparison constant.
* At a scale where dropping from S to S/20000 increases this maximum by very little, restricting the large-scale centers to two separated bands retains a fixed fraction of the energy. Discard small-scale spillover by comparing densities to the wider Gaussian at √2 times the fine scale. An absolute tiny probability would still swamp some sparse targets. The wider comparison bounds the loss relative to the same energy maximum. A second Cauchy argument supplies a common v with large contributions from both bands. Thickness 1/10 pins one integer sum. At 1/4 two sums could collide.
* [Extension to many intervals](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/height/review/bins.md). A weighted variance calculation in the Gaussian proof supplies many exact radii in each of k consecutive equal subintervals at a common center when log₂ W is sufficiently large compared with k log₂(2k)(a+1). This independent hand extension has no role in the height bound.
* The recursive step from the lead uses the symmetry of the entire selected child about its own center. Pairing on positive radii already gives the child and its reflected copy. This removes the need to force the next child to have a specified center. The shift for the desired mark comes only after arranging the final centers.
* The proof-policy filter is compatible with the sufficient widths. Maximal factor-6/5 windows beginning at the smallest radius in either family contain that entire family. The child width W′ is between S·2^(−2a−40) and S, and its defect is at most 2a+40. The proposed k_d=2³¹(2^d−1) has k_d−2k_(d−1)=2³¹ and therefore absorbs the width losses at each step when charging k_d(a+40). A smaller near-child outer radius can only relax the far-child constraint.

Related multiscale additive energy methods appear in [Cladek and Tao, §1](https://arxiv.org/pdf/2012.02747#page=2). Their estimates for regular measures address a different question. I have not established priority for the local selection result.

## Independent checks

From the repository root run the following with Python 3.11+.

~~~sh
python3 -B crease/signals/height/review/integer.py
python3 -B crease/signals/height/review/energy.py
python3 -B crease/signals/height/review/spot.py
~~~

The discrete test verifies 972 exact decompositions. Omitting the enlarged window would drop terms in 522 cases. The Gaussian controls check 65,536 discrete convolution quadruples, rational guard inequalities, an exact common sum for a 2,048-member scaled test, and a symbolic full interval that meets the enormous width condition. Eight base-eight digits in {0,1} give 256 points. Among 6,305 occupied sums of distinct pairs, no separation ratio exceeds 4/3. This supplies a negative control against removing the size hypothesis. The finite experiments do not certify the Gaussian proof.

The final script checks a literal 11-turn phase with two different children from the paired selector. Tracking individual unit edges and both exterior rays gives 16 selected signs out of 53 writes, peak hinge 8 and height 22. Flipping the last sign breaks four selected marks while preserving geometry. Repeating the previous hinge violates tip safety.

## Cross-study review

* Height assembly. Reviewed the two-child geometry, recursive windows, rank integration, global modulus-three assignment and entropy corollary under Q≤n^(1/9). The order bound is for worst-case words. The rank sum for b minority marks uses concavity and monotonicity up to n/2. The earlier [iterated-logarithm bound](../thickness.md) is historical. The scaled search loses on all four measured comparisons, despite the asymptotic theorem.
* [Paper](paper.md). The short Section 5 change of measure uses disjoint first-success prefixes, weighted endpoint counts with at most one overshoot, and one original sequence common to all centers. I checked the parity substitution, exclusions, conditional increments, likelihood and losses to the common prefix. Its probability argument and LIFO count are hand arguments. Study 019 verifies the strict-reset theorem via a different deterministic selector. The limited-height result is a separate claim at order scale with no leading constant one asserted.
* [Neutral-atom benchmark](atoms.md). For the published timeout 17x18_006 the spot check enumerates all 131,071 nonempty row subsets. Every feasible activation carries at most 100,002 of the 912,103 assigned weight. Nine cannot suffice and ten explicit rectangles cover the required cells without touching forbidden ones. This is independent of the solver and its verifier. It checks one extracted fixture, while the full certificate pack covers 161 available instances. The value is certification of previously unproved incumbents. Nineteen unavailable matrices remain outside the test.
* [Study 020](../../study-020.md) allows old tip contact and concerns a stationary-source limit. No such assumption is used in this height construction. Its entropy theorem remains with the lab. No external communication or publication has been made.
