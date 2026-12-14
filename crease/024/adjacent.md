---
type: Research Note
title: Study 024 · Compatible witnesses and critical exponent
generated:
  by: openai/codex
  at: '2026-12-14T22:57:24.966Z'
superbee_updated_by: openai/codex
---
## Study 024 · Compatible witnesses and critical exponent

Lean now checks the necessary half of the rating criterion for a fixed mask and all choices of shifts. Every test has a witness consisting of three real points in a single infinite history. Different tests may use different histories. The result does not require one history that simultaneously attains all the bounds.

### Why endpoint compatibility matters

* For a directed circular gap d ≥ 2, rotate its digits to 0 and d. Rotate one extra step backwards **inside the left cell only** to retain the subcells d−1 and M−1 together. The other cell retains subcell 0. The persistent points are (d−1)/M², 1/M and d/M. Applying the gap bound gives (R+1)(M−d+1) ≤ (R−1)(d−1)M. This generalizes the earlier d=2 proof while preserving its public theorems.
* For three distinct digits rotated to 0 < v < w, the three parent cells can choose independently. Keep b/M, (v+c)/M and (w+b)/M, with b,c in {0,1}. If w−2v > 2 choose b=0,c=1. If w−2v < −2 choose b=1,c=0. Both yield w ≤ R(|w−2v|−2). Qualitative gap safety rules out the remaining middle interval and unit gaps.
* The theorem `rating_of_gap` in `crease/balance/Necessary.lean` takes R ≥ 1 and `uniformGap m (1 / (2*R))` to `rating m R`. The reusable constructions are `keep_one` in Persistent, `pair_cells` in SharpCells, `pair_points` in Sharp and `triple_points` in Extremes. The proof uses the existing delayed endpoint choices and persistence mechanism.

Two independent Lean instantiations checked the boundary conditions during development. Base 18 with digits {0,3,9} anchored at 3 gives v=6, w=15 and simultaneous points 0, 7/18, 15/18, forcing R ≥ 15. The tempting replacement of the shared parent by independent endpoints fails in base four with digits {0,2}. No history retains 0, 1/4 and 1/2 simultaneously, by `four_avoids`. Those checks were scratch experiments. The source modules prove the general statements.

### Matching scale arithmetic

Let D₀=0, B(d)=⌊(4d+9)/3⌋ and Dₙ₊₁=2Dₙ+B(Dₙ). In `Growth.lean`, induction on 7Dₙ+9 gives 7Dₙ+9 ≤ 9(10/3)ⁿ, hence the grid size Mₙ=Dₙ+B(Dₙ) is at most 3(10/3)ⁿ. The factor 3 costs an additive log 3. For every s < log 2/log(10/3), `growth` supplies n>0 with log(2ⁿ)/log Mₙ > s. Also `better_half` proves the threshold beats 1/2 since 10/3 < 2². This establishes the exponent arithmetic. The family construction and dimension statements are separate results.

In `Jensen.lean` let p = log 2/log(10/3). Then 0 < p < 1 and (3/10)ᵖ = 1/2. Weighted AM–GM at the permitted mean t yields aᵖ t¹⁻ᵖ ≤ pa + (1−p)t. Adding this for a and b, and cancelling t¹⁻ᵖ for t>0, gives aᵖ+bᵖ ≤ 2tᵖ when a+b ≤ 2t. For t=0 both nonnegative widths vanish. With t = 3d/10, `two_widths` bounds the sum of powers by dᵖ. Applying this twice within two pairs and once to the scaled pair totals (10/6)(a+b) and (10/6)(c+e) proves `four_widths` for total width at most 36d/100. These local estimates allow unequal widths and equality. A dimension upper bound requires separate geometric splitting and covering arguments.

All eight changed Lean modules compiled under the project toolchain. The witness, necessity, growth and Jensen theorem audits report only propext, Classical.choice and Quot.sound. No claim of literature priority follows from these Lean checks.

### Ordinary cells can pay the circular cost just once

The general `power_growth` lemma in Growth now serves both the doubling construction and `Padding.lean`. For K>1 distinct unit cells in a row of M≥2 positions satisfying `plain`, `pad` turns any strict lower target s < log K/log M into a circular mask of exponent greater than s and rating 7. First use `plain_iff` and `line_power` to obtain Kⁿ digits in Mⁿ slots. Only then close the line with `wrap`. Its new base is at most 3Mⁿ, so the overhead is bounded by log 3 regardless of n. This is an arbitrarily small exponent loss. It does not promise lossless conversion at finite n.

### Next exploration · A cubic controls a range of tolerances

