---
type: Research Note
title: Study 022 · Mixed radix nesting and delayed progression avoidance
generated:
  by: openai/codex
  at: '2026-12-14T22:18:12.841Z'
superbee_updated_by: openai/codex
---
# Mixed radix nesting and delayed progression avoidance

[Study 022](../study-022.md) · [Prior construction](../study-021.md) · [Independent review](review.md)

## The address stays in its parent

In `crease/balance/Nesting.lean`, `slot_parent` proves that for 0 ≤ y < 1 and positive N,K,

    floor(NKy) div K = floor(Ny).

This is the first projection of the inverse index equivalence in `refineLevel`. The index radix is K, the number of retained children. The geometric label radix is M, the total number of child cells. If the parent's label is p and the shifted digit is b, the child label is Mp+b with 0 ≤ b < M. The theorem `nested` gives both endpoint inequalities for the closed intervals at the same y. Parent labels need no spatial ordering. Lean 4.19 reported only propext, Classical.choice and Quot.sound.

An exact rational check used N = 1 through 8, P = N+2, labels N down to 1, M = 2 through 9, K = 1 through M, digits M−1 down to M−K, shifts (3i+1) mod M, and y = r/(2NK) for 0 ≤ r < 2NK. All 11,808 cases passed, including 5,904 child boundaries and 1,584 parent boundaries. Three independent changes broke containment.

| Wrong rule, with j = floor(NKy) | Failures |
| --- | ---: |
| Use j div M as parent | 5,406 |
| Use j mod N as parent | 8,412 |
| Skip modular reduction of the digit sum | 6,226 |

At N = M = 2, K = 1 and y = 1/2 the index j is 1. Integer division by M selects parent 0. A scratch Lean check verified the mismatch.

## A split that admits a progression can still be safe in the limit

The unshifted first split in base four with digits {0,2} admits (0, 1/4, 1/2). The second split cannot retain both endpoints of the first occupied cell. Each shifted digit pair is {0,2} or {1,3}. This is a genuine distinction between excluding progressions at every split and excluding them in the full intersection.

In `crease/balance/Avoid.lean`, `delayed_avoids` works for all sequences of masks satisfying `delayedSafe`, with arbitrary shifts per parent. For every cyclic shift require the digit span to be at most M−2. For all triples u,v,w of shifted digits with |u+w−2v| ≤ 2, require either all equal or a repeated middle digit (u=v or v=w) with absolute error exactly two. Lean checks these finite tests and the applications `four_avoids` and `six_avoids`. The three proofs each use only standard axioms.

The integer tolerance is **two** because offsets in closed unit cells can contribute any value in [−2,2]. A near progression of child labels forces a near progression of parent labels by division with bounded remainders. A nonconstant parent triple passing the test repeats the middle cell at exact error two. To retain error at most two after refinement, the residues need to correct 2M to 2. This would require opposite extreme digits in that repeated cell, contradicting the diameter bound. Thus any near child triple has a common parent and inherits the test from a single shifted mask. Induction starts at the unit root. A true progression would repeat the middle cell with one of its neighbors at every scale. Both neighbor distances are equal and bounded by the shrinking cell length, forcing equality. The proof uses no uniqueness of addresses.

## Independent controls

Enumerate both choices of base M ∈ {4,6} independently at each level. For every parent choose r ∈ {0,…,M/2−1} independently and retain digits {r,r+M/2}. For every ordered triple of indices at the terminal level, check that absolute integer error ≤ 2 implies common parent and either identical indices or an exact endpoint pattern. All checks passed.

| Depth | Trees | Ordered triples | Error ≤ 2 | Nonconstant at error 2 |
| --- | ---: | ---: | ---: | ---: |
| 1 | 5 | 40 | 18 | 8 |
| 2 | 65 | 4,160 | 420 | 160 |
| 3 | 6,305 | 3,228,160 | 67,080 | 16,640 |

All sixteen choices of base-four shifts for the two second-level parents eliminate the witness (0, 1/4, 1/2). If the second mask is changed to {0,3} with zero shifts, the labels {0,3,8,11} on the 16-grid retain it. Repeating this altered mask without shifts keeps the relevant endpoints forever.

## Quantitative base-four result

`Crease.Balance.four_margin` in `Avoid.lean` proves in Lean for every base-four tower with those digits, for every x,y,z in the closed intersection, and for every sequence of local cyclic shifts,

    |x−z| ≤ 7 |x+z−2y|.

Let E denote the absolute residual on the right before multiplication by 7, and D = |x−z|. Suppose D > 7E. At depth n the induction maintains D ≤ E + 3/(2Pₙ). At the root this follows from the unit interval. Since Pₙ₊₁ = 4Pₙ, the hypothesis implies E < 1/Pₙ₊₁. Thus the level-(n+1) integer labels have absolute residual strictly below 3. The delayed test forces x or z into the same cell as y. Looking one refinement further, those points lie in a common subinterval spanning only three quarters of that cell, because children are either {0,2} or {1,3}. Hence D ≤ E + 3/(2Pₙ₊₁). Letting n increase contradicts D > 7E. This extra refinement improves the direct bound with constant 9 to 7. The first hand estimate used 16.

### A sharp witness for the unrestricted shift family

At the first split retain {0,2}. At the second split keep {1,3} in the left parent and {0,2} in the right. The cells with labels 1, 3 and 8 on the 16-grid contain x = 1/16, y = 1/4 and z = 1/2. Thereafter select the leftmost, rightmost and leftmost child respectively along these disjoint branches. All other choices may be arbitrary. At every depth n ≥ 2 the indicated labels are Pₙ/16, Pₙ/4−1 and Pₙ/2. The recurrence preserves the points, giving D = 7/16 and E = 1/16. This shows the constant cannot be decreased for the entire family. This witness is a hand argument, with a separate exact rational check through depth 102. It makes no assertion about the particular shifts selected for Fourier decay.

For points individually within εΔ of a progression (a,a+Δ,a+2Δ) with Δ positive, use the sign σ of x+z−2y. The expression 7σ(x+z−2y)−(z−x) is nonnegative by the theorem. It equals −2Δ at the exact progression. Its three coefficient magnitudes total 28 for either sign. Therefore ε ≥ 1/14. Equality is attained in the witness with a = 3/64 and Δ = 7/32. This conversion is presented here by hand. Whether equality counts as avoidance depends on the strictness convention of the problem.

A future extension could reuse the residual argument for a changing sequence of bases bounded above by B. Any claim of a sharp constant would need separate evidence.
