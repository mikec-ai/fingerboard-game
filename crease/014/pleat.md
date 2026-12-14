---
type: Project Plan
title: Study 014 · Alternating targets with selective crimps
generated:
  by: openai/codex
  at: '2026-12-14T04:50:58.854Z'
superbee_updated_by: openai/codex
---
# Study 014 · Alternating targets with selective crimps

[Study](../study-014.md) · [Shared packing construction](discovery.md) · [Independent checks](controls.md) · [Reading of the papers](review.md) · [Interior obstruction](finite.md) · [Source](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/construction/pleat.mjs)

**Result.** For n consecutive marks on the infinite line and either alternating target, at most 8⌊log₂ n⌋² paid turns suffice for n ≥ 8. Use at most n turns for smaller n. This result **selects layers** and only unfolds fully between phases. It preserves both unbounded tails and never writes any exterior mark. Combined with the [count argument](../013/blocks.md) for common-angle simple turns, this gives Θ(log² n) for alternating signs in this model. The proof below is analytical. The programs and tests are separate computational evidence. No claim of priority, kernel verification of the whole construction or physical validation.

The selective step matters. Replacing a selective turn by an all-layer turn generally introduces extra writes. Flipping the sign convention on even hinges does not produce a valid uniform construction here. A pair of neighboring writes needs opposite exposed faces.

## Model

Follow the [Cardinal et al. paper, §1 pp. 2–3](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=3) and [Arkin et al., §2 p. 6 and §3 pp. 7–10](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6). Start flat. Each turn rotates a moving portion rigidly through 180° about an integer hinge, without crossing through stationary material. At the hinge choose consecutive layers starting on the exposed face. Material neighborhoods on one world side of each chosen crossing move, the other side stays still. Propagate that partition continuously along the paper except at the chosen crossings. Keep all previous bends until the complete reset. Ink at a site is its last assigned sense.

In the program h is the world hinge, left means move x<h at a chosen crossing and sense is the sign seen by increasing material traversal. V swings above and M below for either moving side, fixing the observer as in Cardinal Fig. 2 and Arkin Fig. 5. Decreasing traversal receives the other sign. A turn without a layer count is all-layer. Only the second turn of a crimp specifies a count. Take it from the face on which the moving portion swings. Common rotations change the world direction of an arm, which the code tracks independently from requested signs.

## Preparation and geometry

Round j uses P = 2^j with 4P ≤ n, b = P/2, q = ⌊n/(2P)⌋−1 and r the largest power of two ≤ q. Prepare two blocks separately from flat. Each has r centers equally spaced by 2P.

- The first block uses centers z = b+(2i+1)P for i = 0,…,r−1. Its left arms get the target.
- The last block uses centers z = b+2iP for i = q−r+1,…,q. Its right arms get the target.

Reuse the [distance construction](discovery.md) with c the midpoint of the block, r centers and spacing parameter P. It takes 1+log₂ r whole-side turns. The projected position of material site s after packing is X+y, where X is the final world hinge and y = min over centers z of |s−z|. This formula includes the infinite tails. The prefix bends only sites congruent to b modulo P between the extreme centers. Each setup hinge after the first lies at a positive distance strictly less than the previous spacing of the folded tips, so it meets only straight crossings. In detail, the offsets after the first turn are rP/2, rP/4, …, P. At any intermediate step the tips can only occur at the new origin and at the most recent offset, as the preceding offset is exactly twice that length. If r=1 the single-turn packing needs no extra offsets. This dyadic restriction avoids an ambiguity over coincident tips when packing arbitrary counts directly.

For 0<y<P there are exactly 2r straight arms crossing that coordinate, namely the two approaches to each center. For y>P only the two exterior rays continue. We work strictly inside 0<y<P, so no packed endpoint enters a first hinge. In particular the leftmost possible center minus P equals b>0 and the rightmost center plus P is b+(2q+1)P≤n. Both exterior rays always travel rigidly with their attached portions.

For P≥4, repair neighboring distances d,d+1 with 0<d<d+1<P. Order such pairs by d, with successive starts differing by at least three. Each pair takes **two turns** after one shared preparation.