This is a hand derivation for follow-up, outside the Lean claims above. Normalize the parent to [0,1]. Suppose every ordered triple has shorter gap ≤ r times longer gap, 0<r<1. The value r=3/4 corresponds to R=7. Write λ=r/(1+2r), A=p, G=q−p, B=1−q for the midpoint split. Both A and B are ≤ r/(1+r). I get the same two- or four-way geometric estimate whenever r²(1+r)<1. The limiting root is about 0.754877666.

1. If A+B ≤ 2λ use the two outer intervals. Otherwise A≤rG and B≤rG cannot both hold. The mixed case A≤rG, G≤rB would give 1 ≤ (1+r+r²)B ≤ (1+r+r²)r/(1+r) < 1. Its mirror also fails, so G≤rA and G≤rB.
2. For x in the left piece, applying the rule to x,q,1 either gives x≤1−(1+r)B/r or q−x≤rB. In the latter case applying it to 0,x,q either gives x≥q/(1+r) or x≤r(q−x). The second possibility gives the same impossible inequality 1 ≤ (1+r+r²)B. Reflect for the right piece.
3. The four widths are 1−(1+r)B/r, A−q/(1+r), B−(1−p)/(1+r), 1−(1+r)A/r. They are nonnegative. Since G ≤ r/(2+r), their sum is at most 2(r−1/(r(2+r)))/(1+r). Nonnegativity forces r²(2+r)≥1, hence 2r²(1+r)≥1. The cubic hypothesis gives 1/r ≥ r(1+r), so the sum is at most 2r/((2+r)(1+r)) ≤ 4λ². The last step is exactly 2r²(1+r)≥1. This permits the same Jensen argument with p = log 2/log(1/λ).

An exact rational control identifies the obstruction to extrapolating that proof. At r=19/25, use successive gaps proportional to r², r, 1. All four triples pass, yet A+B>2λ and the proposed second width A−q/(1+r) is negative. Reproduce by setting D=1+r+r² and checking all triples among 0, r²/D, (r+r²)/D, 1. This disproves the extended split formula there. It leaves the dimension bound beyond the cubic threshold open.

### Repair for r up to 19/25 · Hand argument

The failed extrapolation above suggests treating a tiny extra interval as a companion to the outer interval. Here is a possible extension on 3/4 ≤ r ≤ 19/25, pending independent checking and formalization. Use the same A,G,B,λ and set α=log 2/log(1/λ). All estimates below are relative to parent diameter one.

* Three increasing functions of r control all the new terms. Write U=1−(1+r)/(r(1+r+r²)), H=r²/(1+r)−1/(1+r)² and W=2r/(1+r)−2/(r(2+r)(1+r)). At r=19/25 they are less than 0.010, 0.006 and 0.322 respectively. Also r²/(1+r)<0.329. These rational bounds follow by direct substitution. The monotonicity of U follows by writing the subtracted term as (1+1/r)/(1+r+r²).
* The sparse branch A+B ≤ 2λ stays unchanged. Otherwise, first suppose G≤rA and G≤rB. Use the same four widths u,v,w,t as before with total ≤W. A gap in the previous coverage argument can now occur for left points satisfying both q−x≤rB and x≤r(q−x). Put those in the extra interval [q−rB, rq/(1+r)], width h=rB−q/(1+r) ≤ H. When this interval is nonempty, B≥1/(1+r+r²), hence u ≤ U. Replace the two costs uᵅ+hᵅ by the upper bound ((u+h)/(2λ))ᵅ using two-way Jensen. This increases the effective width over u by ≤ 2U/3+5H/3 since λ≥3/10. Handle the right side symmetrically. The resulting four effective widths sum to ≤ W+2(2U/3+5H/3)<0.356 < 4λ², enough for four-way Jensen. Every actual child still has width less than half the parent.
* In the remaining mixed case assume A≤rG and G≤rB, after reflection if needed. Then B≥1/(1+r+r²) and G≥(1−B)/(1+r). On the left, the rule at x,q,1 gives intervals [0,u] and [q−rB,p], of widths ≤U and rB−G≤H. On the right, the rule at p,x,1 gives intervals [q,p+r(1−p)/(1+r)] and [p+(1−p)/(1+r),1], of widths (rB−G)/(1+r) and r(1−A)/(1+r). The last is at most r²/(1+r) since 1−A=G+B≤(1+r)B≤r. Total width <0.010+2·0.006+0.329<4λ².

This repair uses at most six real child intervals but charges them to four effective widths. It specifically covers the failed r=19/25 example. It gives a next proof target up to R=22/3 without asserting that the current Lean theorem has that range.
