---
type: Project Plan
title: Study 014 · The cost of repairing interior clusters
generated:
  by: openai/codex
  at: '2026-12-14T04:50:59.373Z'
superbee_updated_by: openai/codex
---
# Study 014 · The cost of repairing interior clusters

[Study](../study-014.md) · [Independent paper audit](review.md) · [Small replay tests](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/construction/finite.test.mjs)

## Why a different construction matters

In [Cardinal et al., Theorem 1, p. 5](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=5), Step 1 after piling describes a width-eight stack M+VVV+M and five turns on the inner marks. Consider any spanning layer still straight in that stack. On this layer the first new hinge j in 2 through 6 identifies its neighbors j−1 and j+1 by reflection. Their immediate neighborhoods have opposite material orientations. At least one neighbor needs a fresh hit, so hitting it will hit both with opposite signs. Neither can be rewritten before the next reset. This already fails on a single layer. On finite material [0,8], moving the left part right with rising sense M about 2 and then 3 yields VMM???? from blank. Seven successive end folds about 1 through 7 give MMMMMMM on that isolated layer. The end-fold workaround spends one turn per site of width.

Here is a stronger obstruction to fixing the difficulty by adding phases or collateral bends. It applies to a **restricted stage architecture** defined below. It does not settle the unrestricted optimum. The argument extends to selective layers for a uniform target only. The powers of two in the paper motivate the hypotheses. We do not assume that every implementation must satisfy them.

## A phase with distant margins

Use the integer all-layer model of [the checker](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/construction/verify.mjs), either finite or with guarded infinite ends. A phase starts flat with any preexisting signs, pays k whole-side turns and resets to flat. Within it one site can be written at most once, since equal neighbor images remain equal under every subsequent whole-side map. The target is uniform or alternating. A blank or wrong sign counts as an error.

Take closed intervals with integer endpoints wholly inside the material, W = [a,b] inside I = [u,v], w = b−a and R = min(a−u,v−b). Let B be the number of wrong fresh writes strictly inside I. Count a write even if the sign there already agreed with the write.

**Lemma.** If R > w(2B+k+1), then at most B+1 good fresh writes occur in W.

1. On any one turn transverse crossings of the hinge in material order alternate direction. Tangencies never change sides. Integer reflections preserve parity, so every crossing on that turn has the same requested sign in either target. Good and wrong writes therefore alternate. There are at most 2B+k fresh writes strictly inside I in the phase. At every time the map of I is made of at most 2B+k+1 straight pieces of slope ±1 with integer breakpoints.
2. Consider the first hit in W. Without one the claim is immediate. Until that hit W is straight, so the turn writes once in W. After the turn all material is on one side of the hinge h. W projects within distance w of h. Each margin has length at least R and contains a straight subinterval of length at least w+1, by step 1 and integrality. Thus each reaches distance at least w+1 from h. By continuity pick one material point in each margin, both at projected distance w+1/2 from h. They have equal world coordinates.
3. These two half-integer points always have equal images under subsequent turns. Neither can land on an integer hinge. Between them, each later turn has equally many increasing and decreasing crossings, because its two ends begin on the same side. Exactly half the writes between those two points are wrong. Thus each later good write in W can be charged to a distinct wrong write strictly inside I. Add at most one from the first hit.

In particular, if I ends with at most E errors and R > w(2E+k+1), then W began with at most 2E+1 errors. At most E survive in I and every cured error needed a good fresh write, with B ≤ E. This statement permits arbitrary temporary errors, previous phases and activity outside I. Selecting layers could separate the paired points and invalidates step 3.

## Uniform extension to selective layers

The same lemma holds for a uniform target when a phase uses [some-layer simple turns](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6) that produce a genuine flat folding and keep each new bend until reset. At a common-angle turn the fresh signs in material order alternate, because the changes between moving and stationary panels alternate. See [the count argument](../013/blocks.md). Hence the same 2B+k bound holds.

Use the sites freshly creased during this phase as the signed pattern, leaving all older ink at unbent sites out of the pattern. Under the margin hypothesis, each margin contains a fresh-crease-free interval of length strictly greater than w. Cut a substrip enclosing W, with each cut in one of these long gaps and more than w from the nearest surviving crease toward W. One can cut arbitrarily close to the end of the gap farther from W, since the length inequality is strict. Restricting a flat folding to the substrip gives a flat folding of the surviving signed pattern. The cuts are an argument about existence, never operations in the program.

[Arkin et al., Theorem 3.5, pp. 7–10](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=10) allows reducing this pattern by end folds and crimps. Throughout the reduction both end gaps stay longer than w whenever any creases remain. An end fold drops an end gap only when the next gap is at least as long. A crimp of opposite signs replaces three successive gaps p,q,r with p+r−q when q≤min(p,r). Thus the new gap is at least max(p,r), and distances between surviving creases never increase. While at least two creases originally in W survive, their separation is at most w, so an end fold cannot remove either of them. Every good crease in W except possibly one therefore disappears in a crimp with a distinct bad crease in I. This gives the same B+1 bound, hence also the same restricted stage conclusions below.