1. At the start of this pair, untouched arms are at x = A+εy with ε = ±1. Initially A=X and ε=1. Let h=A+εd. All material with y<d is on the processed side of h and all material with y>d on the opposite side. Swing the entire processed side over the untouched side in an all-layer turn. Choose the sense so that the designated arms get the requested sign. They have the same parity and material direction −ε at s=z−d in the first block, ε at s=z+d in the last block. The other arms get the opposite sign. The first turn is rigid and unobstructed because the two portions begin on opposite sides of h.
2. At H=h+ε the stationary packet is still the 2r untouched crossings at y=d+1. The moving packet from turn one now sits entirely on the face to which it swung. Viewed from the opposite face, the 2r stationary crossings are consecutive and exposed, regardless of earlier folded material behind them, including tangencies. Select exactly this packet. Swing the **outward** portion y>d+1 back toward d away from the first packet, using the opposite face and opposite sense. The moving side is opposite the one used in turn one. In material order these selected crossings are precisely the boundary of the set y>d+1, so the propagated partition is consistent even where arms connect at y=P. The set includes the two infinite tails. It is rigidly rotated, and all y<d+1 stays fixed. At departure the rotating packet is exposed throughout its overlap with the stationary material because it lay on the opposite face in turn one. During the open half-turn its points off the hinge are in that open half-space, with all stationary material still in the original plane. It lands on that exposed side. No relative crossing within either packet is required. The designated arms at distance d+1 get the next requested sign, since they retained the same direction through turn one and the target alternates.
3. Update A to 2H−A and ε to −ε. Untouched arms y≥d+1 have exactly this new affine projection. To check separation for the next pair, in the old oriented coordinate ε(x−A), all processed material now lies at or above d. Untouched material is at 2(d+1)−y. At the next start d′≥d+3 this is ≤d−1, strictly clear of previous folds. This proves the induction in step 1.

This is the geometry of a unit crimp with a whole packet in place of one layer. For example, n=31, first sign M, the fifth phase is 14 left M, 18 left M, 20 left V, 21 right M taking four layers below. The first two turns place two centers at 10 and 18. At 20 the four original sites are 8,12,16,20. At 21 select the four untouched crossings at 7,13,15,21. A whole-side turn there would also hit 9,11,17,19.

## Scheduling all pairs

At P=2 use the [single terminal](discovery.md) at distance 1 with the appropriate sense on each block's designated arms. The live offsets start at {0}. After any round add ±b and ±(b−1) to the existing symmetric set. Keep the two adjacent pairs [−b,1−b] and [b−1,b]. At round j≥2 this gives 2(j−1) candidate pairs covering all live offsets. Every offset a lies in [−P/4,P/4], so each pair uses legal distances b+a. To use only two phases per block, omit the redundant pair [−1,0] once [−2,−1] and [0,1] are available. Sort the remaining pairs by their lower offsets. At P=4 the starts are −1,0. From P=8 onward they are a finite part of …,−8,−4,−2,0,1,3,7,… . No three consecutive integers appear together. Taking alternate entries of the sorted list therefore gives two classes with starts at least three apart within each class. For each block run a new phase with its packing for each class.

For each offset a the first block repairs z−(b+a) = (2i+1)P−a. The last block repairs z+(b+a) = (2i+1)P+a. Symmetry means both cover all offsets for their respective i. As q+1≤2r these ranges jointly cover i = 0,…,q. The reflected arms are at (2i+2)P+a or 2iP−a, so any bad marks remain in the next live set. Overlapping pairs or overlapping blocks make consistent requested writes. No packing crease at b modulo P can touch an old live offset. Save (2q+3)P+a for later whenever inside the target. This is the only possible omitted odd multiple, since n<2P(q+2). Newly added offsets ±b about multiples of 2P contain all preparation marks and, in the first round, all previously blank odd marks. This proves the invariant that every remaining error lies in the next live set or in the saved boundary list.

At exit there are fewer than four periods in the target. Save the live offsets about the at most five neighboring centers 0,P,…,⌊(n+P)/P⌋P. Repair every saved site individually from flat, with a full reset in between. No saved site is outside 1 through n.

## Cost and evidence

Write m = ⌊log₂ n⌋. Rounds j=1 through m−2 cost at most 4(m−j+1) packing turns each since q<2^(m−j). Every pair needs two terminals per block and at most two individual boundary repairs overall. This adds at most 12(j−1) at j≥2, and at most three for the two single terminals and a boundary repair at j=1. The final list has at most 5·4(m−2) sites before discarding duplicates. Altogether the upper estimate is

    3 + 20(m−2) + Σ_{j=1}^{m−2} [4(m−j+1) + 12(j−1)]
        = (m−2)(8m+8) + 3 ≤ 8m².

Run `node --test crease/construction/pleat.test.mjs`. The panel check reconstructs moving sites from the preceding stationary part, obtains both alternating signs for n=0…256 and one orientation near powers of two through 8193, and checks numerical range and cost without expanding the material through 2^50. The counts are 1027 turns at n=16383 and 13828 at n=2^50. The positional check by itself does not test layer access. Refer to the [independent controls](controls.md) for the distinct stack check and its scope.


The first implementation used three classes by the start modulo three. The two-class schedule saves 144 turns on n=16383 in the dyadic version. A possible future change is to increase q by one when q+2≤2r and n≥(2q+3.5)P. This would cover the last odd copy without an extra block on some lengths. The current proof, tests and costs keep the simpler common endpoint rule.
