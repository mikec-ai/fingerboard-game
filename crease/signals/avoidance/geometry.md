---
type: Research Note
title: Cyclic shifts preserve the selected digits
generated:
  by: openai/codex
  at: '2026-12-14T20:43:23.745Z'
superbee_updated_by: openai/codex
---
# Cyclic shifts preserve the selected digits

14 December 2026 · [Campaign](../avoidance.md) · [Previous proof and context](../validation/problem.md)

**Checked conclusion.** In `Cyclic.lean`, take a real representative z to the integer (⌊Rz⌋ + j) mod M, with j any integer. `Mask.cyclicCard` proves no loss of cardinality for finite selections. `cyclicSeparated` proves digit differences greater than one in absolute value. `digitBounds` supplies the range. For any tuple of representatives using at least two different values, every choice of points in their closed unit children satisfies the earlier `Mask.Split` by `cyclicSplit`. Combining this with `splitImpossible`, `cyclicUnique` forces all representatives to agree if all targets can be hit even in closed windows of radius e times the scale. This includes repeated hits.

The inputs of `Guard` are a source E avoiding open hits at e, a selection S in [0,1], e and g positive, D nonnegative and 0 < δ ≤ b. Each representative has a source point on either side at distances in [δ,b]. Write T = D + 2e + g. Distinct representatives u,v must satisfy Tb ≤ e(|u−v|−b). Integers R and M satisfy R ≥ 1, Rδ ≥ 4, M ≥ 2R and 4RT ≤ g(M−2R). Uniqueness further needs all pattern differences bounded above by D, one difference at least 2(e+g), and for every two real centers a pattern point at distance at least e+g from both.

## What happens at the cut

Put q = j mod M. Subtracting the original floor from each digit gives exactly q or q−M. With a common offset, subtract it and divide by R. Every child point then lies in [0,2] and differs from its representative by at most δ/4. Thus even two worst endpoint errors cost at most b in the span. With both offsets present, stay in digit units. The two centers q and q−M work at radius 2R, and a pair of points is at least M−2R apart.

**Independent arithmetic check.** Take P = {0,1,2}, e = 1/10, g = 2/5, D = 2. In units of 1/128 let E = {15,16,18,111,112,114}, S = {16,112}, δ = 1 and b = 2. All twenty sorted triples in E have larger gap at least 5/3 times the smaller. Open hits would force the ratio below 3/2. With R = 512 and M = 16,384, enumerate j from −M through −1 and both endpoint choices per child. The 65,536 pairs split into 63,744 unwrapped, 1,536 mixed and 256 wrapped. The direct inequalities above passed in each branch. At j = −65 the digits are 16,383 and 383. At −64 they become 0 and 384. Widening the first unshifted child to [64,66] instead of [64,65] already violates the δ/4 rounding estimate at 66. The corresponding scratch change also failed Lean checking.

## Architecture handoff

`Cyclic` imports only `Mask` from ac0a347. The selection file `Packing` supplies real brackets and gaps independently. Its half-open cells assign endpoints uniquely for counting. The shift proof and `Address` use closed cells, so sharing the cell predicate would silently remove endpoint cases. Keep the independent arithmetic checks separate as well. A second selector only needs to establish the displayed inequalities. A different tree construction can use `Avoidance.Safe` from `Address` without repeating any digit geometry. A generic quotient-group interface would discard the ordered distances used at the cut. Reconsider that abstraction if a second rotation rule supplies the same two ordered offsets.

Clean scratch build with Lean 4.19.0 and Mathlib c44e0c8ee63ca166450922a373c7409c5d26b00b, using the Mathlib build libraries and the empty local build directory on LEAN_PATH. Run `lean -o Mask.olean Mask.lean` then `lean -o Cyclic.olean Cyclic.lean`. All five exports report exactly propext, Classical.choice and Quot.sound. At handoff Cyclic.lean SHA-256 was 31b0d46953ce2361d392759300f52a30b97563c1f0bf08f810f0a9f6ed68338c. This check covers the deterministic geometry at e. The larger explicit tolerance in the older manuscript, the existence of suitable selections, dimension estimates and Fourier decay are outside this module.