**Corollary for infinite tails.** Any genuine flat folding of an infinite line with only finitely many bends has |#M−#V|≤1. Take W to span all of them. Cut both unbounded ends far enough away to make the first and last gaps longer than the entire span. The same reduction removes only opposite-sign pairs until at most one crease remains, proving the inequality in both directions. Equivalently apply the uniform lemma with either choice of requested sign and arbitrarily long untouched margins. This argument does not require a bound on turns. For a strict all-reset selective phase under the common-angle simple-turn interpretation the count concerns fresh bends alone, excluding preexisting ink from earlier phases. It recovers the stronger one-surplus-per-phase rule for uniform targets whenever the final folding is genuine. It does not apply to short finite ends or assert flat foldability of an abstract panel-color description.

For alternating targets a unit crimp can pair two correct signs. An isolated pair of positions with successive gaps 20,1,20 is reducible with signs M,V, but fails with signs M,M. This exception is the mechanism in [the selective construction](pleat.md).

## Iterating the lemma

Suppose a centered W of even width w contains at least b initial errors. Let K bound the length of every phase. Expand W symmetrically by w(2b+K+1)+1 on either side, then repeat using the new width each time. The width plus one grows by at most a factor F = 4b+2K+3 per expansion.

If t expansions fit inside a final error-free interval, t active phases cannot suffice when 2^t−1 < b. Indeed, start at the end on the largest interval. For each phase in reverse order, move to the next inner interval. The error bound evolves as E → 2E+1, from zero to at most 2^t−1. Every application uses E ≤ b. An active phase writes at least once strictly inside the enclosing interval of material. Skip phases that touch no such site, since they leave the observed errors unchanged. If there are fewer than t active phases the same contradiction holds. More generally, with e final errors the condition is (e+1)2^t−1 < b.

If **no wrong writes** are made anywhere in the enclosing interior during these phases, just one expansion suffices to show that at least b active phases are needed. Each contributes at most one good write in W.

## A restricted stage bound

Write n = 2^m−1 and take m sufficiently large. Consider programs with distinct, nonoverlapping groups of consecutive phases, one group per i from ceil(m/3) through floor(m/2). At stage i assume the following.

- There are at least 2^(m−i−1) material intervals of width 2^i with disjoint open interiors. No alignment condition is imposed.
- Each such interval starts this group with at least b = floor(i/2) errors in its closed central core of radius 2^b, and ends with every strictly interior site correct. A cluster at offsets 1, 2, 4, …, 2^b from the midpoint would suffice. The hypothesis only concerns the number of errors there. Interval boundaries can remain unresolved.

Then the cost is **Ω(m² log m)**, or **Ω(m³)** if all fresh writes strictly inside these intervals during their repair group must be correct.

For the proof we can assume at most m³ total paid turns, since any larger cost already suffices. A phase of length k makes at most 2^k−1 fresh writes. Each hinge splits each existing straight piece at most once, starting with a single affine piece. Across all phases of length less than m/4 there are fewer than m³·2^(m/4) fresh writes. This is smaller than 2^(m/2−1) for large m. Hence in each stage one can choose an interval whose open interior escapes every short phase.

For this interval the core has width 2^(b+1). Take K = m³ and t = floor(log₂ b). With F ≤ 4m³, the t expanded widths plus one are bounded by (2^(b+1)+1)(4m³)^t = 2^(b+O(log² m)), fitting strictly inside width 2^i. By the previous result, more than t active phases are required, each costing at least m/4. Sum across Ω(m) disjoint stages. If wrong writes are forbidden, replace t by the b-phase requirement. Even allowing up to b^α final residual errors for any fixed 0 ≤ α < 1 preserves the first order bound by taking t = floor((1−α) log₂(b)/2).

The architectural implication is local. A quadratic-in-m construction must escape at least one hypothesis, for example by carrying work between stages, avoiding concentrated errors or reusing the same phases across scales. No global lower bound follows from assuming this particular repair schedule.

## Reproduce

Run `node --test crease/construction/finite.test.mjs`. The first three tests cover a finite end example versus the infinite guard, a direct material enumeration, and representative large symbolic widths for the size inequalities. Through three turns at widths 3 to 14 the enumeration visits all effective hinges modulo world reflection and all senses, with interior windows of widths one and two. At widths 128 and 512 it also samples five-turn histories with all senses. It skips windows touched fewer than twice. Of 307,320 tested histories with windows and sign assignments, 124,884 meet the margin condition, 1,488 of those attain the bound and 1,158 outside the condition violate the conclusion. This is a small check of a hand proof. The fourth test checks the uniform extension by exhausting signed subsets on short cores of widths one through six with optional marks outside. It checks that no assignment violating the conclusion reduces by end folds and crimps when both end gaps exceed the core width. No machine proof is claimed.
