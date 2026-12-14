---
type: Research Note
title: Study 022 · Uniform address mass
generated:
  by: openai/codex
  at: '2026-12-14T22:14:05.598Z'
superbee_updated_by: openai/codex
---
# Uniform address mass for every positive population

[Study 022](../study-022.md) · [Prior coefficient theorem](../study-021.md)

The address variable y has Lebesgue law restricted to [0,1). The first label is 0. For N ≥ 1, the address slot is floor(Ny) on this interval. The definition clamps the result to N−1 outside the range. The order is the enumeration of occupied cells, which may differ from their spatial order.

## Machine-checked finite bridge

In `crease/balance/Uniform.lean` the following four statements use namespace `Crease.Balance`.

- `slot_measurable` proves measurability on the full real line by monotonicity of the clamped index.
- `slot_fiber` identifies the source points with index i exactly as [i/N,(i+1)/N) after intersection with [0,1). The proof includes the cuts themselves.
- `slot_volume` gives that source interval real Lebesgue mass 1/N.
- `slot_integral` proves that for every complex function g on Fin N the integral of g(slot(y)) over [0,1) equals the sum of g(i) divided by N. The proof writes the integrand as a finite sum of integrable indicators. It applies directly to the exponential at the occupied **left endpoints**.

These facts describe the distribution of the index at one depth. The geometric cell label can be any deterministic function of the index. The population N is essential in the denominator even when the ambient grid P is much larger. A claim of exact mass 1/N for a closed cell under the limit law needs separate care with shared endpoints. Interlevel nesting uses the same y and the parent index relation.

## Checks and adverse examples

Lean 4.19.0 with pinned Mathlib accepted the module and the four theorem axiom reports showed only propext, Classical.choice and Quot.sound. For reproduction add `--require Crease.Balance.slot_integral --require Crease.Balance.slot_volume --require Crease.Balance.slot_measurable` to the Study 022 verifier command. The SHA-256 of the tested module is `973ccd5b8d7bff82e847aefe34e001dfbdabb6853ece32e72bb5f1398cb77ee9`.

A separate scratch Lean import checked three cases with the same axiom allowance.

1. For N = 3 the address 1/3 selects index 1. Closing both source bins would put that point in both the first and second bin. This is a pointwise ambiguity even though a singleton has zero Lebesgue mass.
2. With three occupied cells in a grid of four and g(i) = i + √(−1), the exact integral is 1 + √(−1). Dividing the sum by the grid size gives real part 3/4, which Lean rejected as an equality.
3. For N = 1 an arbitrary complex constant integrates to itself.

## Why every point of the closed set is in the support

The theorem `full_support` in `Support.lean` applies to any measurable map g sending each source point into its selected cell at every depth. If Pₙ tends to infinity, choose a depth where 1/Pₙ < r and a cell containing the point x in the nested intersection. Every source point selecting this same cell maps within distance at most 1/Pₙ of x. Its fiber has positive mass 1/Nₙ. Thus every open ball around x has positive mass. Either cell at a shared boundary will suffice. Combined with concentration from `PathLaw.lean` and closedness, this gives equality of the support and the limit set.

**Adverse control.** A separate Lean import kept every level equal to the unit root and sent the whole source to zero. The map is measurable and lands in the selected cell at every level, but the point 1 belongs to the intersection and its radius 1/2 ball has zero mass. Grid growth fails in this control. This tests the hypotheses of the general full-support lemma. It lies outside the refining mask model, where grids at least double.

## A bound on the mass of small balls

In `Mass.lean`, `ball_mass` proves for every legal sequence of refinements, every n, every real center x and r ≤ 1/Pₙ that

    pathLaw(B(x,r)) ≤ 3/Nₙ.

Here B is open. If two closed grid cells meet the ball, the difference between their integer labels is strictly less than three in absolute value. Thus the map sending a label to its residue modulo three is injective among the meeting cells. The occupied labels are distinct. The preimage of the ball is covered by at most three address fibers, each of mass 1/Nₙ. The theorem `path_singleton_null` then proves every singleton has zero mass whenever Nₙ tends to infinity. These conclusions do not depend on the Fourier estimates.

Two further scratch Lean checks identify the geometry behind the constant. The open ball of radius 1/3 around 1/2 meets all three cells on the three-cell grid, witnessed by 1/4, 1/2, 3/4. A closed ball of radius 1/4 around 1/2 meets both cells 0 and 3 on the four-cell grid, witnessed by 1/4 and 3/4. Their residues coincide. This breaks the injection for closed balls without showing any failure of a closed-ball mass bound under additional atomlessness assumptions.

Lean accepted all three added theorems and the scratch controls with the same axiom allowance. Add `--require Crease.Balance.full_support --require Crease.Balance.ball_mass --require Crease.Balance.path_singleton_null` for verification. The tested SHA-256 digests were `4744f32f5707cd934e26d92863f348ef42dc2153f80ec190ccad4ec5b2aee4e2` for Support and `2c8f8856b7d40aeb72c67f6d753e245efb50d1a707e62de8aa5228b2f58b9047` for Mass.
