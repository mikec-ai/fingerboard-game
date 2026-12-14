---
type: Project Plan
title: Study 017 · Folding by the golden ratio
generated:
  by: openai/codex
  at: '2026-12-14T14:56:05.854Z'
superbee_updated_by: openai/codex
---
# Folding by the golden ratio

[Study 017](../study-017.md) · [Construction and guide](https://github.com/mikec-ai/fingerboard-game/tree/7a16d17bc4947d787af4f253b10ca85c4164d29e/crease/strict) · [Challenge](review.md) · [Lean](lean.md)

## What changed

The earlier schedules recursively repaired regular grids. A prediction about the cost of concentrating almost all sites on a few progressions suggested reversing the question. Can the later phases own a set with no small common period yet with a simple rule for placing every mistake? Use the centered fractional part [x] of φx, φ the golden ratio. A thin interval in this coordinate selects sites dispersed in the physical strip. The [transfer note](transfer.md) records a precedent from aperiodic order and limits on the literature search. No claim to priority.

For i≥10 write δ=φ^(−i). Let Wᵢ consist of sites 1 to n with |[x]|≤56δ. Work backwards from a later program that touches all of Wᵢ and leaves every site it touches correct. Extend its responsibility to Wᵢ₋₁. W₉ is the entire target.

## Geometry

Fold left at H, then move the world hinge right by pairs 2Fⱼ and Fⱼ₊₁ for j=m,m−2,…,i. The [simplified gaps](lower.md) replaced an initial 7 and 3 experiment. Just five possible tip heights at entry to each pair are sufficient. Updating by absolute difference and adding zero twice gives the same invariant at j−2. Neither advance can hit an old tip.

Keep **two** fresh starts, one ending after the first advance of the last pair and the other after the second. Their fresh offsets r jointly come within g=Fᵢ₊₁ of every point in [−D,D], D the full sum of advances. Intervals between older tips always acquire a new bend. The apparent exception of consecutive heights Fᵢ and Fᵢ₊₁ would force material spacing smaller than the preceding pair permits. The [review](review.md) reduced the number of endings and challenged single-ending coverage. Append one short turn of gap d=Fᵢ₋₈ to each copy. It bends exactly H+r±d with opposite signs. Each older positive height exceeds d.

## All mistakes and all gains

Every setup offset has rotation distance at most φ³δ by the signed sums of advances. The short displacement has rotation distance φ⁸δ. Select every center H with 4δ≤|[H]|≤49δ within the physical guards. Make the arm with displacement sd whose rotation sign agrees with [H] a mountain. Every setup and valley is in Wᵢ. Conversely for any desired x in Wᵢ₋₁ outside Wᵢ, choose s matching [x] and set H=x−r−sd. In units of δ its oriented residue lies between 56−φ⁸−φ³>4 and 56φ−φ⁸+φ³<49. Thus the required translation is actually selected.

Let b=g+2d. Maximize m of the correct parity subject to 2(D+b)+1≤n. Place references A from 1+D+b through n−D−b with gaps at most 2D, include both endpoints and use |H−A|≤g+d. Each bend is in range. Choose r within g of x−A to get the required H. In the two edge intervals of length b repair Wᵢ₋₁ directly. When no m fits, repair all remaining Wᵢ₋₁ directly and stop. Forward execution increases i from 10. Since D is proportional to n on a fitting scale and ||qφ||>1/(3|q|), each scale needs only a bounded number of references, centers and direct repairs. There are O(log n) scales with O(log n) turns per copy. The triangular lower bound matches the order.

## Verification and costs

The main argument is on pages 1–6 of Proof.pdf. Lean verifies the geometric contract for arbitrary depth, both endings and all translations. The global scheduling and rotation arguments remain hand proofs. The finite implementation uses exact quadratic integers and Cassini's identity. A separate Euclidean floor-sum checker uses F₂₀₁/F₂₀₀ with a proved precision margin on the supported domain. That checker verifies membership in the construction using the geometric lemma. It does not simulate the full strip at 2^50.

Independent reconstruction on 22 lengths tested 103 active stages and 49,806 translated copies. Actual Lean exports for 48 phases matched replay on 227,872 material sites including blanks. The default Golden.html illustration has 114 new mountains and 114 valleys all covered by the later window. Increase the gap from three to four. Every valley escapes, even though the fold still clears the previous tips.

The proof compiler loses to Packet at all 27 measured lengths. The separate [Coupled route](upper.md) wins 15, loses 12 and is combined with Packet by taking the minimum. See [architecture](architecture.md) for the independent support diagnostic. The next proof task is to formalize the rotation and schedule, then connect the full emitter to that theorem.
